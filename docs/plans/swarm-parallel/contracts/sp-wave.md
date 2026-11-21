Unit: sp-wave

## Objective
Plan U6 (A1-A5; item 7 re-amended 2026-11-20) of `docs/plans/2026-11-19-swarm-parallel.md`: write its items 1-7 as `## Wave dispatch` in `agents/orchestrator.md`, before `## Default feature pipeline`, each criterion 1 literal on one line; name reviewer and scribe "(if present)", unbackticked. Then `templates/persona-protocol.md`: a "Review ownership" paragraph opening `In a wave (subagent-orchestrator mode only)` saying the reviewer checks from the unit's worktree; in "Review markers", `Only one unit is ever mid-review` gains ` outside a wave`. Keep pinned phrases; regenerate copies. One `[Unreleased]` bullet naming `sp-wave`, no `c41_pattern` phrase.

## Depends on
- sp-join

## Tests that must stay green
Criterion 3's suites; edit none.

## Affected files
- `agents/orchestrator.md`
- `templates/persona-protocol.md`
- `.claude/agents/orchestrator.md`
- `.claude/agents/reviewer.md`
- `.claude/agents/lead-programmer.md`
- `.claude/agents/spec-master.md`
- `.claude/agents/milestone-auditor.md`
- `.claude/persona-protocol.md`
- `.claude/persona-config.json`
- `CHANGELOG.md`

## Do NOT touch
- `adapters/`, `agents/reviewer.md`, `bin/wave-join.sh`

## Acceptance criteria
1. run: `for p in '## Wave dispatch' 'wave-proof.sh <contract>' 'isolation: "worktree"' 'Wave baseline: <sha>' 'git reset --hard <start>' '--criterion <n>' 'Worktree: <path>' 'wave-join.sh <wave-id> <baseline>' 'merge --ff-only --no-overwrite-ignore --no-autostash wave/<wave-id>' '--untracked-files=all --ignored' 'refuse fan-out' 'stops only the units that depend on it' 'no agent-memory commit'; do [ "$(grep -cF -- "$p" agents/orchestrator.md)" = 1 ] || echo "$p"; done`
   exit: 0
   stdout: empty
   mutation: drop the reset sentence → prints `git reset --hard <start>`.
2. run: `for f in templates/persona-protocol.md .claude/agents/reviewer.md .claude/agents/lead-programmer.md; do for p in 'In a wave (subagent-orchestrator mode only)' "from the unit's worktree"; do [ "$(grep -cF -- "$p" $f)" = 1 ] || echo "$f $p"; done; done; for f in templates/persona-protocol.md .claude/agents/reviewer.md; do grep -qF 'Only one unit is ever mid-review outside a wave' $f || echo $f; done`
   exit: 0
   stdout: empty
   mutation: drop the wave paragraph → prints six lines.
3. run: `for t in persona-prose-pins prompt-diet-pins knowledge-writes unit-scope-prose reviewer-tier; do bash tests/$t.test.sh >&/dev/null || echo $t; done; for m in prose code-hdg code-bin; do bash tests/escalation-retired.test.sh $m >&/dev/null || echo $m; done; for j in adapter-protocol-parity protocol-cross-references protocol-doc-drift cli-backfill orchestrator-model writer-tier-consistency; do node tests/$j.test.js >&/dev/null || echo $j; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
