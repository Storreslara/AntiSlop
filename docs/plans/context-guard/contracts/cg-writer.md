Unit: cg-writer

## Objective
Plan `2026-11-23-context-guard` G2, G5, Decisions 2, 3, 5; S2 gates proceed. New `context-guard/hooks/handoff.ts` and the `/handoff` command, to satisfy spec-master's acceptance test `docs/plans/context-guard/kit/writer.accept.test.ts` (the interface). Musts:
- Exports `keyOf(dir)`, `serial(fn)` (FIFO; a rejection does not block the next), `writeHandoff($, source)` returning `{ ok, reason, degraded, path }`, `disarm($)`. Top-level `const TIMEOUT_MS = 90000`, `const ARMED = 'armed'`, `const SUPERSEDED = 'superseded'`, used for the fork race, the `armed` path and the set-aside dir.
- `$.model.fork({ prompt })` raced against `$.clock.after(TIMEOUT_MS, ...)`; not answered (`nothing-to-fork`, `timeout`, a throw) = degraded, git facts only. Git via `$.process.run(argv, { cwd, timeoutMs })` (positional; answers `{ exitCode, stdout, stderr }`), as are `mkdir -p` and `mv -f`. Home from `$.env.get('HOME')`; cwd from `session.start`'s `e.cwd`, else `$.session.cwd()`. `$` is passed only to top-level functions.
- `register.tsx`: register `handoff` (`argumentHint` `[disarm]`) in `session.start`; `on('command.run', { command: 'handoff' })` answers the texts the test expects. Band stays a pass-through.
- Own tests `context-guard/tests/writer.test.ts` (`describe('writer'`). One `context-guard/CHANGELOG.md` bullet. Commit before criterion 5.

## Depends on
- cg-consume-harden

## Affected files
- `context-guard/hooks/handoff.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/writer.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `context-guard/hooks/consume-handoff.sh`, `hooks/`

## Acceptance criteria
1. run: `T=$(mktemp -d); cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/writer.accept.test.ts $T/cg/tests/; o=$(claude plugin test $T/cg 2>&1); printf '%s\n' "$o" | grep -c '^(pass) accept > '; printf '%s\n' "$o" | grep -c '^(fail)' || true`
   exit: 0
   stdout: `8` then `0`
2. run: `T=$(mktemp -d); m(){ rm -rf $T/cg; cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/writer.accept.test.ts $T/cg/tests/; sed -i "$1" $T/cg/hooks/handoff.ts; claude plugin test $T/cg 2>&1 | grep -qF "(pass) accept > $2" && echo "$2"; }; m 's/90000/180000/' 'a fork still running at 90 s gives a degraded handoff'; m "s/const ARMED = 'armed'/const ARMED = 'armd'/" 'answered fork writes md and json, then arms last'; m "s/const SUPERSEDED = 'superseded'/const SUPERSEDED = 'kept'/" 'a pending typed next.md is set aside before arming'; git diff --quiet -- context-guard || echo dirty`
   exit: 0
   stdout: empty
   mutation: each `m` line; a test still passing prints its name.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('writer'" context-guard/tests/writer.test.ts`
   exit: 0
   stdout: `rc=0` then `1`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0`
5. run: `bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
