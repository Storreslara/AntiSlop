Unit: cc-precheck

## Objective
Plan unit `cc-precheck` (cleanup item b). No behaviour change in `bin/review-precheck.sh`.
- Comment only, in `run_one` (the block ending "keeps its old reading."): add that a tab can now reach the spec, and that the `then` regex accepts only spaces around `then`, so tab-separated parts fall back to the single-literal reading.
- New cases in `tests/review-precheck.test.sh`, in their own temp git repo (a committed contract, a later commit), above the final `exit "$fail"`, each pinning what the precheck prints today (probed 2026-11-20):
  - `(cpd-1)` criterion 1's command and `stdout:` hold a literal US byte (`\037`): the run prints `criterion 1: fail exit=0 want=b` (fails closed)
  - `(cpd-2)` criterion 2 has neither `exit:` nor `stdout:`: `criterion 2: fail exit=0 want=none`
  - `(cpd-3)` criterion 3 is `(Bash tool timeout` with neither line: `criterion 3: deferred long`
- One `[Unreleased]` bullet in `CHANGELOG.md`: `cc-precheck`. Mirror via `--update --force-render`: plain `--update` misses same-version edits.

Tests naming the script: review-precheck, bin-helpers-scaffold, blast-radius, unit-size, unit-bookkeeping, refutation-replay, refutation-sample, fail-record-refutation, scope-libs, validate; `crsi-followups/criteria/cf-precheck-pins.sh` runs them and re-parses the crsi and swarm contracts. Lane: dispatch with `--at-least full` (owner).

## Retrieval
Plan `docs/plans/2026-11-20-crsi-cleanup.md`, unit `cc-precheck`; no tracker issue.

## Affected files
- `bin/review-precheck.sh`
- `tests/review-precheck.test.sh`
- `CHANGELOG.md`
- `.claude/bin/review-precheck.sh`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `templates/`, `docs/`, other tests; any non-comment line of the precheck

## Acceptance criteria
1. run: `bash docs/plans/crsi-cleanup/criteria/cc-precheck-tab.sh`
   exit: 0
   stdout: `(cpd-1) (cpd-2) (cpd-3)`
   (baseline: empty; the script reverts a scratch copy to the old tab split)
   mutation: a case that pins nothing → its id missing.
2. run: `o=$(bash tests/review-precheck.test.sh 2>&1); r=$?; grep -oE '^OK +\(cp[cd]-[1-3]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
3. run: `git diff 878bc48b -- bin/review-precheck.sh | grep -E '^[-+][^-+]' | grep -vcE '^[-+] *#'; true`
   exit: 0
   stdout: `0`
   mutation: change a code line → `1` or more.
4. run: `grep -cE 'tab can (now )?reach' bin/review-precheck.sh`
   exit: 0
   stdout: `1`
   (baseline: `0`, exit 1)
5. run: `bash docs/plans/crsi-followups/criteria/cf-precheck-pins.sh`
   exit: 0
   stdout: `pins: ok`
6. run: `cmp -s bin/review-precheck.sh .claude/bin/review-precheck.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
7. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
