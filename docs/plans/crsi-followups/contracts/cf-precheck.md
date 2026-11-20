Unit: cf-precheck

## Objective
Plan unit `cf-precheck` (F5, Decision 7). In `bin/review-precheck.sh`, `crit_items` joins its five fields (n, cmd, exit, stdout-spec, long) with tabs, and both readers (`IFS=$'\t' read -r n cmd want spec lg`, in the `--criterion` branch and the main loop) merge empty fields, because a tab is IFS whitespace. So a criterion with no `stdout:` line is judged, never `deferred long`; one with no `exit:` line shifts its spec into the exit field.
- Minimal fix: `crit_items` joins with ASCII unit separator `\037`; the `--criterion` branch's `awk -F` and both `read`s split on it. No other change; update the comment that says the spec is tab-separated.
- Cases in `tests/review-precheck.test.sh`, in their own temp git repo, above the final `exit "$fail"`:
  - `(cpc-1)` a contract criterion with `(Bash tool timeout`, `exit: 0` and no `stdout:` line: the precheck prints `criterion 1: deferred long` (old code: `criterion 1: judge stdout exit=0`)
  - `(cpc-2)` a criterion with no `exit:` line and `stdout: empty`, run with `--criterion 2`: prints `criterion 2: fail exit=0 want=none` (old code: `want=empty`)
- One `[Unreleased]` bullet in `CHANGELOG.md`: `cf-precheck`. Mirror via `--update --force-render`: plain `--update` misses same-version edits.

Tests naming the script: review-precheck, bin-helpers-scaffold, blast-radius, unit-size, unit-bookkeeping, refutation-replay, refutation-sample, fail-record-refutation, scope-libs, validate. Criterion 3 runs them and re-parses the swarm-parallel and crsi contracts.

## Retrieval
Plan `docs/plans/2026-11-20-crsi-followups.md`, unit `cf-precheck`; no tracker issue.

## Affected files
- `bin/review-precheck.sh`
- `tests/review-precheck.test.sh`
- `CHANGELOG.md`
- `.claude/bin/review-precheck.sh`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `templates/`, `docs/`, other tests
- `run_one`, `show_lines` and the numstat `read` (not part of the defect)

## Acceptance criteria
1. run: `o=$(bash tests/review-precheck.test.sh 2>&1); r=$?; grep -oE '^OK +\(cpc-[12]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `2`
   mutation: restore the tab join → (cpc-1) and (cpc-2) FAIL.
2. run: `grep -E 'read -r n cmd want spec lg|-v n="\$only"' bin/review-precheck.sh | grep -cF "'\t'"; true`
   exit: 0
   stdout: `0`
   (baseline: `3`: both reads and the `--criterion` awk)
   mutation: fix only the main loop → `2`.
3. run: `bash docs/plans/crsi-followups/criteria/cf-precheck-pins.sh`
   exit: 0
   stdout: `pins: ok`
   (every test naming the precheck, plus a 5-field parse of every crsi-memory, crsi-followups and swarm-parallel criterion; 12 s)
4. run: `cmp -s bin/review-precheck.sh .claude/bin/review-precheck.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
