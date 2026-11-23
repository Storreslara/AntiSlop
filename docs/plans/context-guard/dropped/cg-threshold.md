Unit: cg-threshold

## Objective
Plan `2026-11-23-context-guard` G5, D7 (OQ1 = A). Satisfy spec-master's `docs/plans/context-guard/kit/threshold.accept.test.ts` (the interface; the other accept tests keep passing).
- New `context-guard/hooks/threshold.ts`: `thresholdsOf(raw)` gives `{ warn, auto }` from `warnAtPercent`/`autoAtPercent` (number in (0, 100], else 70/80); `step(c, p, t, working)`, `c = { warned, wrote }`, has `if (p < t.warn) c.warned = false`, `if (warn) c.warned = true`, `if (write) c.wrote = true`, and `write` requires `&& !working`.
- `register.tsx`: `(on, raw)` reads `thresholdsOf(raw)`; `on('session.measure', …)` acts only on a numeric `e.context.percent`, then `return next(e)`. Warn: toast `Context at <p>%: press 1 for a new session with handoff`. Auto: `serial(() => writeHandoff($, 'auto'))`, toast `Auto handoff written at <p>%; /clear loads it` or `Auto handoff not written: <reason>`. Never runs `clear`.
- `tests/threshold.test.ts` (`describe('threshold'`); `MANUAL-ACCEPTANCE.md` passing `kit/manual-check.sh`: live checks for clicking, the `systemMessage` notice, Job 9 interop on a real `/clear`, a fork round trip, the auto handoff; each with steps and a `Result:` line. One CHANGELOG bullet. Commit before criterion 5.

## Depends on
- cg-button

## Affected files
- `context-guard/hooks/threshold.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/threshold.test.ts`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/press.ts`

## Acceptance criteria
1. run: `T=$(mktemp -d); cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/*.accept.test.ts* $T/cg/tests/; o=$(claude plugin test $T/cg 2>&1); printf '%s\n' "$o" | grep -c '^(pass) accept > '; printf '%s\n' "$o" | grep -c '^(fail)' || true`
   exit: 0
   stdout: `21` then `0`
2. run: `T=$(mktemp -d); m(){ rm -rf $T/cg; cp -r context-guard $T/cg; cp docs/plans/context-guard/kit/threshold.accept.test.ts $T/cg/tests/; sed -i "$1" $T/cg/hooks/threshold.ts; claude plugin test $T/cg 2>&1 | grep -qF "(pass) accept > $2" && echo "$2"; }; m 's/if (warn) c.warned = true//' 'the warning shows once at 70'; m 's/if (p < t.warn) c.warned = false//' 'dropping below 70 re-arms the warning'; m 's/ \&\& !working//' 'no auto-write while a turn is running'; m 's/if (write) c.wrote = true//' 'at 80 a handoff is written once and nothing clears'`
   exit: 0
   stdout: empty
   mutation: each `m` line.
3. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md`
   exit: 0
   stdout: empty
   mutation: no fullscreen section → prints `Click (fullscreen renderer)`.
4. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0` then `rc=0`
5. run: `bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
