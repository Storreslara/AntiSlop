Unit: cf-ledger

## Objective
Plan unit `cf-ledger` (F2, Decision 4), `bin/improvement-ledger.js`:
- Top-level usage string: `advisory <task-id> PASS|FAIL [--classes <csv>] --tier <t>`.
- `advisory`: a `--classes` or `--tier` followed by an argument starting `--` exits 2, `<flag> needs a value`, writing nothing. Trailing `--classes` stays "omitted"; `flags()` unchanged.
- `digest --max-bytes <n>`: with `n` below the header (totals line, plus `truncated: <all> attempts` if any would be cut, with newlines): exit 2, empty stdout.
- `decide --reason` holding `\n` or `\r` exits 2, ledger unchanged.

Cases `(cfl-1)`-`(cfl-5)` above `failures > 0`: (1) top-level usage shows `[--classes <csv>]`; (2) `--classes --tier haiku` (PASS, FAIL, `off`) exits 2, `--classes needs a value`, writes nothing; (3) 40 attempts: `--max-bytes` = header exits 0, prints at most that many bytes ending `truncated: 40 attempts`; header - 1 exits 2, empty stdout; (4) a reason with a newline or a CR exits 2, `ledger.json` byte-identical; (5) attempts with `ts` order unlike id order print newest first.
Test hygiene: each `(ilp-n)` case uses its own ledger directory; helper `ssh` becomes `ss_run`. Keep case names. One `[Unreleased]` bullet: `cf-ledger`. Mirror via `--update --force-render`: plain `--update` misses same-version edits.

## Retrieval
Plan `docs/plans/2026-11-20-crsi-followups.md`, unit `cf-ledger`; no tracker issue.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`
- `.claude/persona-config.json`

## Do NOT touch
- `bin/outcome-classes.js`, `bin/cli.js`, `hooks/`, `agents/`, other tests
- the lines `const none = ...` and `if (verdict === 'FAIL' && none)` (criterion 3 mutates)

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(cfl-[1-5]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
   mutation: old usage string → (cfl-1) FAIL; read `--tier` as a value → (cfl-2); no header check → (cfl-3); accept a newline → (cfl-4); reverse the sort → (cfl-5).
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il|ilh|ilp|ila)-[0-9]+\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `42`
3. run: `bash docs/plans/crsi-followups/criteria/cf-ledger-ilp.sh`
   exit: 0
   stdout: `(ilp-1)`
   mutation: keep one shared ledger → `(ilp-1) (ilp-2) (ilp-3) (ilp-4)` (the baseline).
4. run: `f=tests/improvement-ledger.test.sh; grep -cw ssh $f; grep -c '^ss_run() ' $f; true`
   exit: 0
   stdout: `0` then `1`
   mutation: keep `ssh` → `4` then `0` (the baseline).
5. run: `cmp -s bin/improvement-ledger.js .claude/bin/improvement-ledger.js && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
