Unit: cf-plancap

## Objective
Plan unit `cf-plancap` (F4, Decision 6). `tests/plan-size-cap.test.sh` skips every contract whose plan folder name has no date, so `docs/plans/crsi-memory/contracts/`, `docs/plans/swarm-parallel/contracts/` and `docs/plans/crsi-followups/contracts/` are never checked against the 3072-byte cap.
- Undated folder: date the contract by the commit that first added it, `git -C "$(dirname "$f")" log --diff-filter=A --format=%cs -- "$(basename "$f")"`, oldest line. Check it when that date is 2026-10-31 or later, or when there is no such commit (untracked file, or not in a git repo).
- Dated folders keep their name rule. Legacy undated folders (first added 2026-10-16 to 2026-10-20) stay exempt through the existing cutoff.
- New self-tests, same `run_case` shape, after (e): `(f)` an undated folder outside git holding a 3073-byte contract exits 1; `(g)` a temp git repo with that contract committed with committer date 2026-10-16 exits 0; `(h)` the same committed 2026-11-01 exits 1. Keep (a)-(e) unchanged.
- One `[Unreleased]` bullet in `CHANGELOG.md`: `cf-plancap`.

Readers: only `tests/validate.sh` runs this test; `agents/spec-master.md` names it in prose (no change needed). At 2026-11-20 the 25 contracts this newly checks are all at most 3070 bytes (measured with a prototype loop, 7 s).

## Retrieval
No tracker issue. Plan unit `cf-plancap` in `docs/plans/2026-11-20-crsi-followups.md`.

## Affected files
- `tests/plan-size-cap.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `docs/plans/` (no contract is trimmed or moved), `agents/`, `tests/validate.sh`, other tests

## Acceptance criteria
1. run: `o=$(bash tests/plan-size-cap.test.sh 2>&1); r=$?; grep -oE '^OK +self-test \([fgh]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `3`
   (baseline: `0`)
   mutation: drop the undated branch → (f), (h) FAIL; ignore the commit date → (g) FAIL.
2. run: `o=$(bash tests/plan-size-cap.test.sh 2>&1); r=$?; grep -oE '^OK +self-test \([a-e]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
3. run: `PLAN_CAP_SELFTEST=0 bash tests/plan-size-cap.test.sh; echo "rc=$?"`
   exit: 0
   stdout: `rc=0`
   (the repo run: no plan or contract over its cap)
4. run: `grep -c 'diff-filter=A' tests/plan-size-cap.test.sh`
   exit: 0
   stdout: `1`
   (baseline: `0`, exit 1)
   mutation: date by the last commit instead → `0`.
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
