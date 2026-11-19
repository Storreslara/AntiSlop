Unit: il-collectadv

## Objective
Plan unit `il-collectadv` (after il-advpass, before U5). `collect` also reads `.claude/improvement-ledger/advisory-outcomes.jsonl` `{ts, unit, verdict, classes, tier}` and gives every row `escaped`.
- Merge: an id with a `.pass` or `.fail` marker keeps its marker row; its advisory lines are ignored. Each other id gets one advisory row from all its lines.
- Advisory row: `first_ts` earliest line; `pass_ts` earliest PASS line, else null; `fail_blocks` FAIL lines; `fail_classes` union of FAIL labels in `CLASSES` order (`[]` for PASS only); `tier` of the last FAIL line, else null; `refutation` all zero; `source: "advisory"`. Marker rows get no `source` key.
- Every row: `escaped`, its `fix(<id>)` commits after `pass_ts` (D4 rule), 0 without `pass_ts`, null without git history. `totals.escaped_defects` sums it (null without history). Totals keep their keys and count advisory rows; `overturned` stays marker-only.
- Read only those five fields; skip unparsable lines and other verdicts. `gating_mode` still comes from persona-config.

Cases `(ila-1)`-`(ila-4)` above `failures > 0`: an `enforce` fixture with marker u1 and advisory lines for u1 (FAIL), a4 (FAIL `vacuous` haiku, then PASS) and a5 (PASS) gives u1's marker row once, a4 `[1,["vacuous"],"haiku"]`, a5 `[0,[],null]`, totals counting 3 units; `fix(a5)` after a5's PASS gives a5 `escaped` 1 and without history every `escaped` is null; a line carrying `"defects":"SECRET-DEFECT-TEXT"` and a non-JSON line leave no trace; `gating_mode` is `enforce`. One `[Unreleased]` bullet: `il-collectadv`.

## Retrieval
No tracker issue. Plan unit `il-collectadv` in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `bin/outcome-classes.js`, `bin/cli.js`, `hooks/`, `agents/`, `templates/`, `docs/`, `tests/validate.sh`
- existing cases, `advisory`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(ila-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
   mutation: count u1's advisory FAIL → (ila-1) FAIL; drop the date check in `escaped` → (ila-2) FAIL; copy whole lines → (ila-3) FAIL.
2. run: `bash docs/plans/crsi-memory/criteria/il-collectadv-parity.sh $(git log -1 --format=%H -- docs/plans/crsi-memory/contracts/il-collectadv.md)`
   exit: 0
   stdout: `parity: ok`
   (no advisory file: equals the contract commit's `collect`, bar `ts`, `escaped`)
   mutation: add `source` to marker rows → `parity: outputs differ`, exit 1.
3. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il-([1-9]|1[012])|ilh-[1-6]|ilp-[1-4])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `22`
4. run: `node bin/cli.js --update >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
