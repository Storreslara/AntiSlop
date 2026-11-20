Unit: cf-session

## Objective
fix-of: 2026-11-20T13:40:27Z
diagnosis: none

Defect: in `tests/improvement-ledger.test.sh` the helper `cfs_run` ends with `return "${PIPESTATUS[2]}"`, which is jq's status, not the hook's. Cases (cfs-1), (cfs-3), (cfs-4) and (cfs-5) print "exit 0" but never check it: dropping `|| true` at `hooks/scripts/session-start.sh` line 134 makes the hook exit 1 and (cfs-5) still prints OK.
Fix: return `"${PIPESTATUS[1]}"` (the hook's status). Make no other edit: no hook change, no other case change. If an existing case fails once the status is real, stop and report it; do not weaken the case.

## Retrieval
No tracker issue. Plan unit `cf-session` in `docs/plans/2026-11-20-crsi-followups.md`; original contract `docs/plans/crsi-followups/contracts/cf-session.md`.

## Affected files
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `.claude/`, `bin/`, `agents/`, `docs/`, other tests

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(cfs-[1-5]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il|ilh|ilp|ila|cfl)-[0-9]+\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `47`
3. run: `f=tests/improvement-ledger.test.sh; grep -cF 'return "${PIPESTATUS[1]}"' $f; grep -cF 'return "${PIPESTATUS[2]}"' $f; true`
   exit: 0
   stdout: `1` then `0`
   mutation: put `[2]` back → `0` then `1`.
4. run: `d=$(mktemp -d); git archive HEAD | tar -x -C "$d"; sed -i '134s/ || true//' "$d/hooks/scripts/session-start.sh"; (cd "$d" && bash tests/improvement-ledger.test.sh 2>&1 | grep -c '^FAIL .*(cfs-5)'); true`
   exit: 0
   stdout: `1`
   [today this prints `0`: the dropped `|| true` goes unnoticed]
5. run: `bash docs/plans/crsi-followups/criteria/cf-session-pins.sh`
   exit: 0
   stdout: empty
6. run: `git diff --quiet 3beb2ecf HEAD -- hooks .claude` (after last commit)
   exit: 0
   stdout: empty
7. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
