Unit: cg-command-name

## Objective
Plan `2026-11-23-context-guard` D6 (2026-11-23 rev). Claude Code 2.1.331 refuses `$.command.register` for a name an existing command or skill holds (`refused: it is the <kind> /<name>`); `/handoff` is the `handoff` skill's, and the plugin's `command.run` hook then answered the skill's `/handoff` itself. Satisfy spec-master's `kit/register.accept.test.tsx` and the renamed kit tests. In `register.tsx`:
- `export const COMMAND = 'cg-handoff'`; register it in a top-level `registerCommand($)` with its own try/catch, called before `noteStart($)`; on a refusal set `registered = false` and toast one line `context-guard: /cg-handoff is not available: <first line of the error>`. Nothing else in `session.start` depends on it.
- `on('command.run', { command: COMMAND }, …)` starts with `if (!registered) return next(e)`; `/cg-handoff disarm` keeps its meaning; the reply texts are unchanged.
- `context-guard/tests/writer.test.ts` runs `cg-handoff`. `context-guard/README.md`: name `/cg-handoff [disarm]` and the button, and drop the stale "Warns when the context window fills up" (cg-threshold was dropped). `MANUAL-ACCEPTANCE.md` gains `## Command name` (steps: `/cg-handoff` lists and runs; `/handoff` still runs the skill) with a `Result:` line. One `context-guard/CHANGELOG.md` bullet. The `handoff` skill and `/antislop:handoff-clear` are untouched. Commit before criterion 5.

## Depends on
- cg-button

## Affected files
- `context-guard/hooks/register.tsx`
- `context-guard/tests/writer.test.ts`
- `context-guard/README.md`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `skills/`, `commands/`, `context-guard/hooks/handoff.ts`, `context-guard/hooks/doc.ts`

## Acceptance criteria
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-command-name`
   exit: 0
   stdout: `53` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-command-name`
   exit: 0
   stdout: empty
   mutation: the `registered` guard dropped, the name back to `handoff`, registration outside its try/catch; a test that survives prints its name.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -q '/cg-handoff' context-guard/README.md && echo named; grep -cx '## Command name' context-guard/MANUAL-ACCEPTANCE.md; grep -c 'Warns when the context window' context-guard/README.md || true`
   exit: 0
   stdout: `rc=0` then `named` then `1` then `0`
4. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md; claude plugin validate context-guard >/dev/null 2>&1 || echo validate-plugin; git diff --quiet HEAD -- skills commands || echo touched`
   exit: 0
   stdout: empty
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
