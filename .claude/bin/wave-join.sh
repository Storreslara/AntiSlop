#!/usr/bin/env bash
# wave-join.sh (sp-join): merges wave branches into the checked-out branch. Usage: wave-join.sh <baseline> <contract>:<branch>...
# Prints `join:` lines on stdout: `done units=<ids>` (exit 0), `base|scope|protected|conflict` lines (exit 1), `unmeasurable <reason>` (exit 2).
# Regen stages by name only tracked .claude/ (not agent-memory) or adapters/ edits and new files under adapters/ or .claude/{bin,hooks,agents,skills}/; any other path prints `scope|protected regen <path>` and is undone (exit 1); ignored files are never added.
set -uo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
unmeasurable() { echo "join: unmeasurable $*"; exit 2; }
[ "$#" -ge 2 ] || unmeasurable usage
baseline="$1"; shift
lib="$dir/../hooks/scripts/lib/unit-scope.sh"
{ . "$lib"; } 2>/dev/null && declare -F us_entries >/dev/null || unmeasurable "no unit-scope.sh"
top="$(git rev-parse --show-toplevel 2>/dev/null)" || unmeasurable "not a git repo"
cd "$top" || unmeasurable "no top"
git rev-parse -q --verify "$baseline^{commit}" >/dev/null || unmeasurable "bad baseline $baseline"
[ -z "$(git status --porcelain --untracked-files=all)" ] || unmeasurable "dirty tree"
ids=(); brs=(); i=0
for a in "$@"; do
  c="${a%%:*}"; b="${a#*:}"; [ "$c" != "$a" ] && [ -n "$b" ] || unmeasurable "bad argument $a"
  git rev-parse -q --verify "refs/heads/$b" >/dev/null || unmeasurable "no branch $b"
  git show "$baseline:$c" > "$W/c.$i" 2>/dev/null || unmeasurable "contract $c not at baseline"
  u="$(sed -n 's/^Unit: *//p;' "$W/c.$i" | head -n 1 | tr -d '\r ')"
  [ -n "$u" ] || unmeasurable "no Unit: in $c"
  us_entries "$W/c.$i" > "$W/e.$i"
  ids+=("$u"); brs+=("$b"); i=$((i + 1))
done
bad=0
for i in "${!ids[@]}"; do
  u="${ids[$i]}"; b="${brs[$i]}"
  git merge-base --is-ancestor "$baseline" "refs/heads/$b" || { echo "join: base $u $b"; bad=1; continue; }
  while IFS= read -r p; do
    case "$p" in .claude/*) continue ;; hooks/hooks.json|hooks/scripts/harness-integrity-gate.sh) echo "join: protected $u $p"; bad=1; continue ;; esac
    us_listed "$p" "$W/e.$i" || { echo "join: scope $u $p"; bad=1; }
  done < <(git diff --no-ext-diff --no-renames --name-only "$baseline" "refs/heads/$b")
done
[ "$bad" = 0 ] || exit 1
last="$(git rev-parse HEAD)"
for i in "${!ids[@]}"; do
  u="${ids[$i]}"; b="${brs[$i]}"
  git diff --no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/ --no-renames --binary "$baseline" "refs/heads/$b" -- . ':!.claude' > "$W/p"
  if [ -s "$W/p" ] && ! git apply --3way --index < "$W/p" >/dev/null 2>&1; then
    git diff --no-ext-diff --no-renames --name-only --diff-filter=U > "$W/u"
    [ -s "$W/u" ] || git diff --no-ext-diff --no-renames --name-only "$baseline" "refs/heads/$b" -- . ':!.claude' > "$W/u"
    while IFS= read -r p; do echo "join: conflict $u $p"; done < "$W/u"
    git reset -q --hard "$last"; exit 1
  fi
  git commit -q --allow-empty -m "chore(wave-join): $b ($u)" || unmeasurable "commit failed $u"
  last="$(git rev-parse HEAD)"; echo "join: merged $u $(git rev-parse --short "$last")"
done
listing() { git status --porcelain -z --untracked-files=all --no-renames > "$1"; }
unignored() { git check-ignore -q --no-index -- "$1"; [ "$?" = 1 ]; }
regen_undo() { # back to $last; deletes only new paths the regen listing showed, never pre-regen or ignored ones
  local e p; git reset -q "$last"; git reset -q --hard "$last"
  while IFS= read -r -d '' e; do
    p="${e:3}"; case "${e:0:2}" in '??'|A?) ;; *) continue ;; esac
    [ -z "${pre[$p]+1}" ] && unignored "$p" && rm -f -- "$p"
  done < "$W/s"
}
regen_check() { # judges each regen listing entry; allowed paths go to allow[]
  local e x p ok bad=0
  [ "$(git rev-parse HEAD)" = "$last" ] || { echo "join: scope regen HEAD"; bad=1; }
  while IFS= read -r -d '' e; do
    x="${e:0:2}"; p="${e:3}"; ok=0
    [ "$x" = '??' ] && [ -n "${pre[$p]+1}" ] && continue
    case "$p" in hooks/hooks.json|hooks/scripts/harness-integrity-gate.sh) echo "join: protected regen $p"; bad=1; continue ;; esac
    if [ -f "$p" ] && [ ! -L "$p" ]; then
      case "$x/$p" in
        ?M/.claude/agent-memory/*|M?/.claude/agent-memory/*) ;;
        ' M/.claude/'*|'M /.claude/'*|MM/.claude/*|' M/adapters/'*|'M /adapters/'*|MM/adapters/*) ok=1 ;;
        '??/'*|'A /'*|AM/*) case "$p" in adapters/*|.claude/bin/*|.claude/hooks/*|.claude/agents/*|.claude/skills/*)
          unignored "$p" && ok=1 ;; esac ;;
      esac
    fi
    [ "$ok" = 1 ] && allow+=("$p") || { echo "join: scope regen $p"; bad=1; }
  done < "$W/s"
  return "$bad"
}
regen=none
if [ -f bin/cli.js ]; then
  declare -A pre=(); allow=(); ref="$(git symbolic-ref -q HEAD)"
  listing "$W/s"; while IFS= read -r -d '' e; do [ "${e:0:2}" = '??' ] && pre["${e:3}"]=1; done < "$W/s"
  node bin/cli.js --update --force-render >/dev/null 2>&1; rrc=$?
  [ "$(git symbolic-ref -q HEAD)" = "$ref" ] || unmeasurable "regen switched branch"
  listing "$W/s"
  [ "$rrc" = 0 ] || { echo "join: unmeasurable regen failed"; regen_undo; exit 2; }
  regen_check || { regen_undo; exit 1; }
  git reset -q
  [ "${#allow[@]}" = 0 ] || git --literal-pathspecs add -- "${allow[@]}" || unmeasurable "add failed regen"
  if ! git diff --cached --quiet; then
    git commit -q -m "chore(wave-join): regenerate derived copies" || unmeasurable "commit failed regen"
    regen="$(git rev-parse --short HEAD)"
  fi
fi
echo "join: regenerated $regen"
for b in "${brs[@]}"; do
  wt="$(git worktree list --porcelain | awk -v b="refs/heads/$b" '/^worktree /{p=substr($0,10)} $0=="branch " b{print p}')"
  [ -n "$wt" ] && [ "$wt" != "$top" ] || continue
  git worktree remove "$wt" >/dev/null 2>&1 || echo "join: kept $b"
done
echo "join: done units=$(IFS=,; echo "${ids[*]}")"
