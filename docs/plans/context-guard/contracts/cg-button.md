Unit: cg-button

## Objective
Plan `2026-11-23-context-guard` G1, D6 (owner 2026-11-23: one button only). Satisfy spec-master's `kit/button.accept.test.tsx` (the interface); the doc and writer acceptance tests keep passing.
- New `context-guard/hooks/press.ts`: `pressHandoff(d)` over `d = { isWorking, toast, write, run, fill }`, the user's step 5 in this order: `if (d.isWorking())` toast `Wait for the turn to finish`; `if (busy)` toast `Session handoff in progress` (module-level `let busy = false`); `busy = true`; toast `Writing session handoff (up to 90 s)...`; `const r = await d.write()`; `if (!r.ok)` toast `Handoff not written: <reason>` and stop without clearing; else `await d.run('clear')`, and on a throw `d.fill('/clear')` plus toast `Press Enter to start the new session`; `busy = false` in `finally`.
- `register.tsx`: the `AbovePrompt` handler sets a module-level `isWorking = !!e.props.isWorking` and draws one Button: `key="handoff"`, `hotkey="1"`, `label="New session with handoff"`, `dimColor={isWorking}`. A top-level function builds `d` from `$`: `$.ui.toast(t)`, `write: () => serial(() => writeHandoff($, 'button'))` (callers serialize; `writeHandoff` never does), `$.command.run({ command: c })`, `$.prompt.fill({ text: t })`. No Fresh session button, no `pressFresh`; `/handoff disarm` stays.
- `tests/band.test.tsx` (`describe('band'`); delete the stale `scaffold.test.ts`. `context-guard/MANUAL-ACCEPTANCE.md` passing `kit/manual-check.sh`, each section with steps and a `Result:` line. One CHANGELOG bullet. Commit before criterion 5.

## Depends on
- cg-handoff-doc

## Affected files
- `context-guard/hooks/press.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/band.test.tsx`
- `context-guard/tests/scaffold.test.ts`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/handoff.ts`, `context-guard/hooks/doc.ts`

## Acceptance criteria
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-button`
   exit: 0
   stdout: `44` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-button`
   exit: 0
   stdout: empty
   mutation: the four in `mutate.sh` (busy, `/clear` fallback, isWorking guard, failed write).
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('band'" context-guard/tests/band.test.tsx; ls context-guard/tests/scaffold.test.ts 2>/dev/null | wc -l`
   exit: 0
   stdout: `rc=0` then `1` then `0`
4. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md; claude plugin validate context-guard >/dev/null 2>&1 || echo validate-plugin`
   exit: 0
   stdout: empty
   mutation: no fullscreen section → prints `Click (fullscreen renderer)`.
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
