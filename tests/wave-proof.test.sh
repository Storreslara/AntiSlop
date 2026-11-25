#!/usr/bin/env bash
# wave-proof.sh (sp-proof): (wp-1) to (wp-17), less (wp-4), and (hl-w1) to (hl-w5), each in a throwaway repo.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WP="$ROOT/bin/wave-proof.sh"
failures=0
ok()  { echo "OK   $*"; }
bad() { echo "FAIL $*"; failures=$((failures + 1)); }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
git init -q . && mkdir -p tests c
export CLAUDE_PROJECT_DIR="$T"
mk() { # <unit> <deps-csv|-> <path>...
  local u="$1" d="$2" f="c/$1.md" p; shift 2
  { printf 'Unit: %s\n\n' "$u"
    if [ "$d" != - ]; then printf '## Depends on\n'; tr ',' '\n' <<<"$d" | sed 's/^/- /'; printf '\n'; fi
    printf '## Affected files\n'
    for p in "$@"; do printf -- '- `%s`\n' "$p"; done; } > "$f"
}
five() { echo "src/$1/a.js src/$1/b.js src/$1/c.js src/$1/d.js src/$1/e.js"; }
run() { out="$(bash "$WP" "$@" 2>&1)"; rc=$?; }
want() { # <label> <rc> <line>
  [ "$rc" = "$2" ] && grep -qxF -- "$3" <<<"$out" && ok "$1" || bad "$1: rc=$rc out=$out"
}
wantno() { grep -qF -- "$2" <<<"$out" && bad "$1: unexpected '$2' in $out" || ok "$1"; }

mk u1 - $(five u1); mk u2 - $(five u2); mk u3 - $(five u3); mk u4 - $(five u4)
run c/u1.md c/u2.md
want "(wp-1) pass" 0 'proof: pass units=u1,u2'
[ -z "$(git status --short | grep -v '^?? c/\|^?? tests/')" ] && ok "(wp-1) read-only" || bad "(wp-1) wrote files"

run c/u1.md c/u2.md c/u3.md c/u4.md
want "(wp-2) width" 1 'proof: fail width n=4'

mkdir -p .claude && echo '{"reviewGating":{"mode":"off"}}' > .claude/persona-config.json
run c/u1.md c/u2.md
want "(wp-3) gating-off" 1 'proof: fail gating-off'
rm .claude/persona-config.json

mk s1 - src/s1/a.js; mk s2 - src/s2/a.js
run c/s1.md c/s2.md
want "(hl-w1) small units form a wave" 0 'proof: pass units=s1,s2'

mk r1 - $(five r1) CHANGELOG.md
run c/r1.md c/u2.md
want "(wp-5) release-file" 1 'proof: fail release-file r1 CHANGELOG.md'
mk r3 - $(five r3) context-guard/CHANGELOG.md
run c/r3.md c/u2.md
want "(hl-w2) nested CHANGELOG" 1 'proof: fail release-file r3 context-guard/CHANGELOG.md'
mk r4 - $(five r4) x/.claude-plugin/plugin.json
run c/r4.md c/u2.md
want "(hl-w3) nested plugin.json" 1 'proof: fail release-file r4 x/.claude-plugin/plugin.json'
mk r2 - $(five r2) .claude/persona-config.json
run c/r2.md c/u2.md
want "(wp-5) .claude paths skipped" 0 'proof: pass units=r2,u2'

mk o1 - $(five o1) shared/x.js .claude/agents/x.md; mk o2 - $(five o2) shared/x.js .claude/agents/x.md
run c/o1.md c/o2.md
want "(wp-6) write-overlap" 1 'proof: fail write-overlap o1:o2 shared/x.js'
wantno "(wp-6) .claude overlap left out" '.claude/agents'

mk t1 - $(five t1) lib/foo.js; mk t2 - $(five t2) lib/bar.js
printf 'x\n' > tests/foo.test.sh; git add -A >/dev/null 2>&1
printf 'reads lib/foo.js and lib/bar.js\n' > tests/both.test.sh
git add tests >/dev/null 2>&1
run c/t1.md c/t2.md
want "(wp-7) test-read by full path" 1 'proof: fail test-read t1:t2 tests/both.test.sh'
printf 'reads foo.js and bar.js\n' > tests/both.test.sh; git add tests >/dev/null 2>&1
run c/t1.md c/t2.md
want "(wp-7) test-read by basename" 1 'proof: fail test-read t1:t2 tests/both.test.sh'
mk t3 - $(five t3) lib/baz.js tests/both.test.sh
run c/t1.md c/t3.md
want "(wp-7) test written by the other unit" 1 'proof: fail test-read t1:t3 tests/both.test.sh'
run c/t3.md c/t1.md
want "(wp-7) test written by the other unit, reversed" 1 'proof: fail test-read t3:t1 tests/both.test.sh'
printf 'reads foo.js\n' > tests/both.test.sh; git add tests >/dev/null 2>&1
run c/t1.md c/t2.md
want "(wp-7) one unit only is clean" 0 'proof: pass units=t1,t2'

mk g1 - $(five g1) tests/validate.sh; mk g2 - $(five g2) tests/validate.sh
run c/g1.md c/g2.md
want "(wp-8) registry" 1 'proof: fail registry tests/validate.sh'
run --join-owns tests/validate.sh c/g1.md c/g2.md
wantno "(wp-8) --join-owns" 'registry'

mk d1 u1 $(five d1); mk d2 - $(five d2)
run c/d1.md c/d2.md
wantno "(wp-9) dependency outside the wave" 'order'
mk d1 d2 $(five d1)
run c/d1.md c/d2.md
want "(wp-9) order" 1 'proof: fail order d2->d1'
run c/d2.md c/d1.md
want "(wp-9) order, other argument order" 1 'proof: fail order d2->d1'

mk n1 - $(five n1) lib/n1.js; mk n2 - $(five n2) lib/n2.js
mkdir -p tests/fixtures tests/lib
printf 'lib/n1.js lib/n2.js\n' > tests/fixtures/f.test.sh; printf 'lib/n1.js lib/n2.js\n' > tests/lib/h.sh
git add tests >/dev/null 2>&1
run c/n1.md c/n2.md
want "(wp-10) fixtures and helpers are not tests" 0 'proof: pass units=n1,n2'

printf 'data.js rebar.js lib/foo.jsx\n' > tests/h11.test.sh; git add tests >/dev/null 2>&1
run c/t1.md c/t2.md
want "(wp-11) whole path components only" 0 'proof: pass units=t1,t2'

mk v1 - $(five v1) ./shared/x.js; mk v2 - $(five v2) shared/x.js; mk v3 - $(five v3) shared/
run c/v1.md c/v2.md
want "(wp-12) ./ dropped" 1 'proof: fail write-overlap v1:v2 shared/x.js'
run c/v3.md c/v2.md
want "(wp-12) directory overlap" 1 'proof: fail write-overlap v3:v2 shared'

mk d2 - $(five d2); mk d3 '`d2`' $(five d3)
run c/d3.md c/d2.md
want "(wp-13) backticked Depends" 1 'proof: fail order d2->d3'

mk p1 - $(five p1) shared/x.js; mk p2 - $(five p2) shared/x.js
printf 'shared/x.js\n' > tests/h14.test.sh; git add tests >/dev/null 2>&1
run c/p1.md c/p2.md
wantno "(wp-14) both-written file is write-overlap only" 'test-read'
mk w1 - $(five w1) tests/h14w.test.sh; mk w2 - $(five w2) tests/h14w.test.sh
printf 'x\n' > tests/h14w.test.sh; git add tests >/dev/null 2>&1
run c/w1.md c/w2.md
want "(wp-14) both-written test is write-overlap" 1 'proof: fail write-overlap w1:w2 tests/h14w.test.sh'
wantno "(wp-14) both-written test is not a test-read" 'test-read'

mk a16 - $(five a16) bin/alpha.sh; mk b16 - $(five b16) CONTEXT.md
printf 'bash "${BIN}/alpha.sh"; grep x "${ROOT}/CONTEXT.md"\n' > tests/h16.test.sh; git add tests >/dev/null 2>&1
run c/a16.md c/b16.md
want "(wp-16) token that is exactly /p names p" 1 'proof: fail test-read a16:b16 tests/h16.test.sh'

mk a17 - $(five a17) shared/; mk b17 - $(five b17) lib/bee.js
printf 'node ../shared/util.js lib/bee.js\n' > tests/h17.test.sh; git add tests >/dev/null 2>&1
run c/a17.md c/b17.md
want "(wp-17) directory named inside a longer token" 1 'proof: fail test-read a17:b17 tests/h17.test.sh'

N="$(mktemp -d)"; cp -r c "$N/c"
out="$(cd "$N" && bash "$WP" c/u1.md c/u2.md 2>&1)"; rc=$?; rm -rf "$N"
want "(wp-15) no git, no test list" 2 'proof: unmeasurable no test list'

run /nonexistent.md
want "unmeasurable missing" 2 'proof: unmeasurable missing /nonexistent.md'

# (hl-w4)-(hl-w5): the small-lane check runs from a worktree, lane recorded under the main repo
M="$(mktemp -d)"; UB="$ROOT/bin/unit-bookkeeping.sh"
gm() { git -c user.email=t@t -c user.name=t "$@"; }
( cd "$M" && git init -q . && gm commit -q --allow-empty -m base && mkdir -p .claude/bookkeeping \
  && printf '.claude/*\n' > .gitignore && git add .gitignore && gm commit -q -m ignore \
  && printf 'lane: small files=1 reason=paths\n' > .claude/bookkeeping/uw.lane \
  && git worktree add -q "$M-wt" -b uw >/dev/null 2>&1 )
WB="$(git -C "$M" rev-parse HEAD)"
printf 'x\n' > "$M-wt/a.txt"; git -C "$M-wt" add a.txt; gm -C "$M-wt" commit -q -m 'feat(uw): a'
cat > "$M-pre" <<'STUB'
#!/usr/bin/env bash
echo 'precheck: result=pass unit=uw range=a..b fails=0 deferred=0 judge=0'
echo 'size: files=1 lines=1 binary=0'
echo 'criterion 1: pass exit=0'
STUB
printf '## Affected files\n- `a.txt`\n\n## Acceptance criteria\n1. run: `true`\n' > "$M-c.md"
wk() { (cd "$M-wt" && CLAUDE_PROJECT_DIR="$M" UB_PRECHECK="$M-pre" bash "$UB" check uw "$WB" --contract "$M-c.md" | head -n1); }
got="$(wk)"; case "$got" in "check: pass unit=uw "*) ok "(hl-w4) worktree check passes";; *) bad "(hl-w4): $got";; esac
echo y > "$M-wt/b.txt"
got="$(wk)"; [ "$got" = 'check: fail unit=uw reason=uncommitted' ] && ok "(hl-w5) worktree dirt fails" || bad "(hl-w5): $got"
git -C "$M" worktree remove --force "$M-wt" 2>/dev/null; rm -rf "$M" "$M-wt" "$M-pre" "$M-c.md"

[ "$failures" -eq 0 ] || exit 1
