Unit: cg-button

## Objective
Plan `2026-11-23-context-guard` G1, G2, D6. Satisfy spec-master's `docs/plans/context-guard/kit/button.accept.test.tsx` (the interface; writer.accept keeps passing).
- New `context-guard/hooks/press.ts`: `pressHandoff(d)`, `pressFresh(d)`, over `d = { isWorking, toast, write, disarm, run, fill }`. `let busy = false` at module level; `if (d.isWorking())` toast `Wait for the turn to finish`; `if (busy)` toast `Session handoff in progress`; `busy = true`; press 1 toasts `Writing session handoff (up to 90 s)...`, `const r = await d.write()`; `if (!r.ok)` toast `Handoff not written: <reason>` and stop; press 2 `await d.disarm()`. Then `d.run('clear')`; on a throw `d.fill('/clear')` and toast `Press Enter to start the new session`. `busy = false` in `finally`.
- `register.tsx`: the `AbovePrompt` handler sets a module-level `isWorking = !!e.props.isWorking` and draws Buttons `key` `handoff`/`fresh`, `hotkey` `1`/`2`, `label` `New session with handoff`/`Fresh session`, `dimColor={isWorking}`. A top-level function builds `d` from `$`: `$.ui.toast(t)`, `write`/`disarm` via `serial`, `$.command.run({ command: c })`, `$.prompt.fill({ text: t })`.
- `tests/band.test.tsx` (`describe('band'`); delete the stale `scaffold.test.ts`. One CHANGELOG bullet. Commit before criterion 5.

## Depends on
- cg-writer

## Affected files
- `context-guard/hooks/press.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/band.test.tsx`
- `context-guard/tests/scaffold.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/handoff.ts`

## Acceptance criteria
1. run: `T=$(mktemp -d); cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/*.accept.test.ts* $T/cg/tests/; rm -f $T/cg/tests/threshold.accept.test.ts; o=$(claude plugin test $T/cg 2>&1); printf '%s\n' "$o" | grep -c '^(pass) accept > '; printf '%s\n' "$o" | grep -c '^(fail)' || true`
   exit: 0
   stdout: `15` then `0`
2. run: `T=$(mktemp -d); m(){ rm -rf $T/cg; cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/button.accept.test.tsx $T/cg/tests/; sed -i "$1" $T/cg/hooks/press.ts; claude plugin test $T/cg 2>&1 | grep -qF "(pass) accept > $2" && echo "$2"; }; m 's/busy = true/busy = false/' 'a second press while busy toasts and does not write twice'; m "s#'/clear'#'/nope'#" 'a clear that throws falls back to filling /clear'; m 's/if (d.isWorking())/if (false)/' 'press 1 during a turn only toasts'; m 's/if (!r.ok)/if (false)/' 'a failed write toasts the reason and does not clear'`
   exit: 0
   stdout: empty
   mutation: each `m` line.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('band'" context-guard/tests/band.test.tsx; ls context-guard/tests/scaffold.test.ts 2>/dev/null | wc -l`
   exit: 0
   stdout: `rc=0` then `1` then `0`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0`
5. run: `bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
