Unit: cg-handoff-doc

## Objective
Plan `2026-11-23-context-guard` D9. Make the handoff the document in `docs/plans/context-guard/handoff-example.md` (the target), to satisfy spec-master's `kit/doc.accept.test.ts` (the interface, git argv included). Musts:
- New `context-guard/hooks/doc.ts` exporting `BUDGET` (`export const BUDGET = 9000`), `SUMMARY_CAP` (`= 6000`), `HEADINGS` (the nine), `PROMPT` (the example's § Fork prompt, verbatim), `parseSummary`, `scrub`, `fitBudget`, `renderMd`. `scrub` uses a `[kind, RegExp]` table holding `['aws-key', /AKIA[0-9A-Z]{16}/g]` and writes `[redacted:<kind>]`.
- `handoff.ts`: facts by code (`$.process.run`, `$.fs.read`/`fs.list`), the session-start HEAD noted from `session.start`; the summary is `parseSummary(scrub(text))`; over `SUMMARY_CAP` or a missing heading degrades with the reason; every cited sha is checked with `git cat-file -e <sha>^{commit}`, and an unknown one gets ` [not found in git]` plus a warning; the JSON is written as `JSON.stringify(doc)` after `fitBudget`, the md as `renderMd(doc)`. Exports, caller-side `serial`, the `no project directory` guard, arming last, set-aside and `disarm` stay as cg-writer-fix1 left them.
- `context-guard/tests/doc.test.ts` (`describe('doc'`). One `context-guard/CHANGELOG.md` bullet. Commit before criterion 5.

## Depends on
- cg-writer (PASS of cg-writer-fix1; dispatch on its final commit)

## Affected files
- `context-guard/hooks/doc.ts`
- `context-guard/hooks/handoff.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/doc.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/consume-handoff.sh`

## Acceptance criteria
Runners are spec-master's `docs/plans/context-guard/kit/accept.sh` and `kit/mutate.sh` (temp copies only). cg-writer's tests `answered fork…` and `nothing-to-fork…` are retired by this unit (free-form summary, `git` field); `accept.sh` drops them.
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-handoff-doc`
   exit: 0
   stdout: `23` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-handoff-doc`
   exit: 0
   stdout: empty
   mutation: the six in `mutate.sh` (budget, summary cap, AWS pattern, sha marker, scrub before parse, minified JSON); a test that survives one prints its name.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('doc'" context-guard/tests/doc.test.ts`
   exit: 0
   stdout: `rc=0` then `1`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?; bash context-guard/tests/consume-handoff.test.sh >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0` then `rc=0`
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
