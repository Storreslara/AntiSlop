# ADR 0048: Wave dispatch with per-unit review

Date: 2026-11-20
Status: Accepted
Related: ADR-0016, ADR-0037, ADR-0044

## Context

Plan `docs/plans/2026-11-19-swarm-parallel.md` lets an owner-approved wave of 2 or 3 independent units run at once, each writer in its own git worktree. Two earlier rationales assumed one unit at a time: ADR-0044 dropped per-unit review-join scoping because only one unit is ever mid-review, and ADR-0037 kept the PASS-marker clean-tree check whole-tree for the same reason. The worktree spike (`docs/plans/swarm-parallel/spike-result.md`, verdict `revise`) measured what a worktree writer sees: its worktree is based on `origin/master`, 88 commits behind local master, so the dispatch baseline is not its ancestor; the pending-review flag lands in the main clone; and the scope gate logs nothing for it.

## Decision

1. A wave runs only after `wave-proof.sh` passes and the owner approves the wave plan. The orchestrator records `Wave baseline: <sha>` on a clean tree.
2. Each worktree writer's first command is `git reset --hard <start>`, the wave baseline (for a fix, the unit's branch), because the worktree is based on `origin/master`.
3. Path gates (`writer-scope-gate.sh` and the reviewed-path gates) judge from the main clone and are blind to worktree writes. The owner accepted this. The net is the criteria and the scope check: writers run criteria through `review-precheck.sh`, the reviewer reviews in the worktree, and `wave-join.sh` re-judges each branch's scope against its contract and the protected sources before creating anything.
4. Each unit is reviewed on its own, with its own pending-review flag and writer stamp. Outside a wave the one-unit-mid-review invariant stands.
5. `wave-join.sh` is plumbing only: it builds `refs/heads/wave/<id>` and never writes the work tree, the index or another ref. The orchestrator then runs `git merge --ff-only --no-overwrite-ignore --no-autostash wave/<id>`. Worktree removal is a separate orchestrator step. The join unit's writer regenerates the `.claude/` copies and commits them; release files and registries belong to the join unit.
6. A `join: conflict`, `scope`, `protected` or `base` line goes to that unit's reviewer for a counted FAIL; the join re-runs without the unit under a new id.

## Alternatives considered

- **Trust the worktree HEAD as the baseline.** Rejected; the spike showed the baseline is not its ancestor.
- **Make the path gates see worktrees.** Not done; the owner accepted the blindness instead, with the join checks and the reviewer precheck as the net.
- **A join that merges into the checked-out branch.** Rejected for a plumbing-only ref the orchestrator fast-forwards to, so a failed join leaves the tree untouched.

## Consequences

- Supersedes the review-join rationale clause of [ADR-0044](0044-retire-escalation-and-bash-scans.md) and the whole-tree rationale of [ADR-0037](0037-agent-memory-excluded-from-clean-tree-precondition.md), for waves only; each carries a dated pointer.
- A writer that edits outside its contract inside a worktree is caught at the join or by the reviewer, not at write time.
- Hook logic is unchanged for a dispatch with no `Unit:` line, and every such dispatch behaves as before.
