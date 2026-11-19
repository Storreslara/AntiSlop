Unit: il-advpass

## Objective
fix-of: 2026-11-19T22:40:26Z
diagnosis: none

Replay only; no code change. The FAIL was a contract defect: criterion 3 ended in a `grep -c` that exits 1 on a count of 0. spec-master corrected the contract in 9fe3e74a, which is after the unit's baseline, so the precheck would flag the contract as changed. Replay the unit on top of it. Make exactly four code-touching commits: `git revert --no-edit ef61cdfd 918305b9` (two commits, newest first), then `git revert --no-edit` each of those two revert commits, newest first. The net tree must equal the tree at ef61cdfd for the paths below. Make no other edit.

## Retrieval
No tracker issue. Plan `il-advpass` section in `docs/plans/2026-11-19-crsi-memory.md`; original contract `docs/plans/crsi-memory/contracts/il-advpass.md`.

## Affected files
- `bin/improvement-ledger.js`
- `agents/reviewer.md`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/agents/reviewer.md`, `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via revert only)

## Do NOT touch
- `hooks/`, `templates/`, `adapters/`, `docs/`, other `agents/`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(ilp-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il-([1-9]|1[012])|ilh-[1-6])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `18`
3. run: `f=agents/reviewer.md; grep -c 'improvement-ledger.js advisory' $f; grep -c 'once the verdict is decided and before you return it, run' $f; grep -c 'a PASS omits --classes' $f; grep -c 'after the verdict, run' $f; true`
   exit: 0
   stdout: `1` then `1` then `1` then `0`
4. run: `bash docs/plans/crsi-memory/criteria/il-advpass-pins.sh`
   exit: 0
   stdout: empty
5. run: `node bin/cli.js --update >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
7. run: `git diff --quiet ef61cdfd HEAD -- bin agents tests CHANGELOG.md .claude/agents .claude/bin .claude/persona-config.json`
   exit: 0
   stdout: empty
   mutation: change one byte in `bin/improvement-ledger.js` and commit it, then exit is 1.
8. run: `git rev-list --count 9fe3e74a..HEAD -- bin agents tests CHANGELOG.md .claude/agents .claude/bin .claude/persona-config.json`
   exit: 0
   stdout: `4`
   [the four replay commits; docs-only commits do not count]
