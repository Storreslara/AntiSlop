# swarm-parallel: wave dispatch with per-unit review

Date: 2026-11-19. Status: draft for owner approval; owner answers (rounds 1-3) recorded in `docs/plans/swarm-parallel/findings.md`.
Appendix (scorecard, Clarifications, constitution check, Self-check, sweeps, PRD mapping): `docs/plans/swarm-parallel/appendix.md`.
Build precondition: every crsi-memory unit (`docs/plans/2026-11-19-crsi-memory.md`) has passed (all 14 landed by
2026-11-20), and every unit of the crsi-followups plan (`docs/plans/2026-11-20-crsi-followups.md`) has passed. Nothing
here, S0 included, is dispatched before both. crsi-followups edits files this plan also edits: `CHANGELOG.md`,
`tests/validate.sh`, `bin/cli.js` and `.claude/persona-config.json` (sp-flags, sp-route, sp-stamp, sp-proof,
sp-specwaves, sp-record), and `agents/reviewer.md` and `bin/review-precheck.sh` (U6, and every contract's criterion
format). No crsi-followups contract was committed at this revision (2026-11-20), so no swarm contract names one under
`## Depends on`; this paragraph is the dependency. Later on 2026-11-20 all six crsi-followups units landed, so the
precondition holds; the re-run below is still due. After crsi-followups lands, re-run each swarm contract's runnable
criteria and the precheck's criterion parse before dispatch; a changed baseline is amended before dispatch (Decision 6).

## Goal

Let the orchestrator dispatch a **wave**, a set of at most 3 proven-independent units, at once: one lead-programmer
per unit, each in its own git worktree, each reviewed separately, merged by one join step, with one scribe after
the join. spec-master plans waves; the owner approves each wave plan before fan-out. The Writer/Reviewer split,
the 2-FAIL cap and the Escalation ladder stay per unit. Subagent-orchestrator mode only.

Goal clauses (each maps to a unit criterion; appendix CHK1-CHK11):
- G1. What a worktree subagent's hooks see is measured before any worktree design is built (U0a, U0b).
- G2. A pending-review flag names its unit; a reviewer's stop clears only its unit's flags (U1).
- G3. The route gate blocks a gated dispatch only for a unit that already has a flag (U2).
- G4. A writer's stop is tripped only by a verdict marker of its own unit (U3).
- G5. A script proves a wave independent: write sets, test readers, ordering, release files, registries, width, lanes, gating (U4).
- G6. spec-master writes waves and dependency edges into plans and contracts (U5).
- G7. The orchestrator shows the wave plan, gets one approval, fans out, reviews per unit (U6).
- G8. A join step squash-merges passed branches in plan order into a new ref and owns release files and registries (U7).
- G9. The ledger holds a prediction before the first gate change (S0); glossary and ADR record the change (U8).

## Decisions

1. **Terms.** A **wave** is a set of units dispatched together after a passing wave proof. This is a new meaning:
   `CONTEXT.md:543` uses "wave end" for task-master's turn boundary, which U8 marks as historical. A **swarm** is
   the lead-programmers of one wave in flight; it is never a name for agent-teams mode. A **wave plan** is the
   orchestrator's summary the owner approves. The **wave proof** is `bin/wave-proof.sh`'s verdict. The **join step**
   is the merge-and-release unit after a wave.
2. **Unit binding at dispatch time** (ADR-0016 `:25-27`). The writer's unit comes from its `dispatch-lane.log`
   record (`unit=`), which `stop-gate.sh:33-50` already locates by `toolUseId` and prompt hash. Reviewer dispatches
   get the same record in a new `.claude/reviewed/review-dispatch.log`, written by `reviewer-route-gate.sh` when the
   prompt's first non-blank line is `Unit: <id>`. Flag files stay agent-keyed (D1 in `tests/state-distinctions-manifest.test.sh`);
   the flag's first line gains ` unit=<id>`.
3. **Fail toward today.** A flag with no `unit=`, a reviewer stop whose unit cannot be resolved, a dispatch with no
   `Unit:` line, and every adapter port (which never set the new variables) all behave exactly as today: global
   blocking and global clearing. Parallelism exists only where the unit is proven.
4. **No marker-written check returns.** ADR-0044 retired the review-join stamp's "reviewer must write a marker"
   check; this plan restores per-unit scoping only, not that check.
5. **Edit the core once, regenerate the ports.** Hook logic changes land in `hooks/scripts/lib/*-core.sh`; the
   adapter copies and `.claude/` shipped copies are regenerated with `node bin/cli.js --update --force-render` in the
   same unit and listed as affected files (`bin/cli.js:678-687`).
6. **Contracts are final before dispatch.** After dispatch only a fix contract changes scope. Each contract lists,
   up front, every test that reads, greps, pins, or copies into a temp dir a file it edits (crsi CHK20-21). Contracts for U6, U7 and U8 are
   written only after U0b records its verdict; S0's after crsi-memory lands, against the ledger CLI that exists then.
   2026-11-20 (owner): a test reads a file when it holds the file's full path or its basename, as written (U4); every
   criterion reads the stream its script writes: `review-precheck.sh` discards stderr, so `bin/wave-proof.sh` prints
   every `proof:` line, the verdict included, on stdout (U4, sp-proof Objective).
7. **Spike verdict gates the worktree units.** U6 and U7 proceed only on `verdict: proceed` in
   `docs/plans/swarm-parallel/spike-result.md`. On `revise`, spec-master re-specs U6-U8 first, as a dated
   `## Convergence follow-ups` section; U1-U5 stand either way.
8. **This plan is built one unit at a time**, in the order S0, U0a, U0b, U1-U8. Every unit after S0 edits a file
   another unit edits or depends on one, so none is wave-eligible; U4's criterion 3 shows the proof rejecting U1 with
   U3. The first real wave is the first later plan whose wave proof passes.
9. **Release files and derived copies at the join.** In a wave, content units list no release file
   (`CHANGELOG.md`, `.claude-plugin/plugin.json`, `package.json`); the join step adds their entries. Derived copies
   under `.claude/` are regenerated by the join step. This plan's own units, built sequentially, each add one
   `CHANGELOG.md` `[Unreleased]` bullet as today.
   2026-11-20 (owner): after merging, the join step regenerates the `.claude/` shipped copies and the
   `.claude/persona-config.json` file hashes with `node bin/cli.js --update --force-render`; they never count as a proof
   failure or a rebase conflict; source files still do. 2026-11-20 (owner): a rebase conflict becomes a counted FAIL
   through the reviewer: the orchestrator dispatches the reviewer for the conflicted unit with the `join: conflict` line,
   and the reviewer returns FAIL (defect: the wave proof missed a coupling). Only the reviewer writes `.fail` records,
   so the 2-FAIL cap and the Escalation ladder count it.
10. **Measurement.** S0 records the prediction: wall time per unit down, tokens at most 1.2x the sequential
   baseline, over the first 10 wave units. 2026-11-20 (owner): the prediction is stored as text, with no ledger
   data-shape change; the outcome is measured with the A/B harness ratios `R_wall` and `R_tokens`
   (`tests/abtest-score.test.sh`), not crsi-memory's outcome rule, whose metrics are `fail_rate`, `cap_hit_rate`,
   `refuted_rate` and `escaped_rate` only (`bin/improvement-ledger.js:286`). How S0 stores the text: Open Question 1.

## Units

Lanes are measured per contract file with `bash .claude/bin/unit-size.sh <unit> --contract <file>` under a scratch
`CLAUDE_PROJECT_DIR`; expected lanes are given here and recorded with each contract batch.
Every hook unit's last criterion is `bash tests/validate.sh` (Bash tool timeout 600000), exit 0.

### S0 sp-ledger — ledger prediction before the first gate change (orchestrator step)
Done. The orchestrator stored the prediction as an `open-problem` name (Open Question 1, option a; no ledger code
change): `units run one at a time; swarm predicts R_wall < 1 and R_tokens <= 1.2 over the first 10 wave units`.
The ledger is gitignored per-clone state, so Decision 10 is the durable record. Text trimmed 2026-11-20 for size;
CLI evidence and criteria are in `swarm-parallel/contracts/sp-ledger.md`.

### U0a sp-probe — worktree probe dispatch (measurement, no master deliverable)
Done. One lead-programmer with `isolation: "worktree"` ran the probe commands in its worktree and committed
`probe/in-agent.txt` on its branch; the orchestrator ran the read-only main-clone probes; no reviewer. Probe list and
criteria: `swarm-parallel/contracts/sp-probe.md` (trimmed 2026-11-20 for size).

### U0b sp-record — record the spike result (small)
Done. `docs/plans/swarm-parallel/spike-result.md` holds one `key: value` line per probe field and `verdict: revise`,
which triggered the Convergence follow-ups below. Field list, rule and criteria: `swarm-parallel/contracts/sp-record.md`.

### U1 sp-flags — the flag names its unit; reviewer stop clears its own (full)
`hooks/scripts/stop-gate.sh` sets `writer_unit` from the lane record it already reads, and on a reviewer stop sets
`reviewer_unit` from `review-dispatch.log` the same way. `hooks/scripts/reviewer-route-gate.sh` appends
`<utc> tool_use_id=<id> prompt=<sha256> unit=<id>` to `.claude/reviewed/review-dispatch.log` for a reviewer dispatch
whose first non-blank line is `Unit: <id>` (`UNIT_ID_CHARCLASS`, no new spelling). `stop-gate-core.sh` writes
`<utc> agent=<id> unit=<writer_unit>` when set; a reviewer stop with `reviewer_unit` set deletes only flags whose
first line carries that `unit=` plus every flag with no `unit=`; otherwise every flag, as today. Shipped and adapter
copies regenerated. New suite `tests/swarm-flags.test.sh`, cases (sw-1)-(sw-5) above its `failures > 0` exit (they include a reviewer
stop for unit X leaving unit Y's flag, and an unresolved reviewer unit clearing every flag: gate-audit-step3 notes),
registered in `tests/validate.sh`. Must stay green unedited: `tests/state-access-constraints.test.sh` (C2),
`tests/state-distinctions-manifest.test.sh` (D1), `tests/adapter-stop-gate-parity.test.sh`, `tests/stop-gate.test.sh`.
`tests/self-report-tally.test.sh:34` comment is updated.
AC: 1. `bash tests/swarm-flags.test.sh 2>&1 | grep -cE '^OK +\(sw-[1-5]\)'` prints `5`; mutation: make the reviewer
stop clear every flag again → (sw-3) FAIL. 2. the four must-stay-green suites each exit 0. 3. `validate.sh`.

### U2 sp-route — route gate blocks only the same unit (full)
`reviewer-route-gate-core.sh` reads the dispatch's `Unit:` line; a gated dispatch is refused only while a flag
carries the same `unit=`, or any flag carries none; with no `Unit:` line, as today. Its `review-dispatched:` marking
touches only the reviewer's unit's flags and unit-less flags. `bin/unit-bookkeeping.sh flag <defer|skip> <reason>`
gains `--unit <id>` (only that unit's flags, never creating one: rv-tools note); without it, unchanged. Copies regenerated. Suite
`tests/swarm-route.test.sh` (sr-1)-(sr-5); `tests/unit-bookkeeping.test.sh` gains (ub-unit). Must stay green:
`tests/reviewer-route-gate-caller.test.sh`, `tests/review-gating-off.test.sh`, `tests/agent-identity-namespace.test.sh`.
AC: 1. `bash tests/swarm-route.test.sh 2>&1 | grep -cE '^OK +\(sr-[1-5]\)'` prints `5`; mutation: drop the unit
filter → (sr-2) FAIL. 2. `bash tests/unit-bookkeeping.test.sh 2>&1 | grep -cE '^OK +\(ub-unit\)'` prints `1`.
3. the three must-stay-green suites exit 0. 4. `validate.sh`.

### U3 sp-stamp — writer stamp per unit (full)
`dispatch-hygiene.sh` also touches `.claude/reviewed/.writer-dispatch-stamp.<unit>` on an allowed gated dispatch with
a `Unit:` line (same EXIT-trap rule). `stop-gate-core.sh`: with `writer_unit` set and that stamp present, only
`reviewed/<writer_unit>.{pass,fail,blocked}` newer than it trips the stop; otherwise the global check, as today.
Copies regenerated. Suite `tests/swarm-stamp.test.sh` (ss-1)-(ss-4). Must stay green:
`tests/dispatch-hygiene.test.sh`, `tests/stop-gate.test.sh`, `tests/writer-scope-gate.test.sh`,
`tests/adapter-stop-gate-parity.test.sh`, `tests/state-access-constraints.test.sh`.
AC: 1. `bash tests/swarm-stamp.test.sh 2>&1 | grep -cE '^OK +\(ss-[1-4]\)'` prints `4`; mutation: compare every
unit's markers again → (ss-2) FAIL. 2. must-stay-green suites exit 0. 3. `validate.sh`.

### U4 sp-proof — the wave proof script (full)
New `bin/wave-proof.sh <contract>...` plus shipped copy `.claude/bin/wave-proof.sh` (added to `BIN_HELPER_FILES` in
`bin/cli.js`). Read-only; temp files only under `mktemp -d`. It prints one line per finding and a verdict:
`proof: fail width n=<n>` (more than 3); `proof: fail gating-off`; `proof: fail lane` (fewer than 2 units medium or
full, measured by `unit-size.sh` under a temp `CLAUDE_PROJECT_DIR`); `proof: fail release-file <unit> <path>`;
`proof: fail write-overlap <a>:<b> <path>`; `proof: fail registry <path>` (`tests/validate.sh` in two units, unless
`--join-owns <path>`); `proof: fail test-read <a>:<b> <test>` (a test under `tests/` that names a file of one unit
is written by, or also names a file of, the other; a test names a file when it holds its full path or its basename,
as written); `proof: fail order <a>-><b>` (a `## Depends on` entry inside the
wave). Derived copies under `.claude/` are left out of overlap (Decision 9). Exit 0 with `proof: pass units=<ids>`,
1 on any fail, 2 with `proof: unmeasurable <reason>`. Every `proof:` line goes to stdout (Decision 6). Suite `tests/wave-proof.test.sh` (wp-1)-(wp-9), registered.
AC: 1. `bash tests/wave-proof.test.sh 2>&1 | grep -cE '^OK +\(wp-[1-9]\)'` prints `9`; mutation: skip the test-read
pass → (wp-7) FAIL. 2. `bash bin/wave-proof.sh /nonexistent.md; echo $?` prints `proof: unmeasurable ...` then `2`.
3. `bash bin/wave-proof.sh docs/plans/swarm-parallel/contracts/sp-flags.md docs/plans/swarm-parallel/contracts/sp-stamp.md | grep -c '^proof: fail write-overlap sp-flags:sp-stamp hooks/scripts/lib/stop-gate-core.sh$'`
prints `1`. 4. `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
exit 0. 5. `validate.sh`.

### U5 sp-specwaves — spec-master plans waves (medium)
`agents/spec-master.md` (and `.claude/agents/spec-master.md`): a plan with 2 or more units gets a `## Waves` section;
each contract may carry `## Depends on` (unit ids); spec-master runs `bash .claude/bin/wave-proof.sh` on each
proposed wave and pastes its verdict line; a failing wave is split, never forced. Release files are left to the join
unit in wave plans. Phrased conditionally for optional personas (P4). Tests that pin spec-master prose are listed in
the contract after a sweep.
AC (the contract pins exact counts measured at its baseline): 1. `grep -cF '## Waves' agents/spec-master.md` and
`grep -cF 'wave-proof.sh' agents/spec-master.md` each print their pinned count (both `0` today); 2.
`node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` exit 0;
3. `validate.sh`.

### U6 sp-wave — orchestrator wave dispatch (full; amended 2026-11-20, A1-A5)
`agents/orchestrator.md` gains `## Wave dispatch`, before `## Default feature pipeline`:
1. Re-run `bash .claude/bin/wave-proof.sh <contract>...`; on fail, unmeasurable or review gating off, refuse fan-out.
2. One `AskUserQuestion` (units, proof lines, shared-file owners, dispatch count vs sequential); no fan-out before approval.
3. Record `Wave baseline: <sha>` (`git rev-parse HEAD`, clean tree). One message dispatches every writer with `isolation: "worktree"`, `Unit:` first.
4. The writer's first command is `git reset --hard <start>` (the baseline; for a fix, the unit's branch), then `git rev-parse HEAD`; it runs criterion n as `bash .claude/bin/review-precheck.sh <unit> <baseline> --contract <path> --criterion <n>`, one simple command per call, no agent-memory commit. A refused reset or precheck parks the wave.
5. Review each unit as it reports; the reviewer dispatch adds `Worktree: <path>` and the baseline; a fix dispatch quotes the `.fail` defects.
6. A parked or exhausted unit stops only the units that depend on it; an amended contract re-runs the proof before the join.
7. Then `bash .claude/bin/wave-join.sh <wave-id> <baseline> <contract>:<branch>...` in plan order; it only creates `wave/<wave-id>`. A `join: conflict|scope|protected|base` line goes to that unit's reviewer for a FAIL (Decision 9); the join re-runs without it under a new id. After `join: done`, as separate steps: `git merge --ff-only --no-overwrite-ignore --no-autostash wave/<wave-id>` (a refusal parks the wave); `git worktree remove` for each `join: worktree` path only if `git -C <path> status --porcelain --untracked-files=all --ignored` prints nothing; the join unit's writer runs `node bin/cli.js --update --force-render` (Open Question 4); then one scribe (if present).
`templates/persona-protocol.md`: "Review ownership" gains `In a wave (subagent-orchestrator mode only)` (per-unit flags; the reviewer checks from the unit's worktree); "Review markers" reads `Only one unit is ever mid-review outside a wave`. Adapters untouched. AC: `sp-wave.md`.

### U7 sp-join — the join step (full; amended 2026-11-20, A4)
`bin/wave-join.sh` plus shipped copy, per A4 (redesigned 2026-11-20 after FAIL 9): checks every unit first, then builds one squash commit per unit on HEAD in a temporary index, stopping at the first `join: conflict`, and creates `refs/heads/wave/<id>`; it never writes the work tree, the index, a worktree or another ref. Suite `tests/wave-join.test.sh` (wj-1)-(wj-15). AC: `sp-join-fix9.md`.

### U8 sp-docs — glossary and ADR (scribe; amended 2026-11-20)
`CONTEXT.md`: **wave**, **swarm** (_Avoid_: for agent-teams mode), **wave plan**, **wave proof**, **join step**, **release file**, **append-only registry**, **wave baseline**; a dated line in **unit-exclusivity axis**; in **dispatch checkpoint**, "wave end" marked task-master's historical turn boundary. New ADR "Wave dispatch with per-unit review" records F1-F4 and A1-A4, superseding ADR-0044's review-join rationale clause and ADR-0037's whole-tree rationale; each gets a dated pointer line. AC: `sp-docs.md`.

## Convergence follow-ups (2026-11-20, spike `verdict: revise`)

Findings (spike result, gate replay, code read; incumbent table in the appendix):
F1. The worktree was based on `origin/master` (96bd0179, 88 behind), not the dispatch baseline.
F2. Every hook ran with the main clone as project dir (the flag landed there). `writer-scope-gate.sh` replayed on the probe transcript exits 0, unlogged: its baseline check passes against main `HEAD`, but worktree paths are skipped (`.claude/` exempt, commit files absent in main). `harness-integrity-gate.sh` and `protected-paths.sh` also relativize to main. The path gates are blind to worktree writes; none blocks.
F3. The worktree has no `.claude/reviewed` or `.claude/bookkeeping`.
F4. The harness refuses compound Bash commands (`;`, `&&`, redirects) in a worktree agent.

A1. **Start point** (F1): the writer resets to the named start (U6 item 4). Rejected: pushing master to origin (publishes; base rule measured once); orchestrator-made worktrees (no harness isolation).
A2. **Criteria in a worktree** (F4): `review-precheck.sh --criterion`, one command reading the baseline contract (Open Question 2).
A3. **Review from the worktree** (F2, F3): precheck `scope:` lines replace the blind stop gate; `.fail` defects travel in the fix dispatch.
A4. **The join re-judges scope** (F2): `sp-join.md` checks base, scope and two protected sources before any merge, then squash-applies diffs without `.claude/`, so no branch's `.claude/` edit lands or conflicts. Replaces "rebase and fast-forward". 2026-11-20 (owner, after FAIL 9): the join is plumbing only and creates `wave/<id>`; the orchestrator fast-forwards, removes worktrees and has the regeneration run as separate steps (U6 item 7); no wave step relies on the join touching the tree.
A5. **Order**: sp-join, sp-wave (its prose names the join script), sp-docs.

## Open Questions

1. **How S0 stores the prediction text** (CHK20; Decision 10). Owner (2026-11-20): (a), `open-problem` with the prediction in
   the problem's name, no ledger code change; the options as asked are in the appendix.

2. **Criteria in a worktree** (A2, F4). Owner: (a). (a) Recommended: as A2; a refused reset or precheck parks the wave. (b) (a) after a probe unit measuring both in a worktree, before sp-wave. (c) Writers run no compound criterion; the reviewer runs them first.
3. **Blind path gates** (F2). Owner: (a). (a) Recommended: accept, A3 and A4 as backstops, no gate edit. (b) A hook unit before sp-join: `writer-scope-gate.sh` judges the `worktreePath` in the transcript's `.meta.json`. (c) (a), and no unit listing a sensitive path joins a wave.
4. **Who runs and commits the regeneration** Answered 2026-11-20 (owner): (a). (CHK38, U6 item 7). (a) Recommended: the join unit's writer runs `node bin/cli.js --update --force-render` first and commits the copies with the release entries, reviewed like any unit. (b) The orchestrator runs it and commits only tracked `.claude/` paths by name. (c) The orchestrator runs it and leaves it uncommitted for the join unit's writer.

## Scribe update hint

- CONTEXT.md (via U8): wave, swarm, wave plan, wave proof, join step, release file, append-only registry;
  amendment to unit-exclusivity axis; historical note on "wave end".
- ADR: one new ADR (U8). Pointer lines in ADR-0044 and ADR-0037.
- Knowledge proposal (2026-11-20): **join step** covers the plumbing join creating `wave/<id>` plus the orchestrator's fast-forward, worktree removal and regeneration.
- Knowledge proposal: `docs/harness-glossary.md` may need `review-dispatch.log` and the per-unit writer stamp.

## Dispatch section

Contracts (linked as written; measured lane from `unit-size.sh --contract` under a scratch `CLAUDE_PROJECT_DIR`):
- [sp-ledger](swarm-parallel/contracts/sp-ledger.md) (S0): orchestrator step, no writer or reviewer; measures full (files=0, reason=empty: its one path is gitignored); first, after crsi-followups.
- [sp-probe](swarm-parallel/contracts/sp-probe.md): measured small (files=1); dispatched with `--at-least medium` so its stop writes the flag it measures.
- [sp-record](swarm-parallel/contracts/sp-record.md): small (files=1); after sp-probe.
- [sp-flags](swarm-parallel/contracts/sp-flags.md): full (files=9, sensitive).
- [sp-route](swarm-parallel/contracts/sp-route.md): full (files=9, sensitive); after sp-flags.
- [sp-stamp](swarm-parallel/contracts/sp-stamp.md): full (files=7, sensitive); after sp-flags.
- [sp-proof](swarm-parallel/contracts/sp-proof.md): full (files=5, sensitive); after sp-stamp. Amended 2026-11-20: stdout verdict, path-or-basename test-read, `escalation-retired` run in its three modes (3068 bytes).
- [sp-specwaves](swarm-parallel/contracts/sp-specwaves.md): full (files=2, sensitive: `agents/`; plan expected medium); after sp-proof. Amended 2026-11-20: `escalation-retired` run in its three modes (3070 bytes).
- [sp-join](swarm-parallel/contracts/sp-join.md), [sp-wave](swarm-parallel/contracts/sp-wave.md), [sp-docs](swarm-parallel/contracts/sp-docs.md): 2026-11-20 (Convergence follow-ups); full (files=5), full (files=3), medium (files=5); all sensitive but sp-docs.
- sp-join fix contracts: [sp-join-fix9](swarm-parallel/contracts/sp-join-fix9.md) (2026-11-20, plumbing-only redesign after FAIL 9) supersedes fix1-fix8.
- [sp-proofbreadth](swarm-parallel/contracts/sp-proofbreadth.md) (2026-11-21, owner): narrows sp-proof's test-read (sp-proof PASS notes); small (files=3).
- Every contract is dispatched only after crsi-followups lands (Build precondition); crsi-followups landed 2026-11-20.
Order: S0, sp-probe, sp-record, sp-flags, sp-route, sp-stamp, sp-proof, sp-specwaves, sp-join, sp-wave, sp-docs (A5).
