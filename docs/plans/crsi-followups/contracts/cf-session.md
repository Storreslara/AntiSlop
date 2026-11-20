Unit: cf-session

## Objective
Unit `cf-session` (F3, Decision 5), after cf-ledger, `hooks/scripts/session-start.sh`:
- Where `2>/dev/null` follows a `<` or `>` file redirection (4 places: microworld audit read, watermark write, `.version-seen` read, write), silence it: `2>/dev/null` first or `{ ...; } 2>/dev/null`.
- Job 8: strip the version with the same `tr -d '[:space:]'` as `.version-seen`, in a new Job-8 variable for compare, message and write; `adapted_version`, other jobs unchanged.
- No `source`, no lib edit, no unit-ID character class.

Cases `(cfs-1)`-`(cfs-5)` above `failures > 0`, each capturing stderr:
- (1) ledger dir, no `.version-seen`: exit 0, `none -> 0.2.0`, stderr lacks `version-seen`
- (2) pluginVersion `1.0 beta`: run 1 prompts, run 2 has no `improvement-ledger:`
- (3) `.version-seen` a directory: exit 0, `changed none -> 0.2.0`, stderr lacks `version-seen`
- (4) ledger dir mode 555, `.version-seen` `0.1.0`: exit 0, line present, file still `0.1.0`, stderr lacks `version-seen` (non-root; restore 755)
- (5) failing line in `microworld-audit.log`, watermark a directory: exit 0, stderr lacks `results-reported`

One `[Unreleased]` bullet: `cf-session`. Mirror via `--update --force-render`: plain `--update` misses same-version edits.

## Retrieval
Plan `docs/plans/2026-11-20-crsi-followups.md`, unit `cf-session`; no tracker issue.

## Affected files
- `hooks/scripts/session-start.sh`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/hooks/scripts/session-start.sh`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/scripts/lib/`, other `hooks/`, `bin/`, `agents/`, other tests

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(cfs-[1-5]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `5`
   mutation: old order at the read → (cfs-1) FAIL; unstripped → (cfs-2); no `|| true` on the write → (cfs-3), (cfs-4); old order at watermark → (cfs-5).
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il|ilh|ilp|ila|cfl)-[0-9]+\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `47`
3. run: `f=hooks/scripts/session-start.sh; grep -cE '[<>] *"[^"]*" *2>/dev/null' $f; grep -cE '^[[:space:]]*(source|\.) ' $f; true`
   exit: 0
   stdout: `0` then `1`
   mutation: one old-order redirection left → `1` then `1`; baseline `4`.
4. run: `bash docs/plans/crsi-followups/criteria/cf-session-pins.sh`
   exit: 0
   stdout: empty
5. run: `bash docs/plans/crsi-followups/criteria/cf-session-parity.sh b5a28b50`
   exit: 0
   stdout: `parity: ok`
   mutation: change another context part → `differs:` lines.
6. run: `cmp -s hooks/scripts/session-start.sh .claude/hooks/scripts/session-start.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
7. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
