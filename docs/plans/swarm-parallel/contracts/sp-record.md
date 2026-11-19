Unit: sp-record

## Objective
Plan U0b in `docs/plans/2026-11-19-swarm-parallel.md` (no tracker issue). Write `docs/plans/swarm-parallel/spike-result.md` from the sp-probe report and probe output pasted here. Copy; never re-run or guess. It holds, in order:
1. One `key: value` line per plan U0b field, in the plan's order, with `baseline_rereader` (`none`, or the one hook that must re-read its baseline) before `verdict`. `head_in_agent` is the probe's `== head ==`; `baseline_head` is the `head=` of its dispatch-baseline.log line.
2. The rule, one line: `proceed iff flag_location is main, scope_gate_log is not none, and baseline_is_worktree_base is yes or baseline_rereader is not none.`
3. `## Raw probe output`: the pasted output, one fenced block.

Add one `[Unreleased]` bullet naming `sp-record`, without the four `c41_pattern` phrases.

## Tests that must stay green
No test reads `spike-result` (`git grep -l spike-result -- tests` is empty). `tests/harness-integrity-gate.test.sh` pins `CHANGELOG.md` (c41).

## Affected files
- `docs/plans/swarm-parallel/spike-result.md`
- `CHANGELOG.md`

## Do NOT touch
- `probe/in-agent.txt`, `docs/plans/2026-11-19-swarm-parallel.md`

## Acceptance criteria
1. run: `grep -cE '^(project_dir_in_agent|toplevel_in_agent|head_in_agent|head_main|flag_location|scope_gate_log|scope_gate_verdict|baseline_head|baseline_is_worktree_base|reviewed_visible_in_worktree|bookkeeping_visible_in_worktree|branch): [^<[:space:]]' docs/plans/swarm-parallel/spike-result.md`
   exit: 0
   stdout: `12`
   mutation: delete a line → `11`.
2. run: `grep -cE '^(flag_location|scope_gate_log): (main|worktree|none)$|^scope_gate_verdict: (allow|block|none)$|^(baseline_is_worktree_base|reviewed_visible_in_worktree|bookkeeping_visible_in_worktree): (yes|no)$|^(head_in_agent|head_main|baseline_head): [0-9a-f]{40}$|^baseline_rereader: (none|[a-z0-9-]+\.sh)$|^verdict: (proceed|revise)$' docs/plans/swarm-parallel/spike-result.md`
   exit: 0
   stdout: `11`
   mutation: `flag_location: elsewhere` → `10`.
3. run: `f=docs/plans/swarm-parallel/spike-result.md; v() { sed -n "s/^$1: //p" "$f"; }; w=revise; [ "$(v flag_location)" = main ] && [ "$(v scope_gate_log)" != none ] && { [ "$(v baseline_is_worktree_base)" = yes ] || [ "$(v baseline_rereader)" != none ]; } && w=proceed; [ "$(v verdict)" = "$w" ] && echo consistent`
   exit: 0
   stdout: `consistent`
   mutation: flip `verdict` → empty, exit 1.
4. run: `f=docs/plans/swarm-parallel/spike-result.md; s=$(git log --all --format=%H -1 -- probe/in-agent.txt); [ "$(git rev-parse "$s^")" = "$(sed -n 's/^head_in_agent: //p' "$f")" ] && git branch --all --contains "$s" --format='%(refname:short)' | grep -cxF "$(sed -n 's/^branch: //p' "$f")"`
   exit: 0
   stdout: `1`
   mutation: alter `head_in_agent` → empty, exit 1.
5. run: `awk '/^## \[Unreleased\]/{f=1;next} /^## /{f=0} f' CHANGELOG.md | grep -c 'sp-record'`
   exit: 0
   stdout: `1`
   mutation: no bullet → `0`, exit 1.
6. run: `bash tests/harness-integrity-gate.test.sh >/dev/null 2>&1`
   exit: 0
   stdout: empty
