Unit: cg-handoff-doc

## Objective
fix-of: 2026-11-23T18:09:58Z
diagnosis: none

Fix the `.fail` defects; satisfy `kit/doc-fix1.accept.test.ts` and the amended plan test in `kit/doc.accept.test.ts`. Plan D9.
1. A fact that cannot be read (branch, head, sessionStart, commitsThisSession, dirty, diffStat, recentCommits, plan units, pendingReview, wip) is doc.ts `export const unknown = (reason: string): string => \`unknown (${reason})\``, never `''`, `0` or `[]`; `facts.unreadable` names them.
2. Scrub (doc.ts, one `SECRETS` row per line): `sk-` with `-`/`_`, `Bearer` tokens, a `url-credentials` row (`scheme://user:pass@`), and names containing password/passwd/secret/token/api_key/apikey with `=` or `:`, quoted or not, JSON keys included. Facts pass through `scrubDeep`, whose string branch is `if (typeof v === 'string') return scrub(v)`.
3. Budget (owner): doc.ts `GOAL_CAP = 600`, `NEXT_CAP = 1500`; over a cap, truncate with ` [truncated]` and a warning (no degrade). Facts bounded by `ITEM_CAP = 80` per string, commits this session 8, dirty 10, recent 5, units listed in full up to `UNITS_LIST_ALL = 12`, else counts plus `UNITS_SHOWN = 10` not-passed and `hidden`. Sha warnings collapse to one line.
4. Unit status: newer marker header wins, via doc.ts `passWins(p, f)` = `p !== '' && (f === '' || p > f)`. The `NOT_FOUND` sha mark is a doc.ts constant.
Extend the `cg-handoff-doc` CHANGELOG bullet. Commit before criterion 5.

## Affected files
- `context-guard/hooks/doc.ts`
- `context-guard/hooks/handoff.ts`
- `context-guard/hooks/register.tsx`
- `context-guard/tests/doc.test.ts`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `docs/plans/`, `hooks/`, `context-guard/hooks/consume-handoff.sh`

## Acceptance criteria
Runners: `docs/plans/context-guard/kit/accept.sh` and `kit/mutate.sh`. Criteria 3-5 are the original's.
1. run: `bash docs/plans/context-guard/kit/accept.sh cg-handoff-doc`
   exit: 0
   stdout: `31` then `0`
2. run: `bash docs/plans/context-guard/kit/mutate.sh cg-handoff-doc`
   exit: 0
   stdout: empty
   mutation: the 12 in `mutate.sh`.
3. run: `claude plugin test context-guard >/dev/null 2>&1; echo rc=$?; grep -c "describe('doc'" context-guard/tests/doc.test.ts`
   exit: 0
   stdout: `rc=0` then `1`
4. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?; bash context-guard/tests/consume-handoff.test.sh >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0` then `rc=0`
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `[ "$(bash docs/plans/context-guard/kit/framing.sh)" -le 9100 ] && echo ok`
   exit: 0
   stdout: `ok`
   mutation: none; it pins the PASSed consumer's framing (a 9,000-char JSON injects 9,059 chars).
