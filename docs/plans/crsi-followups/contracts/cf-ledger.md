Unit: cf-ledger

## Objective
Plan unit `cf-ledger` (F2, Decision 4) in `bin/improvement-ledger.js`:
- Top-level usage string: `advisory <task-id> PASS|FAIL [--classes <csv>] --tier <t>`.
- `advisory`: a `--classes` or `--tier` whose next argument starts with `--` exits 2 with `<flag> needs a value`, writing nothing. A trailing `--classes` stays "omitted". `flags()` unchanged.
- `digest --max-bytes <n>`: when `n` is below the header (totals line, plus `truncated: <all> attempts` if any attempt would be cut, each with its newline), exit 2, stdout empty.
- `decide --reason` holding `\n` or `\r` exits 2; ledger bytes unchanged.

Cases `(cfl-1)`-`(cfl-5)` above `failures > 0`: (1) the top-level usage shows `[--classes <csv>]`; (2) `--classes --tier haiku` on PASS and FAIL under `off` exits 2, says `--classes needs a value`, writes nothing; (3) on a 40-attempt fixture `--max-bytes` = header bytes exits 0, prints at most that many bytes ending `truncated: 40 attempts`, and header - 1 exits 2 with empty stdout; (4) a reason with a newline, and one with a CR, exit 2 and leave `ledger.json` byte-identical; (5) three attempts whose `ts` order differs from id order print newest first.
Test hygiene: each `(ilp-n)` case uses its own ledger directory; rename the helper `ssh` to `ss_run`. Keep all case names. One `[Unreleased]` bullet: `cf-ledger`.

## Retrieval
No tracker issue. Plan unit `cf-ledger` in `docs/plans/2026-11-20-crsi-followups.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`
- `.claude/persona-config.json`

## Do NOT touch
- `bin/outcome-classes.js`, `bin/cli.js`, `hooks/`, `agents/`, other tests
- the lines `const none = ...` and `if (verdict === 'FAIL' && none)` (criterion 3 mutates them)

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(cfl-[1-5]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
   mutation: old usage string → (cfl-1) FAIL; read `--tier` as a value → (cfl-2); no header check → (cfl-3); accept a newline → (cfl-4); reverse the sort → (cfl-5).
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il-([1-9]|1[0-9]|2[0-8])|ilh-[1-6]|ilp-[1-4]|ila-[1-4])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `42`
3. run: `bash docs/plans/crsi-followups/criteria/cf-ledger-ilp.sh`
   exit: 0
   stdout: `(ilp-1)`
   (baseline: `(ilp-1) (ilp-2) (ilp-3) (ilp-4)`)
   mutation: keep one shared ledger file → all four.
4. run: `f=tests/improvement-ledger.test.sh; grep -cw ssh $f; grep -c '^ss_run() ' $f; true`
   exit: 0
   stdout: `0` then `1`
   mutation: keep `ssh` → `4` then `0` (the baseline).
5. run: `node bin/cli.js --update >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
