Unit: v2-keybind-doc

## Objective
Plan `2026-11-23-mod-suite-v2` G3, Decisions 3-5. Dispatch only after S1 records `verdict: proceed` in `docs/plans/mod-suite-v2/spike-result.md` (criterion 1); on `revise`, spec-master re-specs this unit (Decision 5 fallback).
Add one `## Handoff key` section to `README.md` that: says to run the checkout with `claude --plugin-dir <path-to-antislop>`; gives the exact snippet below in a ```json fence; says to open the file with `/keybindings` and merge into an existing `bindings` array, and that it reloads without restart; says the key runs `/antislop:handoff-clear` and the user then types `/clear`; says the hint shows while the context bar is yellow or red and is set or turned off with `.statusline.handoffKey` in `.claude/persona-config.json` (empty string = no hint); contains the sentence `antislop never edits ~/.claude/keybindings.json.` One `[Unreleased]` bullet naming `v2-keybind-doc`. Commit before criterion 5.
Snippet: `{"$schema": "https://www.schemastore.org/claude-code-keybindings.json", "bindings": [{"context": "Chat", "bindings": {"ctrl+x h": "command:antislop:handoff-clear"}}]}` (pretty-printed).

## Depends on
- S1 (`docs/plans/mod-suite-v2/spike-result.md`, `verdict: proceed`)

## Affected files
- `README.md`
- `CHANGELOG.md`

## Do NOT touch
- `bin/`, `hooks/`, `commands/`, `docs/`, `templates/`, `.claude/`, `.claude-plugin/`

## Acceptance criteria
1. run: `grep -cx 'verdict: proceed' docs/plans/mod-suite-v2/spike-result.md`
   exit: 0
   stdout: `1`
2. run: `grep -cx '## Handoff key' README.md`
   exit: 0
   stdout: `1`
3. run: `s=$(awk '$0=="## Handoff key"{f=1;next} /^## /{f=0} f' README.md); for p in 'claude --plugin-dir' '/keybindings' '/antislop:handoff-clear' '/clear' 'yellow or red' '.statusline.handoffKey' 'antislop never edits ~/.claude/keybindings.json.'; do printf '%s\n' "$s" | grep -qF -- "$p" || echo "$p"; done`
   exit: 0
   stdout: empty
   mutation: drop the never-edits sentence → prints it.
4. run: `awk '$0=="## Handoff key"{f=1;next} /^## /{f=0} f' README.md | awk '$0=="```json"{f=1;next} $0=="```"{f=0} f' | jq -r '.bindings[]|select(.context=="Chat")|.bindings["ctrl+x h"]'`
   exit: 0
   stdout: `command:antislop:handoff-clear`
   mutation: invalid JSON in the fence → jq exits non-zero.
5. run: `node tests/doc-relative-links.test.js >/dev/null 2>&1 || echo links; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
