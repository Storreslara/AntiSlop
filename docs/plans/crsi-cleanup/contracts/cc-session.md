Unit: cc-session

## Objective
Plan unit `cc-session` (cleanup item a). Test-only, in `tests/improvement-ledger.test.sh`; the hook is not changed.
- `(cfs-2)`: capture the hook's exit status after BOTH `cfs_run` calls and require `0` on each, as `(cfs-1)` does for its one run (today a crash on either run passes when the output still matches).
- `(cfs-4)` as root: replace the `ok "(cfs-4) skipped: ..."` call with `echo "SKIP (cfs-4) running as root, directory mode is not enforced"`, so a skip is never counted as an OK.
- Count rule: a non-root run prints five `OK (cfs-n)` lines and no `SKIP`; a root run prints four OK lines and one `SKIP (cfs-4)`. The criteria below count OK lines for a non-root run (the build user is uid 1000).
- Keep every case name, number and the other cases unchanged. One `[Unreleased]` bullet in `CHANGELOG.md`: `cc-session`.

Readers: only `tests/validate.sh` runs this suite. `criteria/cc-session-rc.sh <run1|run2>` runs the suite against a scratch hook copy that exits 3 on the prompting run (`run1`) or on the already-seen run (`run2`).

## Retrieval
Plan `docs/plans/2026-11-20-crsi-cleanup.md`, unit `cc-session`; no tracker issue.

## Affected files
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `bin/`, `agents/`, other tests; cases other than `(cfs-2)` and `(cfs-4)`

## Acceptance criteria
1. run: `bash docs/plans/crsi-cleanup/criteria/cc-session-rc.sh run2`
   exit: 0
   stdout: `(cfs-2)`
   (baseline: empty: the run-2 crash goes unnoticed)
   mutation: drop the run-2 status check → empty.
2. run: `bash docs/plans/crsi-cleanup/criteria/cc-session-rc.sh run1`
   exit: 0
   stdout: `(cfs-1) (cfs-2) (cfs-3) (cfs-4) (cfs-5)`
   (baseline: `(cfs-1) (cfs-3) (cfs-4) (cfs-5)`)
   mutation: drop the run-1 status check → no `(cfs-2)`.
3. run: `f=tests/improvement-ledger.test.sh; grep -c 'ok "(cfs-4) skipped' $f; grep -c 'echo "SKIP (cfs-4) running as root' $f; true`
   exit: 0
   stdout: `0` then `1`
   (baseline: `1` then `0`)
   mutation: keep the `ok` skip → `1` then `0`.
4. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il|ilh|ilp|ila|cfl|cfs)-[0-9]+\)' <<<"$o" | sort -u | wc -l | tr -d ' '; grep -c '^SKIP' <<<"$o"; exit $r`
   exit: 0
   stdout: `52` then `0`
   (non-root; every existing case still OK)
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
