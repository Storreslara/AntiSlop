Unit: cg-writer

## Objective
fix-of: 2026-11-23T16:50:40Z
diagnosis: none

Fix the two defects in `.claude/reviewed/cg-writer.fail`; change nothing else.
1. Serialization lives in the callers only, as the user's step 5 writes it (`await serial(() => writeHandoff($, 'button'))`). `writeHandoff` is `return write($, source).catch(...)` with no `serial`, and `disarm` takes none; no `serial(() =>` call remains in `handoff.ts`. `register.tsx` calls `await serial(() => writeHandoff($, 'command'))` and `serial(() => disarm($))`. A nested `serial` still never settles (FIFO by design), so nothing inside the queue may call `serial`; the kit's `/handoff` tests deadlock if `writeHandoff` serializes itself again.
2. `paths()` uses `session.start`'s `e.cwd`, else `$.session.cwd()`, and `if (!cwd) throw new Error('no project directory')` before any write, so `''` or `undefined` gives `Handoff not written: no project directory` and the store root is never used.
Add cases to `context-guard/tests/writer.test.ts`. Extend the existing `cg-writer` CHANGELOG bullet. Commit before criterion 5.

## Retrieval
Plan `docs/plans/2026-11-23-context-guard.md` D6; original `docs/plans/context-guard/contracts/cg-writer.md`; new kit `kit/writer-fix1.accept.test.ts`.

## Affected files
- `context-guard/hooks/handoff.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/writer.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/consume-handoff.sh`

## Acceptance criteria
Original criteria 1-2 are run through spec-master's runners, which add `writer-fix1.accept.test.ts` (4 tests); 3-5 are the original's.
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-writer`
   exit: 0
   stdout: `12` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-writer`
   exit: 0
   stdout: empty
   mutation: `writeHandoff` serializing itself again (deadlocks `/handoff`), the `no project directory` guard removed, `/handoff` calling `writeHandoff` without `serial`; a test that survives prints its name.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('writer'" context-guard/tests/writer.test.ts; grep -c 'serial(() =>' context-guard/hooks/handoff.ts || true`
   exit: 0
   stdout: `rc=0` then `1` then `0`
   mutation: `serial(() => write(...))` back inside `writeHandoff` → last line `1`.
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0`
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
