Unit: ms-install

## Objective
Plan `2026-11-22-mod-suite` G3, Decision 6, 10. Add `statusLine` = `{"type":"command","command":<runs .claude/bin/statusline.sh from the project root>}` to `templates/settings-fragment.json`, and in `bin/cli.js` `runUpdate` backfill it with `deepMerge` beside the `bashOutputMaxChars` backfill (`bin/cli.js:1488-1507`): added only when `statusLine` is absent, an existing one never changed, one console line when added. Extend `tests/cli-settings-backfill.test.js` with two checks named exactly `runUpdate backfills statusLine into a settings.json that lacks it` and `runUpdate never clobbers a project-chosen statusLine` (fixture `{"statusLine":{"type":"command","command":"mine"}}`, asserts `command` stays `mine`), and wire that test into `tests/validate.sh` (it is not wired today). Do not hand-edit this repo's `.claude/settings.json` (constitution P2); the owner runs `node bin/cli.js --update`. One `[Unreleased]` bullet naming `ms-install`; no version bump.

## Depends on
- ms-ctxbar

## Affected files
- `templates/settings-fragment.json`
- `bin/cli.js`
- `tests/cli-settings-backfill.test.js`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `bin/statusline.sh`, `hooks/`, `agents/`, `adapters/`, `.claude/settings.json`, `.claude-plugin/`

## Acceptance criteria
1. run: `jq -r '.statusLine.type, .statusLine.command' templates/settings-fragment.json | grep -c -e '^command$' -e '\.claude/bin/statusline\.sh'`
   exit: 0
   stdout: `2`
2. run: `node tests/cli-settings-backfill.test.js | grep -cE '^OK   runUpdate (backfills statusLine into a settings.json that lacks it|never clobbers a project-chosen statusLine)$'; node tests/cli-settings-backfill.test.js | grep -c '^FAIL'`
   exit: 0
   stdout: `2` then `0`
   mutation: backfill assigns instead of `deepMerge` → the clobber check prints `FAIL`, second line `1`.
3. run: `grep -c 'cli-settings-backfill.test.js' tests/validate.sh`
   exit: 0
   stdout: a number >= 1
   mutation: wiring removed → `0`.
4. run: `node tests/cli-hook-propagation.test.js >/dev/null 2>&1 || echo hp; node tests/cli-backfill.test.js >/dev/null 2>&1 || echo bf; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
