Unit: sp-ledger

## Objective
Plan S0 of `docs/plans/2026-11-19-swarm-parallel.md` (owner, 2026-11-20: Open Question 1, option a). Orchestrator step, no writer, no reviewer, nothing committed. Run from the main clone after crsi-followups has landed, before sp-flags:
1. `[ -f .claude/improvement-ledger/ledger.json ] || node .claude/bin/improvement-ledger.js init`
2. `node .claude/bin/improvement-ledger.js open-problem "units run one at a time; swarm predicts R_wall < 1 and R_tokens <= 1.2 over the first 10 wave units"`, which prints a problem id; keep it for the run report.

The name is the prediction text (99 bytes, under the 200-byte limit); no ledger code change. The ledger is gitignored per-clone state (`.gitignore:41`), so the real entry exists only in the clone that ran the step; its lasting record is plan Decision 10. Criteria 1-3 therefore check the command on a temp project and the plan text, and pass on a fresh clone. Mirror: none; the unit edits no shipped file (criterion 3). No CHANGELOG bullet: nothing ships.
`unit-size.sh` measures it full (files=0, reason=empty: its one path is gitignored); no writer is dispatched, so no lane routes it.

## Depends on
None among the swarm units; runs first (plan Decision 8).

## Tests that must stay green
None read this clone's ledger: `tests/improvement-ledger.test.sh` builds its own ledgers in temp repos. Edit no test.

## Affected files
- `.claude/improvement-ledger/ledger.json`

## Do NOT touch
- `bin/improvement-ledger.js`, `.claude/bin/improvement-ledger.js`, any tracked file

## Acceptance criteria
1. run: `d=$(mktemp -d); L=.claude/bin/improvement-ledger.js; T='units run one at a time; swarm predicts R_wall < 1 and R_tokens <= 1.2 over the first 10 wave units'; node $L init --project "$d" && node $L open-problem "$T" --project "$d" >/dev/null && node $L open-problem "$T" --project "$d"; n=$(jq -r '.problems[].name' "$d/.claude/improvement-ledger/ledger.json" 2>/dev/null | grep -cF 'R_tokens <= 1.2'); rm -rf "$d"; echo "$n"; [ "$n" = 1 ]`
   exit: 0
   stdout: `1` then `1`
   mutation: a name over 200 bytes → open-problem refuses, `0` last, exit 1.
2. run: `grep -lF 'open-problem "units run one at a time; swarm predicts R_wall < 1 and R_tokens <= 1.2 over the first 10 wave units"' docs/plans/2026-11-19-swarm-parallel.md docs/plans/swarm-parallel/contracts/sp-ledger.md | wc -l`
   exit: 0
   stdout: `2`
   mutation: change the text in the plan → `1`.
3. run: `git status --porcelain --untracked-files=all -- bin .claude/bin hooks .claude/hooks | wc -l; true`
   exit: 0
   stdout: `0`
   mutation: edit `bin/improvement-ledger.js` → `1`.
