Unit: cf-session

## Objective
Plan unit `cf-session` (F3, Decision 5), after cf-ledger (uses `ss_run`). In `hooks/scripts/session-start.sh`:
- At the four places where `2>/dev/null` follows a `<` or `>` file redirection (microworld audit read, watermark write, `.version-seen` read, write), silence the error: `2>/dev/null` first, or `{ ...; } 2>/dev/null`.
- Job 8: strip the version with the same `tr -d '[:space:]'` as `.version-seen`, in a new Job-8 variable for the comparison, the message and the write. `adapted_version` and other jobs unchanged.
- No `source`, no lib edit, no unit-ID character class.

Cases `(cfs-1)`-`(cfs-5)` above `failures > 0`, each capturing stderr:
- (1) ledger dir, no `.version-seen`: exit 0, `none -> 0.2.0`, stderr lacks `version-seen`
- (2) pluginVersion `1.0 beta`: run 1 prompts, run 2 has no `improvement-ledger:`
- (3) `.version-seen` is a directory: exit 0, `changed none -> 0.2.0`, stderr lacks `version-seen`
- (4) ledger dir mode 555, `.version-seen` = `0.1.0`: exit 0, the line present, file still `0.1.0`, stderr lacks `version-seen` (non-root; restore 755 after)
- (5) one failing line in `microworld-audit.log`, the watermark a directory: exit 0, stderr lacks `results-reported`

One `[Unreleased]` bullet: `cf-session`.

## Retrieval
No tracker issue. Plan unit `cf-session` in `docs/plans/2026-11-20-crsi-followups.md`.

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
   mutation: old order at the read → (cfs-1) FAIL; unstripped compare → (cfs-2); drop `|| true` on the write → (cfs-3), (cfs-4); old order at the watermark write → (cfs-5).
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il-([1-9]|1[0-9]|2[0-8])|ilh-[1-6]|ilp-[1-4]|ila-[1-4]|cfl-[1-5])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `47`
3. run: `f=hooks/scripts/session-start.sh; grep -cE '[<>] *"[^"]*" *2>/dev/null' $f; grep -cE '^[[:space:]]*(source|\.) ' $f; true`
   exit: 0
   stdout: `0` then `1`
   (baseline: `4` then `1`)
   mutation: keep one old-order redirection → `1` then `1`.
4. run: `bash docs/plans/crsi-followups/criteria/cf-session-pins.sh`
   exit: 0
   stdout: empty
5. run: `bash docs/plans/crsi-followups/criteria/cf-session-parity.sh b5a28b50`
   exit: 0
   stdout: `parity: ok`
   mutation: change another context part → `differs: ...`.
6. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
7. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
