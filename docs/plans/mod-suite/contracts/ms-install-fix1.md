Unit: ms-install

## Objective
fix-of: 2026-11-23T00:07:26Z
diagnosis: none

Contract-only fix. The FAIL (`.claude/reviewed/ms-install.fail`) is a criterion-authoring defect: original criterion 2 ends in `grep -c '^FAIL'`, which exits 1 whenever it prints the wanted `0`. The code is correct. The writer's commits 99df9ce9 and the owner's 1b0ec55c (base 848f1ccf) stand; **no code change and no writer dispatch**: route straight to re-review against this contract. Criterion 2 below supersedes original criterion 2; `review-precheck.sh` still runs the original from the baseline, so its `criterion 2: fail exit=1 want=0` line is expected and is not a FAIL ground. Criteria 1, 3 and 4 are the original's, unchanged.

## Retrieval
No tracker issue. Plan `docs/plans/2026-11-22-mod-suite.md`; original `docs/plans/mod-suite/contracts/ms-install.md`.

## Affected files
- `templates/settings-fragment.json`
- `bin/cli.js`
- `tests/cli-settings-backfill.test.js`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- any file: this fix edits nothing; the list above is the original scope, kept for the precheck scope check

## Acceptance criteria
1. run: `jq -r '.statusLine.type, .statusLine.command' templates/settings-fragment.json | grep -c -e '^command$' -e '\.claude/bin/statusline\.sh'`
   exit: 0
   stdout: `2`
2. run: `o=$(node tests/cli-settings-backfill.test.js); printf '%s\n' "$o" | grep -cE '^OK   runUpdate (backfills statusLine into a settings.json that lacks it|never clobbers a project-chosen statusLine)$'; printf '%s\n' "$o" | grep -c '^FAIL' || true`
   exit: 0
   stdout: `2` then `0`
   mutation: backfill assigns instead of `deepMerge` → the clobber check prints `FAIL`, stdout `1` then `1`.
3. run: `o=$(printf 'OK   runUpdate backfills statusLine into a settings.json that lacks it\nFAIL runUpdate never clobbers a project-chosen statusLine: x\n'); printf '%s\n' "$o" | grep -cE '^OK   runUpdate (backfills statusLine into a settings.json that lacks it|never clobbers a project-chosen statusLine)$'; printf '%s\n' "$o" | grep -c '^FAIL' || true`
   exit: 0
   stdout: `1` then `1`
   mutation: criterion 2's pipeline fed a real failing run (canned here) differs from `2` then `0`, so `|| true` cannot hide a FAIL line; if this prints `2` then `0`, criterion 2 is vacuous.
4. run: `grep -c 'cli-settings-backfill.test.js' tests/validate.sh`
   exit: 0
   stdout: a number >= 1
5. run: `node tests/cli-hook-propagation.test.js >/dev/null 2>&1 || echo hp; node tests/cli-backfill.test.js >/dev/null 2>&1 || echo bf; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
