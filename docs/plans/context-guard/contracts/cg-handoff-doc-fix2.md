Unit: cg-handoff-doc

## Objective
fix-of: 2026-11-23T18:44:50Z
diagnosis: none

Writer tier: opus (second sonnet FAIL). Satisfy spec-master's `kit/doc-fix2.accept.test.ts` (with `kit/markers.fixture.ts`, real marker excerpts); keep fix1 behaviour. In `doc.ts` (`TS` = `\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z`, `esc` escapes regex metacharacters of the unit's own id):
- `.pass` header is line 1 only: `const first = text.split('\n')[0] ?? ''` must match `passRe(id)` = `^PASS <esc(id)> <TS>( .*)?$`; the commit is ` commit: <hex>` inside that line only.
- `.fail` headers: every line matching `failRe(id)` = `^FAIL <esc(id)> <TS>$` (flag `gm`); the newest is the greatest timestamp, `latest(xs)` sorting by `Date.parse` (not the last line: append order is not a guarantee, and a timestamp is). `passWins` compares by `Date.parse`.
- A non-empty marker with no valid header gives status `unknown (unparseable marker)`, never `open` (unreadable is not absent).
- `active-spec` must be one line matching `const POINTER = /^session=(\S+) plan=(docs\/plans\/(?!\.)[A-Za-z0-9_-][A-Za-z0-9._-]*) unit=(\S+)$/`, else `plan` is `unknown (unparseable active-spec)` and listed in `facts.unreadable`; a valid one keeps `plan.session`.
Remove `lastStamp`. Extend the `cg-handoff-doc` CHANGELOG bullet. Commit before criterion 5.

## Affected files
- `context-guard/hooks/doc.ts`
- `context-guard/hooks/handoff.ts`
- `context-guard/tests/doc.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/consume-handoff.sh`, `context-guard/hooks/register.tsx`

## Acceptance criteria
Criteria 3-6 are fix1's; 1-2 now include the fix2 tests.
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-handoff-doc`
   exit: 0
   stdout: `38` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-handoff-doc; bash docs/plans/context-guard/kit/mutate.sh cg-handoff-doc-fix2`
   exit: 0
   stdout: empty
   mutation: fix2's six: a loose `failRe`, last line instead of greatest, id not anchored (twice), header searched past line 1, a loose `POINTER`.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('doc'" context-guard/tests/doc.test.ts; grep -c lastStamp context-guard/hooks/doc.ts || true`
   exit: 0
   stdout: `rc=0` then `1` then `0`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?; bash context-guard/tests/consume-handoff.test.sh >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0` then `rc=0`
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `[ "$(bash docs/plans/context-guard/kit/framing.sh)" -le 9100 ] && echo ok`
   exit: 0
   stdout: `ok`
