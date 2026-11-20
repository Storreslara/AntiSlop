#!/usr/bin/env bash
# wave-proof.sh (sp-proof): (wp-1) to (wp-9), each in a throwaway repo.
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
want "(wp-4) lane" 1 'proof: fail lane'
run c/u1.md c/s1.md
want "(wp-4) one medium is too few" 1 'proof: fail lane'

mk r1 - $(five r1) CHANGELOG.md
run c/r1.md c/u2.md
want "(wp-5) release-file" 1 'proof: fail release-file r1 CHANGELOG.md'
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

run /nonexistent.md
want "unmeasurable missing" 2 'proof: unmeasurable missing /nonexistent.md'

[ "$failures" -eq 0 ] || exit 1
