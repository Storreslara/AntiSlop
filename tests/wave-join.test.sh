#!/usr/bin/env bash
# wave-join.sh (sp-join): (wj-1) to (wj-14), each in a throwaway repo; (wj-6) .claude/ edits land nowhere, `join: regen needed` is printed and no regen command runs; (wj-8) a unit worktree with an untracked notes.txt is left byte for byte, with and without status.showUntrackedFiles=no, a `join: worktree` line names it and its branch still exists; (wj-10) any .claude/agent-memory change stops the join; (wj-12) diff.noprefix and (wj-13) status.showUntrackedFiles=no cannot defeat the checks; (wj-14) a same-named tag cannot shadow a branch.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WJ="$ROOT/bin/wave-join.sh"
failures=0
ok()  { echo "OK   $*"; }
bad() { echo "FAIL $*"; failures=$((failures + 1)); }
T0="$(mktemp -d)"; trap 'rm -rf "$T0"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
n=0
newrepo() { # fresh repo with contracts c/u1.md (a.txt shared.txt) and c/u2.md (b.txt shared.txt)
  n=$((n + 1)); T="$T0/r$n"; mkdir -p "$T/c" && cd "$T" || exit 1
  git init -q -b main . && export CLAUDE_PROJECT_DIR="$T"
  local u f
  for u in u1:a.txt u2:b.txt; do
    printf 'Unit: %s\n\n## Affected files\n- `%s`\n- `shared.txt`\n- `.claude/x.md`\n' "${u%%:*}" "${u##*:}" > "c/${u%%:*}.md"
  done
  mkdir -p hooks/scripts .claude
  for f in a.txt b.txt shared.txt .claude/x.md hooks/hooks.json hooks/scripts/harness-integrity-gate.sh other.txt; do echo base > "$f"; done
  git add -A && git commit -qm base && base="$(git rev-parse HEAD)"
}
branch() { # <name> <file>=<content>...   (committed on a branch from $base, back on main)
  local b="$1" kv; shift
  git checkout -q -b "$b" "$base"
  for kv in "$@"; do mkdir -p "$(dirname "${kv%%=*}")"; echo "${kv#*=}" > "${kv%%=*}"; done
  git add -A && git commit -qm "$b" && git checkout -q main
}
run() { out="$(bash "$WJ" "$@" 2>&1)"; rc=$?; }
want() { # <label> <rc> <line>
  [ "$rc" = "$2" ] && grep -qxF -- "$3" <<<"$out" && ok "$1" || bad "$1: rc=$rc out=$out"
}
has() { grep -qE -- "$2" <<<"$out" && ok "$1" || bad "$1: no /$2/ in $out"; }

newrepo; branch b1 a.txt=one shared.txt=s1; branch b2 b.txt=two
run "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-1) done" 0 'join: done units=u1,u2'
has "(wj-1) merged in order" '^join: merged u1 [0-9a-f]{7,}$'
[ "$(git log --format=%s -3 | sed -n 1,2p | paste -sd'|')" = "chore(wave-join): b2 (u2)|chore(wave-join): b1 (u1)" ] && ok "(wj-1) squash commits" || bad "(wj-1) log: $(git log --format=%s -3)"
[ "$(cat a.txt b.txt | paste -sd,)" = "one,two" ] && ok "(wj-1) content" || bad "(wj-1) content"

newrepo; branch b1 shared.txt=s1; branch b2 shared.txt=s2
run "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-2) conflict" 1 'join: conflict u2 shared.txt'
has "(wj-2) first merged" '^join: merged u1 '
[ "$(cat shared.txt)" = s1 ] && [ -z "$(git status --porcelain)" ] && ok "(wj-2) first kept, tree clean" || bad "(wj-2) state: $(git status --porcelain)"

newrepo; git commit -q --allow-empty -m later; base="$(git rev-parse HEAD)"
git checkout -q -b old HEAD~1; echo x > a.txt; git commit -qam old; git checkout -q main
run "$base" c/u1.md:old
want "(wj-3) base" 1 'join: base u1 old'
[ "$(git rev-parse HEAD)" = "$base" ] && ok "(wj-3) nothing merged" || bad "(wj-3) merged"

newrepo; branch b1 a.txt=one; branch b2 other.txt=out
run "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-4) scope" 1 'join: scope u2 other.txt'
[ "$(git rev-parse HEAD)" = "$base" ] && ok "(wj-4) nothing merged" || bad "(wj-4) merged"

newrepo
printf -- '- `hooks/hooks.json`\n- `hooks/scripts/harness-integrity-gate.sh`\n' >> c/u2.md; git commit -qam c2; base="$(git rev-parse HEAD)"
branch b1 a.txt=one; branch b2 hooks/hooks.json=x hooks/scripts/harness-integrity-gate.sh=x
run "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-5) protected hooks.json" 1 'join: protected u2 hooks/hooks.json'
want "(wj-5) protected gate" 1 'join: protected u2 hooks/scripts/harness-integrity-gate.sh'
[ "$(git rev-parse HEAD)" = "$base" ] && ok "(wj-5) nothing merged" || bad "(wj-5) merged"

newrepo; mkdir -p bin; printf 'require("fs").writeFileSync(".git/regen-ran", "x\\n")\n' > bin/cli.js
git add -A && git commit -qm stub && base="$(git rev-parse HEAD)"
branch b1 a.txt=one .claude/x.md=b1; branch b2 b.txt=two .claude/x.md=b2
run "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-6) done" 0 'join: done units=u1,u2'
want "(wj-6) regen needed" 0 'join: regen needed'
[ "$(cat .claude/x.md)" = base ] && [ -z "$(git log --format=%H "$base..HEAD" -- .claude)" ] && ok "(wj-6) .claude edits dropped" || bad "(wj-6) .claude: $(git log --stat "$base..HEAD")"
[ ! -e .git/regen-ran ] && [ -z "$(git status --porcelain -uall)" ] && ok "(wj-6) no regen command ran" || bad "(wj-6) regen ran: $(git status --porcelain -uall)"

newrepo
run
want "(wj-7) usage" 2 'join: unmeasurable usage'
run notacommit c/u1.md:main
has "(wj-7) bad baseline" '^join: unmeasurable '; [ "$rc" = 2 ] || bad "(wj-7) bad baseline rc=$rc"
run "$base" c/nope.md:main
has "(wj-7) contract absent" '^join: unmeasurable '; [ "$rc" = 2 ] || bad "(wj-7) contract rc=$rc"
echo dirt > untracked.txt
run "$base" c/u1.md:main
has "(wj-7) dirty tree" '^join: unmeasurable '; [ "$rc" = 2 ] || bad "(wj-7) dirty rc=$rc"
rm untracked.txt

snap() { (cd "$1" 2>/dev/null && find . -type f -print0 | sort -z | xargs -0 sha256sum); }
for cfg in default showUntrackedFiles=no; do
  newrepo; branch b1 a.txt=one
  [ "$cfg" = default ] || git config status.showUntrackedFiles no
  git worktree add -q "$T0/wt$n" b1; echo notes > "$T0/wt$n/notes.txt"; wt="$(cd "$T0/wt$n" && pwd -P)"; before="$(snap "$wt")"
  run "$base" c/u1.md:b1
  want "(wj-8) $cfg done" 0 'join: done units=u1'
  want "(wj-8) $cfg worktree line" 0 "join: worktree u1 $wt b1"
  [ -f "$wt/notes.txt" ] && [ "$(snap "$wt")" = "$before" ] && git rev-parse -q --verify refs/heads/b1 >/dev/null && ok "(wj-8) $cfg worktree untouched, branch kept" || bad "(wj-8) $cfg worktree/branch changed"
done

newrepo; git checkout -q -b b1 "$base"; git mv hooks/hooks.json .claude/hooks.json; git commit -qm b1; git checkout -q main
git checkout -q -b b2 "$base"; git mv other.txt .claude/o.txt; git commit -qm b2; git checkout -q main
printf -- '- `hooks/hooks.json`\n' >> c/u1.md; git commit -qam c1; base2="$(git rev-parse HEAD)"
git rebase -q --onto "$base2" "$base" b1 && git rebase -q --onto "$base2" "$base" b2 && git checkout -q main
run "$base2" c/u1.md:b1 c/u2.md:b2
want "(wj-9) renamed protected" 1 'join: protected u1 hooks/hooks.json'
has "(wj-9) renamed unlisted" '^join: scope u2 other.txt$'
[ "$(git rev-parse HEAD)" = "$base2" ] && ok "(wj-9) nothing merged" || bad "(wj-9) merged"

memstate() { git status --porcelain -uall; find .claude/agent-memory -type f 2>/dev/null | sort | xargs -r md5sum; }
for m in edit untracked deleted ita; do
  newrepo; mkdir -p .claude/agent-memory; echo m0 > .claude/agent-memory/m.md; git add -A && git commit -qm mem && base="$(git rev-parse HEAD)"
  branch b1 a.txt=one
  case "$m" in
    edit) echo m1 > .claude/agent-memory/m.md ;;
    untracked) echo u > .claude/agent-memory/u.md ;;
    deleted) rm -rf .claude/agent-memory ;;
    ita) echo x > .claude/agent-memory/ita.md; git add -N .claude/agent-memory/ita.md ;;
  esac
  before="$(memstate)"
  run "$base" c/u1.md:b1
  want "(wj-10) $m memory stops" 2 'join: unmeasurable dirty tree'
  [ "$(memstate)" = "$before" ] && [ "$(git rev-parse HEAD)" = "$base" ] && ok "(wj-10) $m: nothing changed" || bad "(wj-10) $m: $(memstate)"
done

newrepo; branch b1 a.txt=one
printf '#!/bin/sh\nexit 1\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
run "$base" c/u1.md:b1
want "(wj-11) commit failed" 2 'join: unmeasurable commit failed u1'
grep -q 'join: done' <<<"$out" && bad "(wj-11) done printed" || ok "(wj-11) no done"

newrepo; git config diff.noprefix true; mkdir -p x/hooks; echo base > x/hooks/hooks.json
printf -- '- `x/hooks/hooks.json`\n' >> c/u1.md; git add -A && git commit -qm x && base="$(git rev-parse HEAD)"
branch b1 x/hooks/hooks.json=edited
run "$base" c/u1.md:b1
[ "$(cat hooks/hooks.json)" = base ] && [ "$(cat x/hooks/hooks.json)" = edited ] && ok "(wj-12) diff.noprefix: hooks/hooks.json unchanged" || bad "(wj-12) rc=$rc out=$out hooks=$(cat hooks/hooks.json)"

newrepo; branch b1 a.txt=one; git config status.showUntrackedFiles no; echo k > .env
run "$base" c/u1.md:b1
want "(wj-13) untracked hidden by config" 2 'join: unmeasurable dirty tree'
[ "$(git rev-parse HEAD)" = "$base" ] && ok "(wj-13) nothing committed" || bad "(wj-13) committed: $(git log --stat "$base..HEAD")"

newrepo; branch b1 a.txt=one
git checkout -q -b tmp "$base"; echo out > other.txt; git commit -qam tag; git tag b1; git checkout -q main; git branch -qD tmp
run "$base" c/u1.md:b1
want "(wj-14) tag shadow" 0 'join: done units=u1'
[ "$(cat a.txt other.txt | paste -sd,)" = one,base ] && ok "(wj-14) branch merged, not tag" || bad "(wj-14) content"

[ "$failures" -gt 0 ] && { echo "wave-join: $failures failure(s)"; exit 1; }
exit 0
