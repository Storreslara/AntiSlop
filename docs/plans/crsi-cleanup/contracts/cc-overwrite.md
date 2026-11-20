Unit: cc-overwrite

## Objective
Plan unit `cc-overwrite` (cleanup item c), `bin/cli.js` scaffold path. The cf-overwrite note loop reads the prior `personaSelection` raw, so a prior selection holding legacy tokens (`planner`, `hivemind`, `task-master`, `repo-historian`) never matches `spec-master` or `scribe`: `--overwrite --personas=reviewer` over it drops them with no note (probed 2026-11-20).
- In that loop, compare against `migrateLegacyPersonaTokens(<prior selection>)` (no `logNote`), which resolves through the existing `LEGACY_PERSONA_MAP`; add no second table. The note text is unchanged.
- The note is the only behaviour change: no file write, deletion, exit code or selection rule changes.
- Move the "preserve every judgment-driven field ..." comment back directly above `existingPersonaConfig.personaSelection = personaSelection;` (it now sits above the loop).
- Cases in `tests/cli-backfill.test.js`, reusing `cfoFixture`/`cfoRun`:
  - `(cfo-3)` install `--personas=spec-master,scribe,reviewer`, set `personaSelection` to `["planner","repo-historian","reviewer"]`, run `--overwrite --personas=reviewer`: notes for `spec-master` and `scribe`, both files kept
  - `(cfo-4)` install `--personas=reviewer,researcher`, run `--overwrite --personas=reviewer`: the `researcher` note, file kept
- One `[Unreleased]` bullet in `CHANGELOG.md`: `cc-overwrite`.

`crsi-followups/criteria/cf-cli-pins.sh` runs the 23 suites that name `cli.js` (escalation-retired in all three modes).

## Retrieval
Plan `docs/plans/2026-11-20-crsi-cleanup.md`, unit `cc-overwrite`; no tracker issue.

## Affected files
- `bin/cli.js`
- `tests/cli-backfill.test.js`
- `CHANGELOG.md`

## Do NOT touch
- `agents/`, `hooks/`, `templates/`, `README.md`, other tests
- `LEGACY_PERSONA_MAP`, `migrateLegacyPersonaTokens`, `OPT_IN_PERSONAS`, the selection branches

## Acceptance criteria
1. run: `o=$(node tests/cli-backfill.test.js 2>&1); r=$?; grep -oE '^OK +\(cfo-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
   (baseline: `2`)
   mutation: compare the raw selection → (cfo-3) FAIL.
2. run: `bash docs/plans/crsi-cleanup/criteria/cc-cli-diff.sh 527e8ae6`
   exit: 0
   stdout: `diff: ok`
   (9 scenarios; exit codes, installed-tree md5s and non-`Note:` stdout identical)
   mutation: delete the file after the note → `differs:` for scenarios 3, 5, 7 (against 527e8ae6, the unit's parent).
3. run: `grep -n -A6 'preserve every judgment-driven' bin/cli.js | grep -c 'existingPersonaConfig.personaSelection = personaSelection'; grep -c 'LEGACY_PERSONA_MAP = {' bin/cli.js; true`
   exit: 0
   stdout: `1` then `1`
   (baseline: `0` then `1`)
   mutation: leave the comment above the loop → `0` then `1`.
4. run: `bash docs/plans/crsi-followups/criteria/cf-cli-pins.sh`
   exit: 0
   stdout: empty
   (about 95 s)
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
