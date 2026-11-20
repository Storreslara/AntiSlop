---
name: project-worktree-hooks-blind
description: A Claude Code isolation-worktree subagent's hooks run with the MAIN clone as project dir, so every path-keyed gate is silently blind to its writes; its base is origin/master, not local HEAD
metadata:
  type: project
---

Measured 2026-11-20 (swarm-parallel spike, sp-respec): an `isolation: "worktree"` subagent's
worktree is branched from `origin/master` (88 commits behind local master), its hooks run with
`CLAUDE_PROJECT_DIR` = the main clone (pending-review flag landed in main), and its own Bash has
`CLAUDE_PROJECT_DIR` unset and refuses compound commands (`;`, `&&`, redirects).
`writer-scope-gate.sh` replayed on the probe transcript in main mode exits 0 and logs nothing:
worktree Write paths fall under the `.claude/` exemption and commit files are absent from the main
tree. harness-integrity-gate and protected-paths relativize to main too, so they never match.

**Why:** an unlogged allow looks identical to "gate ran and judged in scope"; the spike's
`scope_gate_log: none` was read as "gate would block", but a replay showed fail-open blindness.

**How to apply:** for any plan that puts a writer in a worktree, replay the gate on the real
transcript (meta.json has `worktreePath`) instead of inferring from code; put the scope check
somewhere that runs in the worktree or at merge time. See [[feedback-verify-own-criteria-nonvacuous]].
