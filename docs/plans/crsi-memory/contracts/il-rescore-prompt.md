Unit: il-rescore-prompt

## Objective
Plan U9, D10 (Trigger). In `hooks/scripts/session-start.sh`, after the existing context parts are built and before they are joined:
- Only when `$dot/improvement-ledger` is a directory and the config's `pluginVersion` (`adapted_version`) is non-empty.
- Read `$dot/improvement-ledger/.version-seen` (trimmed; absent reads as `none`). If it differs from `adapted_version`, add the context part `improvement-ledger: plugin version changed <seen> -> <version>; run /antislop:improvement-review to rescore and draft proposals`, then write `adapted_version` to `.version-seen`.
- Never create the directory. A read or write failure must not end the hook non-zero (`|| true`); the other context parts are unchanged.
- No `CLAUDE_PLUGIN_ROOT` dependency: the installed-plugin version is not used.

Cases above the `failures > 0` exit; each builds a fixture project with `.claude/persona-config.json` (`pluginVersion` `0.2.0`), pipes a `SessionStart` payload to the hook with `CLAUDE_PROJECT_DIR` set and `CLAUDE_PLUGIN_ROOT` unset, and reads `.hookSpecificOutput.additionalContext` with `jq`:
- `(il-27)` ledger dir, `.version-seen` = `0.1.0`: first run contains `improvement-ledger: plugin version changed 0.1.0 -> 0.2.0` and `.version-seen` is `0.2.0`; a second run has no `improvement-ledger:`; with `.version-seen` absent, the first run says `none -> 0.2.0`
- `(il-28)` no ledger dir: no `improvement-ledger:` substring, exit 0, and `.claude/improvement-ledger` still does not exist

One `[Unreleased]` bullet: `il-rescore-prompt`.

## Retrieval
No tracker issue. Plan U9 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `hooks/scripts/session-start.sh`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/hooks/scripts/session-start.sh`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `hooks/hooks.json`, other `hooks/scripts/` files, `hooks/scripts/lib/`, `bin/`, `agents/`, `templates/`, `adapters/`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-2[78]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `2`
   mutation: skip the `.version-seen` write → second run repeats the line, (il-27) FAIL; `mkdir -p` the ledger dir → (il-28) FAIL.
2. run: `bash tests/session-start-version-direction.test.sh >/dev/null && bash tests/session-start-microworld-status.test.sh >/dev/null`
   exit: 0
   stdout: empty
3. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-9]|2[0-6])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `24`
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
