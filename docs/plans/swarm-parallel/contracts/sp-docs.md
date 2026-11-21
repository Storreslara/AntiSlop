Unit: sp-docs

## Objective
Plan U8 (A1-A4), `docs/plans/2026-11-19-swarm-parallel.md`.
- `CONTEXT.md` entries, term line `**<term>**:`: wave, swarm (`_Avoid_:` naming agent-teams mode), wave plan, wave proof, join step, release file, append-only registry, wave baseline (the writers' shared dispatch baseline).
- **unit-exclusivity axis** gains a dated line with `outside a wave`; **dispatch checkpoint** marks "wave end" as task-master's `historical turn boundary`.
- ADR 0048 (if taken, amend first), `Status: Accepted`: the spike worktree was based on `origin/master`; path gates, judging from the main clone, are `blind to worktree writes`; hence `git reset --hard <start>`, criteria via `review-precheck.sh`, worktree review, `wave-join.sh` re-judging scope into `wave/<id>` for the orchestrator's `--ff-only` merge. Supersedes ADR-0044's review-join rationale clause and ADR-0037's whole-tree rationale; each gets a dated link.
- One `[Unreleased]` bullet naming `sp-docs`; no `c41_pattern` phrase.

## Depends on
- sp-wave

## Tests that must stay green
Criterion 5's suites; edit none.

## Affected files
- `CONTEXT.md`
- `docs/adr/0048-wave-dispatch-with-per-unit-review.md`
- `docs/adr/0044-retire-escalation-and-bash-scans.md`
- `docs/adr/0037-agent-memory-excluded-from-clean-tree-precondition.md`
- `CHANGELOG.md`

## Do NOT touch
- `agents/`, `templates/`

## Acceptance criteria
1. run: `for t in wave swarm 'wave plan' 'wave proof' 'join step' 'release file' 'append-only registry' 'wave baseline'; do [ "$(grep -cxF -- "**$t**:" CONTEXT.md)" = 1 ] || echo "$t"; done`
   exit: 0
   stdout: empty
   mutation: no swarm entry → prints `swarm`.
2. run: `e() { awk -v t="**$1**:" '$0==t{f=1;next} /^\*\*/{f=0} f' CONTEXT.md; }; e 'unit-exclusivity axis' | grep -c 'outside a wave'; e 'dispatch checkpoint' | grep -c 'historical turn boundary'; e swarm | grep -c '^_Avoid_:.*agent-teams'`
   exit: 0
   stdout: `1` then `1` then `1`
3. run: `a=$(ls docs/adr/*-wave-dispatch-with-per-unit-review.md 2>/dev/null); [ "$(printf '%s\n' $a | grep -c .)" = 1 ] || echo noadr; for p in 'Status: Accepted' 'origin/master' 'blind to worktree writes' 'git reset --hard' 'review-precheck.sh' 'wave-join.sh' '--ff-only' 'ADR-0044'; do grep -qF -- "$p" ${a:-/dev/null} || echo "$p"; done`
   exit: 0
   stdout: empty
   mutation: no blindness sentence → prints `blind to worktree writes`.
4. run: `for f in docs/adr/0044-*.md docs/adr/0037-*.md; do grep -c 'wave-dispatch-with-per-unit-review.md' $f; done`
   exit: 0
   stdout: `1` then `1`
5. run: `for t in glossary-index harness-integrity-gate; do bash tests/$t.test.sh >&/dev/null || echo $t; done; for m in prose code-hdg code-bin; do bash tests/escalation-retired.test.sh $m >&/dev/null || echo $m; done; for j in context-glossary-links ubiquitous-language doc-relative-links protocol-doc-drift; do node tests/$j.test.js >&/dev/null || echo $j; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
