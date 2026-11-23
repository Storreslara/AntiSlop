Unit: cg-doc-status

## Objective
Plan `2026-11-23-context-guard` D9 (owner 2026-11-23: "say conflicting when unsure"). Satisfy spec-master's `kit/doc-status.accept.test.ts` (real markers 128, 244, abt-u07, abt-u10 in `kit/markers-status.fixture.ts`) and the amended kit tests. In `doc.ts`:
- Verdict with a valid `.pass` and a valid `.fail`: PASS if the pass is newer than the newest FAIL header; else PASS if the `.pass` text names that FAIL's timestamp (`if (pass.includes(f)) return [id, 'PASS', p.commit]`, as 244 does); else `return [id, CONFLICT(id), '']` with `export const CONFLICT = (id: string): string => \`conflicting (PASS and FAIL markers disagree; see .claude/reviewed/${id}.*)\``. Only one marker: PASS or FAIL as now.
- `const realTs = (t: string): boolean => …`: a header whose timestamp is not a real instant (NaN, or `toISOString()` differs in the first 19 chars, e.g. `2026-13-45T99:99:99Z`, `2026-02-30T…`) is not a header.
- `export const commitOf = (first: string): string => …` reads the commit only as the field right after the timestamp (`^PASS <id> <TS> commit: <hex>`); `commit: none` or a later ` commit: ` gives `''`.
- `export const countKey = (s: string): string => …` maps `conflicting (…)` and `unknown (…)` to `conflicting`/`unknown`; counts carry them when non-zero and the md header lists them (`, 2 conflicting`).
Update `context-guard/tests/doc.test.ts` where it asserted pass-then-fail = FAIL. One `context-guard/CHANGELOG.md` bullet. Commit before criterion 5.

## Depends on
- cg-handoff-doc

## Affected files
- `context-guard/hooks/doc.ts`
- `context-guard/hooks/handoff.ts`
- `context-guard/tests/doc.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/register.tsx`, `context-guard/hooks/consume-handoff.sh`

## Acceptance criteria
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-doc-status`
   exit: 0
   stdout: `42` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-doc-status; bash docs/plans/context-guard/kit/mutate.sh cg-handoff-doc-fix2`
   exit: 0
   stdout: empty
   mutation: citation ignored, conflict reported as FAIL, `realTs` always true, commit read anywhere, `countKey` identity; plus fix2's six.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -qF "return [id, CONFLICT(id), '']" context-guard/hooks/doc.ts && echo yes`
   exit: 0
   stdout: `rc=0` then `yes`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?; [ "$(bash docs/plans/context-guard/kit/framing.sh)" -le 9100 ] && echo ok`
   exit: 0
   stdout: `rc=0` then `ok`
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
