Unit: hl-lift

## Objective
A lane lift names its reason. Depends on hl-wave-small (the wave prose below needs small units allowed in a wave). `bin/unit-size.sh`: `--at-least <medium|full>` must be followed by `--because <reason>`, one of `check-fail`, `check-escalate`, `no-check`, `pending-flag`, `join-conflict`, `owner`; a missing or other reason exits 2 and writes no `.lane`/`.scope`. A lifted line ends ` because=<reason>`; unlifted lines are unchanged.
`agents/orchestrator.md` "Lane routing": the lift command becomes `unit-size.sh <task-id> --at-least medium --because <reason> --contract <file>`; add "Lift a small unit only for one of those six reasons, never on your own reading of its risk; a prior `.fail` record already measures `full` (N22)." and a RULING naming the reason. "Wave dispatch": a small unit gets `check` run from its worktree (`cd <worktree> && CLAUDE_PROJECT_DIR=<main> bash <main>/.claude/bin/unit-bookkeeping.sh check <unit> <baseline> --contract <path>`), not the reviewer; a `join:` line for a small unit is first lifted `--because join-conflict`.
`docs/orchestrator-rationale.md`: add `## N22: why a lift needs a named reason (from "Lane routing")`, citing the 2026-11-24 owner RULING and the judgment lifts (with and without a RULING) in `.claude/orchestrator-rulings.log`. In `tests/unit-size.test.sh` update pin rv-o4 to the new command; keep every other pin verbatim. One `[Unreleased]` bullet naming `hl-lift`. Regenerate copies (`node bin/cli.js --update --force-render`) and commit them.

## Depends on
- hl-wave-small

## Affected files
- `bin/unit-size.sh`
- `tests/unit-size.test.sh`
- `agents/orchestrator.md`
- `docs/orchestrator-rationale.md`
- `CHANGELOG.md`

## Do NOT touch
- `tests/stop-gate.test.sh`, `tests/prompt-diet-pins.test.sh`, `tests/unit-scope-prose.test.sh`
- `agents/spec-master.md`, `bin/wave-proof.sh`

## Acceptance criteria
1. run: `bash tests/unit-size.test.sh 2>&1 | grep -cE '^OK +\(hl-l[1-4]\)'`
   exit: 0
   stdout: `4`
   checks: (hl-l1) no `--because` exits 2, no `.lane`; (hl-l2) `--because instinct` exits 2; (hl-l3) all six reasons print and record `reason=at-least because=<reason>`; (hl-l4) both orchestrator copies hold the new command, the "own reading of its risk" sentence and `(N22)`.
   mutation: accept any word after `--because` → (hl-l2) FAIL.
2. run: `bash tests/unit-size.test.sh >/dev/null 2>&1`
   exit: 0
   stdout: empty
   mutation: put the old rv-o4 command back → exit 1.
3. run: `for t in stop-gate prompt-diet-pins unit-scope-prose knowledge-writes; do bash tests/$t.test.sh >/dev/null 2>&1 || echo "$t"; done`
   exit: 0
   stdout: empty
   mutation: delete `flag left by its writer's stop (it overrides` → prints `stop-gate`.
4. run: `grep -c '^## N22: why a lift needs a named reason' docs/orchestrator-rationale.md`
   exit: 0
   stdout: `1`
5. run: `bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
