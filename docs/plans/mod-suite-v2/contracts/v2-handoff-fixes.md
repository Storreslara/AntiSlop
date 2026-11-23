Unit: v2-handoff-fixes

## Objective
Plan `2026-11-23-mod-suite-v2` G4, Decisions 7-9. In `hooks/scripts/session-start.sh`:
1. Job 9 archives `next.md` as `consumed/<UTC %Y%m%dT%H%M%SZ>-<6 random [A-Za-z0-9]>.md` (create it with `mktemp`, then `mv -f` onto it), so two clears in one second keep both. Loading, the once-only move and exit 0 stay as built.
2. Replace header line 2 (`# SessionStart. Four jobs, all no-ops if this project never ran`) with exactly `# SessionStart. Its jobs (each marked "# Job N:" below) are all no-ops if this project never ran`.
Copy to `.claude/hooks/scripts/session-start.sh` and update its `fileHashes` value in `.claude/persona-config.json`. `session-start.sh` already has its trust-model row and ledger `GATES` entry; add none. Add a same-second case to `tests/session-start-handoff.test.sh`. One `[Unreleased]` bullet naming `v2-handoff-fixes`. Commit before criterion 5.

## Affected files
- `hooks/scripts/session-start.sh`
- `.claude/hooks/scripts/session-start.sh`
- `.claude/persona-config.json`
- `tests/session-start-handoff.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/hooks.json`, `bin/`, `commands/`, `docs/`, `templates/`, `adapters/`, `.claude-plugin/`

## Acceptance criteria
1. run: `. docs/plans/mod-suite/handoff-fixture.sh; r clear >/dev/null; printf 'HX-8\n' > $d/.claude/handoff/next.md; r clear >/dev/null; ls $d/.claude/handoff/consumed | grep -cE '^[0-9]{8}T[0-9]{6}Z-[A-Za-z0-9]{6}\.md$'; cat $d/.claude/handoff/consumed/*.md | grep -cE 'HX-[78]'`
   exit: 0
   stdout: `2` then `2`
   mutation: timestamp-only name → the second move overwrites the first within one second → `1` then `1` (or `0` on the pattern).
2. run: `. docs/plans/mod-suite/handoff-fixture.sh; r clear; jq -r .hookSpecificOutput.additionalContext $d/o | grep -c HX-7; ls $d/.claude/handoff/next.md 2>/dev/null | wc -l`
   exit: 0
   stdout: `rc=0` then `1` then `0`
3. run: `sed -n 2p hooks/scripts/session-start.sh; grep -c 'Four jobs' hooks/scripts/session-start.sh || true`
   exit: 0
   stdout: `# SessionStart. Its jobs (each marked "# Job N:" below) are all no-ops if this project never ran` then `0`
4. run: `cmp hooks/scripts/session-start.sh .claude/hooks/scripts/session-start.sh && [ "$(jq -r '.fileHashes[".claude/hooks/scripts/session-start.sh"]' .claude/persona-config.json)" = "$(sha256sum .claude/hooks/scripts/session-start.sh | cut -d' ' -f1)" ] && echo ok`
   exit: 0
   stdout: `ok`
5. run: `for t in session-start-handoff session-start-version-direction session-start-microworld-status improvement-ledger abtest-arms; do bash tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; node tests/trust-model-bijection.test.js >/dev/null 2>&1 || echo tm; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
