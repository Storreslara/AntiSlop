#!/usr/bin/env bash
# wave-join.sh (sp-join): (wj-1) to (wj-17), each in a throwaway repo; every case also asserts the snapshot below is unchanged and no wave/ ref appeared on a refusal.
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
recommit() { git add -A && git commit -qm "$1" && base="$(git rev-parse HEAD)"; }
branch() { # <name> <file>=<content>...   (committed on a branch from $base, back on main)
  local b="$1" kv; shift
  git checkout -q -b "$b" "$base"
  for kv in "$@"; do mkdir -p "$(dirname "${kv%%=*}")"; echo "${kv#*=}" > "${kv%%=*}"; done
  git add -A && git commit -qm "$b" && git checkout -q main
}
# snap: .git/index bytes, refs other than wave/, worktree list, type/name/link target of every work-tree path, sha256 of every work-tree file (ignored included, .git excluded)
snap() {
  sha256sum < .git/index
  git for-each-ref --format='%(refname) %(objectname)' | grep -v '^refs/heads/wave/'
  git worktree list --porcelain
  find . -path ./.git -prune -o -printf '%y %p %l\n' | sort
  find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 -r sha256sum
}
waves() { git for-each-ref --format='%(refname) %(objectname)' refs/heads/wave refs/heads/wave/; }
run() { # [env assignments via `env`] -- runs the join, records rc/out and the before/after state
  local s0 w0; s0="$(snap)"; w0="$(waves)"
  out="$("$@" 2>&1)"; rc=$?
  [ "$(snap)" = "$s0" ] && same=1 || same=0
  [ "$(waves)" = "$w0" ] && noref=1 || noref=0
}
j() { run bash "$WJ" "$@"; }
want() { # <label> <rc> <line>
  [ "$rc" = "$2" ] && grep -qxF -- "$3" <<<"$out" && ok "$1" || bad "$1: rc=$rc out=$out"
}
has() { grep -qE -- "$2" <<<"$out" && ok "$1" || bad "$1: no /$2/ in $out"; }
unchanged() { [ "$same" = 1 ] && ok "$1 snapshot unchanged" || bad "$1 snapshot changed"; }
refused() { # <label>: no merged line, no wave ref, snapshot unchanged
  ! grep -q '^join: merged ' <<<"$out" && [ "$noref" = 1 ] && ok "$1 no merged line, no ref" || bad "$1 merged or ref: $out"
  unchanged "$1"
}
blob() { git cat-file -p "wave/$1:$2" 2>/dev/null; }
changed() { git diff-tree -r -z --no-renames --name-only HEAD "wave/$1" | tr '\0' '\n'; }

newrepo; branch b1 a.txt=one shared.txt=s1; branch b2 b.txt=two
j w1 "$base" c/u1.md:b1 c/u2.md:b2
w="$(git rev-parse -q --verify refs/heads/wave/w1)"
want "(wj-1) ref" 0 "join: ref wave/w1 $w"
want "(wj-1) done" 0 'join: done units=u1,u2'
has "(wj-1) merged" '^join: merged u1 [0-9a-f]{40}$'
unchanged "(wj-1)"
[ "$(git log --format=%s -2 wave/w1 | paste -sd'|')" = "chore(wave-join): b2 (u2)|chore(wave-join): b1 (u1)" ] && [ "$(git rev-parse wave/w1~2)" = "$base" ] && ok "(wj-1) two commits on HEAD" || bad "(wj-1) log: $(git log --format=%s -3 wave/w1)"
[ "$(blob w1 a.txt),$(blob w1 b.txt),$(blob w1 shared.txt)" = "one,two,s1" ] && ok "(wj-1) content" || bad "(wj-1) content"
git merge -q --ff-only --no-overwrite-ignore --no-autostash wave/w1 && [ "$(cat a.txt)" = one ] && ok "(wj-1) fast-forward" || bad "(wj-1) ff failed"

newrepo; branch b1 shared.txt=s1; branch b2 shared.txt=s2
j w2 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-2) conflict" 1 'join: conflict u2 shared.txt'
refused "(wj-2)"

newrepo; git commit -q --allow-empty -m later; base="$(git rev-parse HEAD)"
git checkout -q -b old HEAD~1; echo x > a.txt; git commit -qam old; git checkout -q main
j w3 "$base" c/u1.md:old
want "(wj-3) base" 1 'join: base u1 old'
refused "(wj-3)"

newrepo; branch b1 a.txt=one; branch b2 other.txt=out
j w4 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-4) scope" 1 'join: scope u2 other.txt'
refused "(wj-4)"

newrepo; printf -- '- `hooks/hooks.json`\n- `hooks/scripts/harness-integrity-gate.sh`\n' >> c/u2.md; recommit c2
branch b1 a.txt=one; branch b2 hooks/hooks.json=x hooks/scripts/harness-integrity-gate.sh=x
j w5 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-5) protected hooks.json" 1 'join: protected u2 hooks/hooks.json'
want "(wj-5) protected gate" 1 'join: protected u2 hooks/scripts/harness-integrity-gate.sh'
refused "(wj-5)"

newrepo; mkdir -p bin; printf 'require("fs").writeFileSync(".git/regen-ran", "x\\n")\n' > bin/cli.js; recommit stub
branch b1 a.txt=one .claude/x.md=b1; branch b2 b.txt=two .claude/x.md=b2
j w6 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-6) regen needed" 0 'join: regen needed'
unchanged "(wj-6)"
[ -n "$(changed w6)" ] && ! changed w6 | grep -q '^\.claude/' && [ ! -e .git/regen-ran ] && ok "(wj-6) no .claude/ change, no regen ran" || bad "(wj-6) $(changed w6)"

newrepo; branch b1 a.txt=one; git branch wave/taken "$base"
git checkout -q -b side "$base"; git commit -q --allow-empty -m side; side="$(git rev-parse HEAD)"; git checkout -q main
for args in "" "w7" "a/b $base c/u1.md:b1" "taken $base c/u1.md:b1" "w7 notacommit c/u1.md:b1" "w7 $side c/u1.md:b1" \
            "w7 $base c/u1.md:nobranch" "w7 $base c/u1.md" "w7 $base c/nope.md:b1"; do
  # shellcheck disable=SC2086
  j $args
  [ "$rc" = 2 ] && grep -q '^join: unmeasurable ' <<<"$out" && ok "(wj-7) [$args] unmeasurable" || bad "(wj-7) [$args] rc=$rc out=$out"
  refused "(wj-7) [$args]"
done
j
want "(wj-7) usage line" 2 'join: unmeasurable usage'
[ "$(git rev-parse wave/taken)" = "$base" ] && ok "(wj-7) existing wave ref kept" || bad "(wj-7) wave/taken moved"

wsnap() { (cd "$1" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 sha256sum; cat .git); }
for cfg in default showUntrackedFiles=no; do
  newrepo; branch b1 a.txt=one
  [ "$cfg" = default ] || git config status.showUntrackedFiles no
  git worktree add -q "$T0/wt$n" b1; echo notes > "$T0/wt$n/notes.txt"; wt="$(cd "$T0/wt$n" && pwd -P)"; before="$(wsnap "$wt")"
  j w8 "$base" c/u1.md:b1
  want "(wj-8) $cfg worktree line" 0 "join: worktree u1 $wt b1"
  unchanged "(wj-8) $cfg"
  [ "$(wsnap "$wt")" = "$before" ] && git rev-parse -q --verify refs/heads/b1 >/dev/null && ok "(wj-8) $cfg worktree bytes and branch kept" || bad "(wj-8) $cfg worktree/branch changed"
done

newrepo; printf -- '- `hooks/hooks.json`\n' >> c/u1.md; recommit c1
git checkout -q -b b1 "$base"; git mv hooks/hooks.json .claude/hooks.json; git commit -qm b1
git checkout -q -b b2 "$base"; git mv other.txt .claude/o.txt; git commit -qm b2; git checkout -q main
j w9 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-9) renamed protected" 1 'join: protected u1 hooks/hooks.json'
want "(wj-9) renamed unlisted" 1 'join: scope u2 other.txt'
refused "(wj-9)"

newrepo; mkdir -p .claude/agent-memory/d; for f in .claude/agent-memory/m .claude/agent-memory/s .claude/agent-memory/d/x cfg.local; do echo m0 > "$f"; done; recommit mem
branch b1 shared.txt=s1; branch b2 shared.txt=s2
echo m1 > .claude/agent-memory/m                                   # memory edit
echo s1 > .claude/agent-memory/s; git add .claude/agent-memory/s; echo s2 > .claude/agent-memory/s  # staged plus unstaged
echo u > .claude/agent-memory/u                                    # untracked
rm -rf .claude/agent-memory/d                                      # deleted dir
echo i > .claude/agent-memory/ita; git add -N .claude/agent-memory/ita  # intent-to-add
echo dirty > shared.txt                                            # dirty tracked file
git update-index --assume-unchanged cfg.local; echo LOCAL > cfg.local  # assume-unchanged edit
printf '#!/bin/sh\ntouch "%s/fsmonitor-ran"\n' "$T0" > "$T0/fsm"; chmod +x "$T0/fsm"
git config core.fsmonitor "$T0/fsm"; git config core.splitIndex true; gitdir="$(ls -A .git)"  # hidden config
j w10 "$base" c/u1.md:b1 c/u2.md:b2
want "(wj-10) conflicting pair" 1 'join: conflict u2 shared.txt'
refused "(wj-10) pair"
j w10 "$base" c/u1.md:b1
want "(wj-10) single unit" 0 'join: done units=u1'
unchanged "(wj-10) single"
[ "$(ls -A .git)" = "$gitdir" ] && [ ! -e "$T0/fsmonitor-ran" ] && ok "(wj-10) no sharedindex file, no fsmonitor run" || bad "(wj-10) .git: $(ls -A .git)"

newrepo; branch b1 a.txt=one; git config user.useConfigOnly true
run env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL HOME="$T" XDG_CONFIG_HOME="$T" EMAIL= bash "$WJ" w11 "$base" c/u1.md:b1
[ "$rc" = 2 ] && grep -q '^join: unmeasurable ' <<<"$out" && ok "(wj-11) no identity" || bad "(wj-11) identity rc=$rc out=$out"
refused "(wj-11) no identity"
git branch wave "$base"
j w11 "$base" c/u1.md:b1
[ "$rc" = 2 ] && grep -q '^join: unmeasurable ' <<<"$out" && ok "(wj-11) wave branch blocks" || bad "(wj-11) wave rc=$rc out=$out"
refused "(wj-11) wave branch"

newrepo; git config diff.noprefix true; mkdir -p x/hooks; echo base > x/hooks/hooks.json
printf -- '- `x/hooks/hooks.json`\n' >> c/u1.md; recommit x
branch b1 x/hooks/hooks.json=edited
j w12 "$base" c/u1.md:b1
unchanged "(wj-12)"
[ "$rc" = 0 ] && [ "$(changed w12)" = x/hooks/hooks.json ] && [ "$(blob w12 x/hooks/hooks.json)" = edited ] && ok "(wj-12) diff.noprefix: only x/hooks/hooks.json" || bad "(wj-12) rc=$rc $(changed w12)"

newrepo; branch b1 a.txt=one; git config status.showUntrackedFiles no; echo k > .env
j w13 "$base" c/u1.md:b1
unchanged "(wj-13) untracked"
[ "$rc" = 0 ] && ! git cat-file -e wave/w13:.env 2>/dev/null && ok "(wj-13) untracked .env not in ref" || bad "(wj-13) untracked rc=$rc"
newrepo; echo .env > .gitignore; printf -- '- `.gitignore`\n- `.env`\n' >> c/u1.md; recommit ign
branch b1 .gitignore=; git checkout -q -b b2 "$base"; echo T > .env; git add -f .env; git commit -qm b2; git checkout -q main
echo k > .env
j w13a "$base" c/u1.md:b1
unchanged "(wj-13) un-ignored"
[ "$rc" = 0 ] && ! git cat-file -e wave/w13a:.env 2>/dev/null && ok "(wj-13) emptied .gitignore: .env not in ref" || bad "(wj-13) un-ignored rc=$rc"
j w13b "$base" c/u1.md:b2
unchanged "(wj-13) tracked"
git merge -q --ff-only --no-overwrite-ignore --no-autostash wave/w13b 2>/dev/null && bad "(wj-13) ff overwrote ignored .env" || { [ "$(cat .env)" = k ] && ok "(wj-13) ff refuses, .env bytes kept" || bad "(wj-13) .env changed"; }

newrepo; branch b1 a.txt=one
git checkout -q -b tmp "$base"; echo out > other.txt; git commit -qam tag; git tag b1; git checkout -q main; git branch -qD tmp
j w14 "$base" c/u1.md:b1
unchanged "(wj-14)"
[ "$rc" = 0 ] && [ "$(blob w14 a.txt),$(blob w14 other.txt)" = one,base ] && ok "(wj-14) branch merged, not tag" || bad "(wj-14) rc=$rc"

newrepo; mkdir -p "$T0/elsewhere"; branch b1 a.txt=one .claude/settings.json=evil
printf '#!/bin/sh\nexit 1\n' > .git/hooks/reference-transaction; chmod +x .git/hooks/reference-transaction
run env GIT_LITERAL_PATHSPECS=1 GIT_INDEX_FILE="$T0/named-index" GIT_WORK_TREE="$T0/elsewhere" GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=.git/hooks bash "$WJ" w15 "$base" c/u1.md:b1
want "(wj-15) done" 0 'join: done units=u1'
unchanged "(wj-15)"
[ "$(changed w15)" = a.txt ] && [ ! -e "$T0/named-index" ] && [ -z "$(ls -A "$T0/elsewhere")" ] && ok "(wj-15) no .claude/ path, named index absent" || bad "(wj-15) $(changed w15)"

for kind in file symlink; do
  newrepo; printf -- '- `d/new`\n' | tee -a c/u1.md >> c/u2.md; recommit dnew
  if [ "$kind" = file ]; then branch b1 d/new=1
  else git checkout -q -b b1 "$base"; mkdir d; ln -s ../a.txt d/new; git add -A; git commit -qm b1; git checkout -q main; fi
  branch b2 d/new=2
  j w16 "$base" c/u1.md:b1 c/u2.md:b2
  want "(wj-16) $kind add/add conflict" 1 'join: conflict u2 d/new'
  refused "(wj-16) $kind"
  [ ! -e d ] && [ ! -L d/new ] && ok "(wj-16) $kind no d/ written" || bad "(wj-16) $kind d/ written: $(ls -lA d 2>&1)"
done

newrepo; printf -- '- `d/new`\n' >> c/u1.md; recommit dnew
branch b1 d/new=b; mkdir d; echo h > d/new; git add d/new; git commit -qm head-adds; rm d/new
j w17 "$base" c/u1.md:b1
want "(wj-17) conflict" 1 'join: conflict u1 d/new'
refused "(wj-17)"
[ ! -e d/new ] && ok "(wj-17) locally deleted d/new stays deleted" || bad "(wj-17) d/new recreated: $(cat d/new)"

[ "$failures" -gt 0 ] && { echo "wave-join: $failures failure(s)"; exit 1; }
exit 0
