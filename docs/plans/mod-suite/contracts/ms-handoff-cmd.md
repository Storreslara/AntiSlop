Unit: ms-handoff-cmd

## Objective
Plan `2026-11-22-mod-suite` G4, Decisions 7, 10 (OQ3 = A). New `commands/handoff-clear.md` (`/antislop:handoff-clear`), frontmatter `description:` and `disable-model-invocation: true`. Body tells the main model to (1) write `.claude/handoff/next.md` (create the directory; overwrite an older file) with exactly the headings `## Work completed`, `## Open items`, `## Blockers and bugs`, `## Next step`, filled from this session (commits by sha, units and their verdicts, open questions, `.fail` records seen, bugs found), and no secrets; (2) not run `/clear` itself, because it cannot; (3) end by telling the user to type `/clear`, after which the handoff loads automatically. New `tests/handoff-clear-command.test.sh` asserts those strings, wired into `tests/validate.sh`. One `[Unreleased]` bullet naming `ms-handoff-cmd`; no version bump.

## Affected files
- `commands/handoff-clear.md`
- `tests/handoff-clear-command.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`, `skills/handoff/`, `templates/`, `adapters/`, `.claude-plugin/`, `docs/plans/mod-suite/`

## Acceptance criteria
1. run: `f=commands/handoff-clear.md; awk 'NR==1&&$0=="---"{f=1;next} f&&$0=="---"{exit} f' $f | grep -cE '^(description: .+|disable-model-invocation: true)$'`
   exit: 0
   stdout: `2`
2. run: `for h in '## Work completed' '## Open items' '## Blockers and bugs' '## Next step' '.claude/handoff/next.md' '/clear'; do grep -qF -- "$h" commands/handoff-clear.md || echo "$h"; done`
   exit: 0
   stdout: empty
   mutation: drop the blockers heading → prints `## Blockers and bugs`.
3. run: `grep -ciE 'cannot (run|invoke) .?/clear|do not run .?/clear' commands/handoff-clear.md`
   exit: 0
   stdout: a number >= 1
4. run: `bash tests/handoff-clear-command.test.sh >/dev/null 2>&1; echo rc=$?; grep -c 'handoff-clear-command.test.sh' tests/validate.sh`
   exit: 0
   stdout: `rc=0` then a number >= 1
   mutation: test wiring removed → second line `0`.
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
