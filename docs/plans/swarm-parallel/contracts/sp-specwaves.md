Unit: sp-specwaves

## Objective
Plan U5 of `docs/plans/2026-11-19-swarm-parallel.md`, plus:
- After sp-proof passes (criterion 2 runs its shipped script).
- Add one bullet `**Plan waves**` after "Emit the dispatch contracts" in `agents/spec-master.md`; regenerate the shipped copy. It says, each literal of criterion 1 on exactly one line:
  - a plan with 2 or more units gets a `## Waves` section, one line per wave of at most 3 units, e.g. `- W1: <id>, <id>: proof: pass units=<id>,<id>`;
  - a contract states each ordering dependency in its Objective and under `## Depends on` as `- <unit-id>` bullets;
  - once every contract is committed, run `bash .claude/bin/wave-proof.sh <contract>...` per wave of 2 or more and paste its verdict line; on fail or unmeasurable, split it, never force it, and re-run after any contract edit; if the script is absent, every wave is one unit;
  - in a wave, content units list no release file; the join unit after it does;
  - the wave plan is a proposal the owner approves before any fan-out; you never dispatch a wave.
- `reviewer` or `scribe` only with "(if present)". Keep every phrase criterion 3's suites pin; frontmatter and protocol block unchanged.
- One `[Unreleased]` bullet naming `sp-specwaves`, no `c41_pattern` phrase.

## Depends on
- sp-proof

## Tests that must stay green
Criterion 3's suites run, copy or pin these files. Edit none.

## Affected files
- `agents/spec-master.md`
- `.claude/agents/spec-master.md`
- `.claude/persona-config.json`
- `CHANGELOG.md`

## Do NOT touch
- `templates/persona-protocol.md`, `agents/orchestrator.md`, `bin/wave-proof.sh`

## Acceptance criteria
1. run: `for p in '**Plan waves**' '## Waves' '## Depends on' 'bash .claude/bin/wave-proof.sh' 'proof: pass units=' 'split it, never force it' 'every wave is one unit' 'list no release file' 'before any fan-out' 'you never dispatch a wave' 'at most 3 units'; do for f in agents/spec-master.md .claude/agents/spec-master.md; do [ "$(grep -cF -- "$p" $f)" = 1 ] || echo "$f: $p"; done; done`
   exit: 0
   stdout: empty
   mutation: delete the split sentence → prints its two lines.
2. run: `c=docs/plans/swarm-parallel/contracts; bash .claude/bin/wave-proof.sh $c/sp-flags.md $c/sp-stamp.md >/dev/null; echo $?`
   exit: 0
   stdout: `1`
3. run: `for t in persona-prose-pins knowledge-writes prompt-diet-pins harness-integrity-gate bin-helpers-scaffold plan-size-cap; do bash tests/$t.test.sh >&/dev/null || echo $t; done; for m in prose code-hdg code-bin; do bash tests/escalation-retired.test.sh $m >&/dev/null || echo $m; done; for j in writer-tier-consistency effort-tier-consistency protocol-cross-references cli-backfill orchestrator-model; do node tests/$j.test.js >&/dev/null || echo $j; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
