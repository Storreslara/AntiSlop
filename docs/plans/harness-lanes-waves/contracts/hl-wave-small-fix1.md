Unit: hl-wave-small

## Objective
fix-of: 2026-11-24T21:08:55Z
diagnosis: none
The FAIL was a contract format defect, not a code defect: criteria 1-6 of `hl-wave-small.md` had no indented `exit:`/`stdout:` lines, so `review-precheck.sh` read want=none and glued trailing prose into each command. No code change. Re-review the existing commit f1a1e12f against the same checks, restated below with `exit:`/`stdout:` lines. Run precheck with `--contract` set to this file and a baseline at or after the commit that adds it (`hl-wave-small.md` at e10e0a5e still carries the defect). Objective, scope and mutations are those of `hl-wave-small.md`.

## Affected files
- `bin/wave-proof.sh`
- `tests/wave-proof.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `bin/unit-bookkeeping.sh`, `bin/unit-size.sh`, `agents/`
- `.claude-plugin/plugin.json`, `package.json`

## Acceptance criteria
1. run: `bash tests/wave-proof.test.sh 2>&1 | grep -cE '^OK +\(hl-w[1-5]\)'`
   exit: 0
   stdout: `5`
   mutation: restore `[ "$heavy" -ge 2 ] || fail lane` → (hl-w1) FAIL, prints `4`.
2. run: `bash tests/wave-proof.test.sh >/dev/null 2>&1`
   exit: 0
   stdout: empty
   mutation: match release files by whole path only → (hl-w2) FAIL, exit 1.
3. run: `grep -c 'fail lane' bin/wave-proof.sh || true`
   exit: 0
   stdout: `0`
   mutation: restore the `fail lane` line → prints `1`.
4. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-wave-small)'`
   exit: 0
   stdout: `1`
5. run: `cmp bin/wave-proof.sh .claude/bin/wave-proof.sh && echo same`
   exit: 0
   stdout: `same`
   mutation: skip the regeneration → `cmp` differs, exit 1.
6. run: `bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
