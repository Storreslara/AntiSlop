#!/usr/bin/env bash
# wave-join.sh (sp-join): merges wave branches into the checked-out branch. Usage: wave-join.sh <baseline> <contract>:<branch>...
# Prints `join:` lines on stdout: `done units=<ids>` (exit 0), `base|scope|protected|conflict` lines (exit 1), `unmeasurable <reason>` (exit 2).
set -uo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
W="$(mktemp -d)"
# Unstaged .claude/agent-memory edits: a verbatim copy in $W/mem goes back byte for byte on every exit, signals included.
memback() { [ ! -d "$W/mem" ] || { rm -rf .claude/agent-memory && cp -a "$W/mem" .claude/agent-memory; }; }
trap 'memback || { echo "join: unmeasurable memory restore, copy kept at $W/mem"; exit 2; }; rm -rf "$W"' EXIT
trap 'exit 130' INT; trap 'exit 143' TERM
unmeasurable() { echo "join: unmeasurable $*"; exit 2; }
[ "$#" -ge 2 ] || unmeasurable usage
baseline="$1"; shift
lib="$dir/../hooks/scripts/lib/unit-scope.sh"
{ . "$lib"; } 2>/dev/null && declare -F us_entries >/dev/null || unmeasurable "no unit-scope.sh"
top="$(git rev-parse --show-toplevel 2>/dev/null)" || unmeasurable "not a git repo"
cd "$top" || unmeasurable "no top"
git rev-parse -q --verify "$baseline^{commit}" >/dev/null || unmeasurable "bad baseline $baseline"
[ -z "$(git status --porcelain -- . ':!.claude/agent-memory')" ] || unmeasurable "dirty tree"
[ -z "$(git diff --cached --ita-visible-in-index --name-only -- .claude/agent-memory)" ] || unmeasurable "memory edits"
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
[ ! -d .claude/agent-memory ] || { cp -a .claude/agent-memory "$W/m" && mv "$W/m" "$W/mem"; } || unmeasurable "memory copy"
for i in "${!ids[@]}"; do
  u="${ids[$i]}"; b="${brs[$i]}"
  git diff --no-renames --binary "$baseline" "$b" -- . ':!.claude' > "$W/p"
  if [ -s "$W/p" ] && ! git apply --3way --index < "$W/p" >/dev/null 2>&1; then
    git diff --name-only --diff-filter=U > "$W/u"
    [ -s "$W/u" ] || git diff --no-renames --name-only "$baseline" "$b" -- . ':!.claude' > "$W/u"
    while IFS= read -r p; do echo "join: conflict $u $p"; done < "$W/u"
    git reset -q --hard "$last"; exit 1
  fi
  git commit -q --allow-empty -m "chore(wave-join): $b ($u)" || unmeasurable "commit failed $u"
  last="$(git rev-parse HEAD)"; echo "join: merged $u $(git rev-parse --short "$last")"
done
regen=none
if [ -f bin/cli.js ]; then
  node bin/cli.js --update --force-render >/dev/null 2>&1
  git add -A -- . ':!.claude/agent-memory'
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
