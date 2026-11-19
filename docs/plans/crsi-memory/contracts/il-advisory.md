Unit: il-advisory

## Objective
Plan U4, D9. Add `advisory <task-id> PASS|FAIL --classes <csv> --tier <haiku|sonnet|opus|unknown> [--project <dir>]` to `bin/improvement-ledger.js`.
- Mode: `<project>/.claude/persona-config.json`; only `off` counts (ADR-0038).
- `off`: append `{ts, unit, verdict, classes, tier}` to `.claude/improvement-ledger/advisory-outcomes.jsonl`. A class not in `bin/outcome-classes.js` `CLASSES`, or a bad tier, exits 2. Never touch `.claude/reviewed/`.
- Otherwise: exit 0, create and write nothing.

`agents/reviewer.md`'s review-gating-off bullet gains: under `off`, after the verdict, run `node .claude/bin/improvement-ledger.js advisory <task-id> <verdict> --classes <csv> --tier <Implementer tier>` (labels only). ADR-0038 gains `## Amendment (<date>): advisory outcome records`: `off` writes one `advisory-outcomes.jsonl` line, still no marker, so the 2-FAIL cap, ratchet and `fail-count.sh` never see it.

Cases `(il-11)`-`(il-12)` above `failures > 0`; `[Unreleased]` bullet: `il-advisory`. Avoid the `c41_pattern` phrases of `tests/harness-integrity-gate.test.sh`.

## Retrieval
No tracker issue. Plan U4 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `agents/reviewer.md`
- `docs/adr/0038-review-gating-runtime-switch.md`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/agents/reviewer.md`, `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `bin/fail-count.sh`, `hooks/`, `templates/`, `adapters/`, `bin/cli.js`, other `agents/`
- existing ADR-0038 lines (append only; rgo-5/rgo-6 errors are scribe's)

## Acceptance criteria
1. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-11\)'`
   exit: 0
   stdout: `1`
   (`advisory t1 FAIL --classes vacuous --tier haiku` gives one jsonl line, no `.claude/reviewed/`; `bash bin/fail-count.sh t1 "$T"` prints `0`)
   mutation: also write `.claude/reviewed/t1.fail` → `0`, exit 1.
2. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-12\)'`
   exit: 0
   stdout: `1`
   (`enforce`/absent key: exit 0, no ledger dir)
   mutation: ignore the mode → `0`, exit 1.
3. run: `A=docs/adr/0038-review-gating-runtime-switch.md; grep -c 'improvement-ledger.js advisory' agents/reviewer.md; grep -c '^## Amendment (' $A; awk '/^## Amendment/{n++} n==2' $A | grep -oE 'advisory-outcomes\.jsonl|fail-count\.sh|2-FAIL cap' | sort -u | wc -l | tr -d ' '`
   exit: 0
   stdout: `1` then `2` then `3`
   (baseline: `0`, `1`, `0`)
   mutation: drop the reviewer sentence → `0` first.
4. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10)\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `10`
5. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
