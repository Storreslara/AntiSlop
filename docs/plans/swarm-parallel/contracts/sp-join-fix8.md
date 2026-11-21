Unit: sp-join

## Objective
fix-of: 2026-11-20T22:46:31Z
diagnosis: none

Owner decision (2026-11-20, after FAIL 8): the join removes nothing. `bin/wave-join.sh` only merges and is read-only on worktrees and branches. Required:
- Delete the worktree-removal loop and the `join: kept <branch>` line from `bin/wave-join.sh`; it never runs `git worktree remove`, `git branch -d/-D`, `rm` on a worktree path, or `git clean`.
- After `join: regen needed`, print one line per unit that has a worktree other than the main clone: `join: worktree <unit> <path> <branch>` (path from `git worktree list --porcelain`); the orchestrator removes worktrees afterwards as its own step (plan A4, amended by the scribe). Then `join: done units=<a>,<b>`, exit 0.
- Keep everything else unchanged.
- Tests: (wj-8) becomes: a unit worktree with a committed file and an untracked `notes.txt` is left byte for byte as it was, under both the default config and `git config status.showUntrackedFiles no`, `join: worktree` lines name it, the branch still exists, exit 0. Written red first against the old script (the config case deletes `notes.txt`). Other cases unchanged; the file ends at (wj-14).
- Header comment, test header and the `sp-join` CHANGELOG clause say exactly this and nothing else.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`..`fix7.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[0-4])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `14`
   mutation: put `git worktree remove` back → (wj-8) FAIL.
2. run: `grep -cE 'worktree remove|branch -[dD]|clean -|rm -rf? "?\$wt|kept' bin/wave-join.sh`
   exit: 1
   stdout: `0`
   mutation: leave one removal → `1`, exit 0.
3. run: `bash bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `join: unmeasurable usage` then `2`
4. run: `cmp {,.claude/}bin/wave-join.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
