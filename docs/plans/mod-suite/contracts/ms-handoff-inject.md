Unit: ms-handoff-inject

## Objective
Plan `2026-11-22-mod-suite` G4, Decisions 7-10. Step 0 (owner, before dispatch): run S0 and record its verdict in `docs/plans/mod-suite/spike-result.md`. Dispatch only on `verdict: proceed` (criterion 1). On `verdict: revise` (late SessionStart output after `/clear` is dropped), do not dispatch: spec-master re-specs this unit as a fallback, a `UserPromptSubmit` hook that injects a pending `.claude/handoff/next.md` with the first prompt after a clear (pending = written before a SessionEnd `reason: clear`), and moves it to `consumed/`.
On proceed: `hooks/scripts/session-start.sh` gains a job: when `.source == "clear"` and `.claude/handoff/next.md` exists, append `session handoff:` plus its content to `context_parts` and move the file to `.claude/handoff/consumed/<UTC %Y%m%dT%H%M%SZ>.md`. Other sources leave it alone. Gitignore `.claude/handoff/`. New `tests/session-start-handoff.test.sh` checks the hook's own exit status (`cf-session.fail`), wired into `tests/validate.sh`. One `[Unreleased]` bullet naming `ms-handoff-inject`.

## Depends on
- ms-handoff-cmd
- S0 (`docs/plans/mod-suite/spike-result.md`, `verdict: proceed`)

## Affected files
- `hooks/scripts/session-start.sh`
- `.claude/hooks/scripts/session-start.sh`
- `.gitignore`
- `tests/session-start-handoff.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/hooks.json`, `agents/`, `templates/`, `adapters/`, `commands/`, `.claude-plugin/`, `docs/plans/mod-suite/`

## Acceptance criteria
Prefix: `d=$(mktemp -d); mkdir -p $d/.claude/handoff; echo '{}' >$d/.claude/persona-config.json; printf '## Work completed\nHX-7\n' >$d/.claude/handoff/next.md; r(){ printf '{"session_id":"s","hook_event_name":"SessionStart","source":"%s","cwd":"%s"}' $1 $d | CLAUDE_PROJECT_DIR=$d bash hooks/scripts/session-start.sh >$d/o; echo rc=$?; }`
1. run: `grep -cx 'verdict: proceed' docs/plans/mod-suite/spike-result.md`
   exit: 0
   stdout: `1`
2. run: `r startup; grep -c HX-7 $d/o; ls $d/.claude/handoff/next.md | wc -l`
   exit: 0
   stdout: `rc=0` then `0` then `1`
3. run: `r clear; jq -r .hookSpecificOutput.additionalContext $d/o | grep -c HX-7; ls $d/.claude/handoff/next.md 2>/dev/null | wc -l; ls $d/.claude/handoff/consumed/*.md | wc -l`
   exit: 0
   stdout: `rc=0` then `1` then `0` then `1`
   mutation: file not moved → third line `1`.
4. run: `r clear; r clear; grep -c HX-7 $d/o`
   exit: 0
   stdout: `rc=0` then `rc=0` then `0`
5. run: `cmp hooks/scripts/session-start.sh .claude/hooks/scripts/session-start.sh && grep -cx '.claude/handoff/' .gitignore`
   exit: 0
   stdout: `1`
6. run: `for t in session-start-handoff session-start-version-direction session-start-microworld-status state-access-constraints; do bash tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
