Unit: cf-overwrite

## Objective
Plan unit `cf-overwrite` (F6, Decision 8; owner: report, do not delete). In `bin/cli.js`'s scaffold path, `--overwrite --yes` over an install with `improvement-optimizer` drops it from `personaSelection` (opt-in: `--yes` never selects it) but silently leaves `.claude/agents/improvement-optimizer.md`.
- When `--overwrite` runs over an existing config, for each optional persona (or `researcher`) in the prior `personaSelection` that the new selection drops and whose `.claude/agents/<p>.md` exists, print one line: `Note: <p> is no longer selected; left .claude/agents/<p>.md on disk (delete it to remove the persona).`
- Delete nothing; no selection rule or `--update` change.
- Cases in `tests/cli-backfill.test.js` (names start `(cfo-1)`, `(cfo-2)`), each in a temp git repo, `HOME` a temp dir:
  - `(cfo-1)` install with `--personas=reviewer,improvement-optimizer`, then `--overwrite --yes`: the output has the note for `improvement-optimizer`, and the file still exists
  - `(cfo-2)` `--overwrite` with no selection flag over the same install, and `--overwrite --yes` over a plain `--yes` install, print no `no longer selected` line
- One `[Unreleased]` bullet in `CHANGELOG.md`: `cf-overwrite`.

Tests reading `bin/cli.js` (criterion 3 runs all but validate): 23 suites, incl. cli-backfill, cli-settings-backfill, cli-hook-propagation, filehashes-currency, bin-helpers-scaffold, harness-integrity-gate, improvement-ledger, escalation-retired (needs a mode: all three).

## Retrieval
No tracker issue. Plan unit `cf-overwrite` in `docs/plans/2026-11-20-crsi-followups.md`.

## Affected files
- `bin/cli.js`
- `tests/cli-backfill.test.js`
- `CHANGELOG.md`

## Do NOT touch
- `agents/`, `hooks/`, `templates/`, `adapters/`, `README.md`, other tests
- `OPT_IN_PERSONAS`, `OPTIONAL_PERSONAS` and the `--yes` selection branch

## Acceptance criteria
1. run: `o=$(node tests/cli-backfill.test.js 2>&1); r=$?; grep -oE '^OK +\(cfo-[12]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `2`
   mutation: no note → (cfo-1) FAIL; a note on every `--overwrite` → (cfo-2) FAIL.
2. run: `R=$PWD; T=$(mktemp -d); H=$(mktemp -d); cd $T && git init -q && HOME=$H node $R/bin/cli.js --personas=reviewer,improvement-optimizer >/dev/null 2>&1; HOME=$H node $R/bin/cli.js --overwrite --yes 2>&1 | grep -c "Note: improvement-optimizer is no longer selected; left .claude/agents/improvement-optimizer.md on disk"; ls .claude/agents | grep -c "^improvement-optimizer\.md$"; true`
   exit: 0
   stdout: `1` then `1`
   (baseline: `0` then `1`)
   mutation: delete the file instead → `1` then `0`.
3. run: `bash docs/plans/crsi-followups/criteria/cf-cli-pins.sh`
   exit: 0
   stdout: empty
   (about 95 s)
4. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
