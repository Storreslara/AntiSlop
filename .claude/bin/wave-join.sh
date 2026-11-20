#!/usr/bin/env bash
# wave-join.sh (sp-join): merges wave branches into the checked-out branch. Usage: wave-join.sh <baseline> <contract>:<branch>...
# Prints `join:` lines on stdout: `done units=<ids>` (exit 0), `base|scope|protected|conflict` lines (exit 1), `unmeasurable <reason>` (exit 2).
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
[ -z "$(git status --porcelain -- . ':!.claude/agent-memory')" ] || unmeasurable "dirty tree"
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
  git merge-base --is-ancestor "$baseline" "$b" || { echo "join: base $u $b"; bad=1; continue; }
  while IFS= read -r p; do
    case "$p" in .claude/*) continue ;; hooks/hooks.json|hooks/scripts/harness-integrity-gate.sh) echo "join: protected $u $p"; bad=1; continue ;; esac
    us_listed "$p" "$W/e.$i" || { echo "join: scope $u $p"; bad=1; }
  done < <(git diff --no-renames --name-only "$baseline" "$b")
done
[ "$bad" = 0 ] || exit 1
last="$(git rev-parse HEAD)"
# Tracked .claude/agent-memory edits: mi = index vs HEAD, mw = worktree vs HEAD over HEAD's paths only (what a hard reset reverts).
# Both are checked to apply to HEAD, mi is unstaged for the run so no commit takes it, and memback puts them back.
memcheck() {
  GIT_INDEX_FILE="$W/idx" git read-tree HEAD && git diff --binary --cached HEAD -- .claude/agent-memory > "$W/mi" \
    && GIT_INDEX_FILE="$W/idx" git diff --binary -- .claude/agent-memory > "$W/mw" || return 1
  for f in mi mw; do [ ! -s "$W/$f" ] || GIT_INDEX_FILE="$W/idx" git apply --cached --check "$W/$f" 2>/dev/null || return 1; done
}
memcheck || unmeasurable "memory edits"
memback() { { [ -z "${1:-}" ] || [ ! -s "$W/mw" ] || git apply "$W/mw"; } && { [ ! -s "$W/mi" ] || git apply --cached "$W/mi"; }; }
[ ! -s "$W/mi" ] || git reset -q -- .claude/agent-memory
for i in "${!ids[@]}"; do
  u="${ids[$i]}"; b="${brs[$i]}"
  git diff --no-renames --binary "$baseline" "$b" -- . ':!.claude' > "$W/p"
  if [ -s "$W/p" ] && ! git apply --3way --index < "$W/p" >/dev/null 2>&1; then
    git diff --name-only --diff-filter=U > "$W/u"
    [ -s "$W/u" ] || git diff --no-renames --name-only "$baseline" "$b" -- . ':!.claude' > "$W/u"
    while IFS= read -r p; do echo "join: conflict $u $p"; done < "$W/u"
    git reset -q --hard "$last"; memback tree; exit 1
  fi
  git commit -q --allow-empty -m "chore(wave-join): $b ($u)" || { memback; unmeasurable "commit failed $u"; }
  last="$(git rev-parse HEAD)"; echo "join: merged $u $(git rev-parse --short "$last")"
done
regen=none
if [ -f bin/cli.js ]; then
  node bin/cli.js --update --force-render >/dev/null 2>&1
  git add -A -- . ':!.claude/agent-memory'
  if ! git diff --cached --quiet; then
    git commit -q -m "chore(wave-join): regenerate derived copies" || { memback; unmeasurable "commit failed regen"; }
    regen="$(git rev-parse --short HEAD)"
  fi
fi
memback; echo "join: regenerated $regen"
for b in "${brs[@]}"; do
  wt="$(git worktree list --porcelain | awk -v b="refs/heads/$b" '/^worktree /{p=substr($0,10)} $0=="branch " b{print p}')"
  [ -n "$wt" ] && [ "$wt" != "$top" ] || continue
  git worktree remove "$wt" >/dev/null 2>&1 || echo "join: kept $b"
done
echo "join: done units=$(IFS=,; echo "${ids[*]}")"
