Unit: il-collect

## Objective
Plan U2, D4 in `docs/plans/2026-11-19-crsi-memory.md`. Add `collect [--project <dir>]` to `bin/improvement-ledger.js`. The project dir defaults to the git toplevel. Each run appends ONE JSON line to `<project>/.claude/improvement-ledger/signals.jsonl` with these keys:
- `ts`
- `plugin_version` and `gating_mode`: from `.claude/persona-config.json`, with the same `off`-only rule as ADR-0038
- `totals`: `{units, pass, fail_blocks, cap_hit, overturned, escaped_defects}`
- `units[]`: `{id, first_ts, pass_ts, fail_blocks, fail_classes, tier, refutation:{confirmed, refuted, uncertain}}`

Read markers through `bin/outcome-classes.js`. `tier` and `refutation` come from each FAIL block's `tier:` and `refutation:` lines. `overturned` is the number of `*.fail.overturned` files, which never count as FAIL blocks. `escaped_defects` counts commits whose subject matches `^fix\(<id>\)` and whose committer date is later than that unit's `pass_ts`. Store counts and class labels only, never block text.

Add cases `(il-5)`-`(il-7)` above the suite's `failures > 0` exit. They build a temp git repo fixture:
- `u1.pass`
- `u2.pass` plus a `u2.fail.overturned` file holding one `FAIL u2 <ts>` header
- `u3.fail` with two FAIL blocks, both containing `SECRET-DEFECT-TEXT`
- one `fix(u1)` commit dated after u1's PASS, and one dated before it

Add one `[Unreleased]` bullet naming `il-collect`.

## Retrieval
No tracker issue. Plan U2 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), only via `node bin/cli.js --update --force-render`

## Do NOT touch
- `bin/outcome-classes.js`, `scripts/`, `bin/cli.js`, `tests/validate.sh`, `hooks/`, `agents/`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-[5-7]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `3`
   mutation: count `.fail.overturned` files as FAIL blocks (fixture `fail_blocks` becomes 3) → (il-5) FAIL, exit 1.
2. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-6\)'`
   exit: 0
   stdout: `1`; the case asserts `escaped_defects` is `1`
   mutation: drop the committer-date comparison → `escaped_defects` is 2, `FAIL (il-6)`.
3. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-7\)'`
   exit: 0
   stdout: `1`; the case runs `grep -rc SECRET-DEFECT-TEXT` over the fixture's ledger dir and expects no match
   mutation: write each block's text into `units[]` → `0`, exit 1.
4. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4` (il-ledger cases still pass)
5. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
