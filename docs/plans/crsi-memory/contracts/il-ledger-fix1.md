Unit: il-ledger

## Objective
fix-of: 2026-11-19T20:07:38Z
diagnosis: none

Replay only; no code change. Both FAILs rest on history: the contract was amended after the unit's baseline, so the precheck grades an old copy. Reviewers found the code sound. Make exactly four commits touching code: `git revert --no-edit 65efa47b dcccdcbc` (two commits, newest first), then `git revert --no-edit` each of those two revert commits, newest first, restoring the code. The net tree must equal the tree at 65efa47b for the paths below. Make no other edit.

## Retrieval
No tracker issue. Plan U1 in `docs/plans/2026-11-19-crsi-memory.md`; original contract `docs/plans/crsi-memory/contracts/il-ledger.md`.

## Affected files
- `bin/outcome-classes.js`
- `scripts/unit-outcomes.js`
- `tests/unit-outcomes.test.js`
- `tests/fail-record-refutation.test.sh`
- `bin/improvement-ledger.js`
- `bin/cli.js`
- `.gitignore`
- `tests/improvement-ledger.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/bin/outcome-classes.js`, `.claude/persona-config.json` (via revert only)

## Do NOT touch
- `hooks/`, `agents/`, `templates/`, `adapters/`, `docs/`

## Acceptance criteria
1. run: `bash docs/plans/crsi-memory/criteria/il-ledger-parity.sh 065ebad4 && node tests/unit-outcomes.test.js >/dev/null`
   exit: 0
   stdout: `parity: 356 lines`
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
3. run: `R=$PWD; T=$(mktemp -d); H=$(mktemp -d); (cd $T && git init -q && HOME=$H node $R/bin/cli.js --yes >/dev/null 2>&1); ls $T/.claude/bin/improvement-ledger.js $T/.claude/bin/outcome-classes.js >/dev/null && grep -cx '.claude/improvement-ledger/' $T/.gitignore`
   exit: 0
   stdout: `1`
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory' && git check-ignore -q .claude/improvement-ledger/x` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
6. run: `git diff --quiet 65efa47b HEAD -- bin scripts tests .gitignore CHANGELOG.md .claude/bin .claude/persona-config.json`
   exit: 0
   stdout: empty
   mutation: change one byte in `bin/outcome-classes.js` and commit it, then exit is 1.
7. run: `git rev-list --count 821d5f83..HEAD -- bin scripts tests .gitignore CHANGELOG.md .claude/bin .claude/persona-config.json`
   exit: 0
   stdout: `4`
   [the four replay commits; docs-only commits do not count]
