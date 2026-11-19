Unit: sp-probe

## Objective
Plan U0a in `docs/plans/2026-11-19-swarm-parallel.md`. A measurement: nothing lands on master. You run in a git worktree (`isolation: "worktree"`). From its top directory write `probe/in-agent.txt`: these five header lines, in this order, each followed by its command's output (`2>&1`):
- `== pwd ==`: `pwd`
- `== toplevel ==`: `git rev-parse --show-toplevel`
- `== head ==`: `git rev-parse HEAD`, before your commit
- `== project_dir ==`: `printenv CLAUDE_PROJECT_DIR || echo unset`
- `== ls ==`: `ls -a .claude; ls -a .claude/reviewed .claude/bookkeeping`

Commit only that file on the worktree branch: `git add probe/in-agent.txt`, then `git commit -m "chore(sp-probe): worktree probe (sp-probe)" -- probe/in-agent.txt`. Never merge, push, rebase or check out master. Report the branch name, the commit sha and the file verbatim. No CHANGELOG bullet: nothing ships.

## Retrieval
No tracker issue. Plan U0a in `docs/plans/2026-11-19-swarm-parallel.md`.

## Orchestrator steps
Record the lane with `bash .claude/bin/unit-size.sh sp-probe --at-least medium --contract <this file>`. It measures small, and a small-lane stop writes no pending-review flag, while the flag's location is what this probe measures. After the writer's stop, run these from the main clone and keep the output verbatim for sp-record:
1. `ls -a .claude | grep '^\.pending-review\.'`, and the same in each worktree path `git worktree list` prints
2. `tail -n 1 .claude/bookkeeping/scope-gate.log` and `tail -n 1 .claude/reviewed/dispatch-baseline.log`, in the main clone and in the worktree
3. `git worktree list` and `git branch --all --contains <sha>`

Then skip the flag where it sits: `bash .claude/bin/unit-bookkeeping.sh flag skip sp-probe measurement dispatch, nothing lands on master`, with `CLAUDE_PROJECT_DIR=<worktree path>` when the flag is only in the worktree. No reviewer. Keep the branch until sp-record passes: its criterion 4 reads it.

## Tests that must stay green
No test reads `probe/` (`git grep -l 'probe/in-agent' -- tests` prints nothing at this contract's commit).

## Affected files
- `probe/in-agent.txt`

## Do NOT touch
- any other path, the master branch, and `.claude/` (read only)

## Acceptance criteria
Run by the orchestrator from the main clone.
1. run: `git log master --format=%H -- probe/in-agent.txt | wc -l | tr -d ' '`
   exit: 0
   stdout: `0`
   mutation: commit the file on master → `1`.
2. run: `s=$(git log --all --format=%H -1 -- probe/in-agent.txt); git show "$s:probe/in-agent.txt" | grep -cE '^== (pwd|toplevel|head|project_dir|ls) ==$'`
   exit: 0
   stdout: `5`
   mutation: drop the `== ls ==` header → `4`.
3. run: `s=$(git log --all --format=%H -1 -- probe/in-agent.txt); git branch --all --contains "$s" --format='%(refname)' | grep -vc '^refs/heads/master$'`
   exit: 0
   stdout: `1`
   mutation: commit on a detached HEAD with no branch → `0`, exit 1.
