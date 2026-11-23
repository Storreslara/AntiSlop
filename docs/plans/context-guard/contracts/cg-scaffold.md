Unit: cg-scaffold

## Objective
Plan `2026-11-23-context-guard` Decisions 1, 7, 8. Create the plugin skeleton in `context-guard/`:
- `.claude-plugin/plugin.json`: `name` `context-guard`, `version` `0.1.0`, a description, `author`, `userConfig` `warnAtPercent` and `autoAtPercent` (type `number`, title, description, defaults 70 and 80).
- `hooks/hooks.json`: `"modules": ["./register.tsx"]` and `hooks.SessionStart` one entry, matcher `clear`, command exactly `bash "${CLAUDE_PLUGIN_ROOT}/hooks/consume-handoff.sh"`, timeout 10.
- `hooks/register.tsx`: `export const register: Register = on => { ... }` whose `AbovePrompt` handler returns `next(e)` (stub). `hooks/consume-handoff.sh`: stub, `exit 0`, mode 100755.
- `README.md` (what it is, the launch line from the plan's Owner actions), `CHANGELOG.md` (`## [Unreleased]`, one bullet `cg-scaffold`), `tests/scaffold.test.ts` (kit `claude-code/testing`).
- `tests/validate.sh`: a block that, when `command -v claude` succeeds, prints exactly `OK   context-guard: plugin validate`, `OK   context-guard: plugin test`, `OK   context-guard: shell tests` (each `context-guard/tests/*.test.sh` with `bash`; none yet is OK) or a `FAIL` line, and otherwise one `SKIP context-guard: no claude binary` line. Root `CHANGELOG.md`: one `[Unreleased]` bullet naming `cg-scaffold`. No antislop version bump. Commit before criterion 5.

## Affected files
- `context-guard/.claude-plugin/plugin.json`
- `context-guard/hooks/hooks.json`
- `context-guard/hooks/register.tsx`
- `context-guard/hooks/consume-handoff.sh`
- `context-guard/README.md`
- `context-guard/CHANGELOG.md`
- `context-guard/tests/scaffold.test.ts`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `bin/`, `commands/`, `.claude/`, `.claude-plugin/`, `package.json`

## Acceptance criteria
1. run: `jq -r '.name, .version, .userConfig.warnAtPercent.default, .userConfig.autoAtPercent.default' context-guard/.claude-plugin/plugin.json`
   exit: 0
   stdout: `context-guard` then `0.1.0` then `70` then `80`
2. run: `jq -r '.modules[0], (.hooks.SessionStart[] | select(.matcher == "clear") | .hooks[0].command)' context-guard/hooks/hooks.json; git ls-files -s context-guard/hooks/consume-handoff.sh | cut -c1-6`
   exit: 0
   stdout: `./register.tsx` then `bash "${CLAUDE_PLUGIN_ROOT}/hooks/consume-handoff.sh"` then `100755`
3. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0`
   mutation: delete `context-guard/hooks/register.tsx` → `rc=1`.
4. run: `claude plugin test context-guard 2>&1 | grep -cxE ' 0 fail'; claude plugin test context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `1` then `rc=0`
   mutation: a syntax error in `register.tsx` → `rc=1`.
5. run: `o=$(bash tests/validate.sh 2>&1); printf '%s\n' "$o" | grep -cxE 'OK   context-guard: (plugin validate|plugin test|shell tests)'; printf '%s\n' "$o" | grep -c '^FAIL' || true` (Bash tool timeout 600000)
   exit: 0
   stdout: `3` then `0`
   mutation: the block removed → `0` then `0`.
