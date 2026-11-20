# swarm-parallel appendix

Plan: `docs/plans/2026-11-19-swarm-parallel.md`. Findings and owner answers: `findings.md`.

## Clarifications
1. Functional scope & success criteria: Partial
2. Domain entities / data model: Partial
3. User interaction flow: Missing
4. Non-functional attributes (perf, security, scale): Partial
5. External dependencies & integrations: Partial
6. Edge cases / failure handling: Missing
7. Technical constraints & tradeoffs: Missing
8. Terminology consistency: Partial
9. Completion / acceptance signals: Missing

- 2026-11-19 Functional scope & success criteria: Q Which mode is in scope? → A: subagent-orchestrator only; agent-teams gets the shared stop and route gate fixes (owner, Q7)
- 2026-11-19 Domain entities / data model: Q What is a unit's review flag keyed by? → A: a flag per unit, bound at dispatch time; the route gate blocks only a second dispatch of the same unit (owner, Q2)
- 2026-11-19 Domain entities / data model: Q Does the flag file name change? → A (self-resolved): no; it stays agent-keyed (D1 distinction) and its first line gains `unit=<id>` (Decision 2)
- 2026-11-19 User interaction flow: Q Where does the owner approve? → A: the wave plan before fan-out, one AskUserQuestion (owner, Q4)
- 2026-11-19 Non-functional attributes (perf, security, scale): Q Width and refusal rules? → A: width at most 3; refuse on fewer than 2 medium-or-heavier units, failed or unmeasurable proof, or review gating off (owner, Q4)
- 2026-11-19 Non-functional attributes (perf, security, scale): Q What prediction is recorded? → A: wall time down, tokens at most 1.2x sequential (owner, Q6); metric names are Open Question 3
- 2026-11-19 External dependencies & integrations: Q Reuse or wait for crsi-memory? → A: spec now, build after crsi-memory lands, ledger entry first (owner, Q6)
- 2026-11-19 Edge cases / failure handling: Q What does a rebase conflict mean? → A: the proof failed; the unit returns to its writer as a FAIL (owner, Q1); the FAIL route is Open Question 2
- 2026-11-19 Edge cases / failure handling: Q Does an exhausted unit stop its siblings? → A: no, unless one depends on it (owner, Q2)
- 2026-11-19 Edge cases / failure handling: Q What do the gates do when the unit cannot be resolved? → A (self-resolved): exactly what they do today (Decision 3)
- 2026-11-19 Technical constraints & tradeoffs: Q Where does each member work? → A: one worktree and branch per unit, after the spike (owner, Q1, Q8)
- 2026-11-19 Technical constraints & tradeoffs: Q How is independence proven? → A: write sets, test readers, ordering edges; release files and registries go to the join (owner, Q3)
- 2026-11-19 Terminology consistency: Q Is "swarm" the agent-teams gear? → A (self-resolved): no; a swarm is the lead-programmers of one wave in flight; "wave" gets a new meaning distinct from `CONTEXT.md:543` (Decision 1, coordinator instruction)
- 2026-11-19 Completion / acceptance signals: Q What ends the plan? → A (self-resolved): U8 passes; the S0 prediction is judged over the first 10 wave units after landing (Decision 10)
- 2026-11-20 Technical constraints & tradeoffs: Q How are derived copies treated at rebase? → A: the join step regenerates the `.claude/` shipped copies and `persona-config.json` file hashes after merging; never a proof failure or rebase conflict (owner, round 3 Q1; Decision 9)
- 2026-11-20 Edge cases / failure handling: Q How does a rebase conflict become a counted FAIL? → A: the orchestrator sends the conflicted unit to the reviewer with the conflict line; the reviewer returns the FAIL; only the reviewer writes FAIL records (owner, round 3 Q2; Decision 9)
- 2026-11-20 Completion / acceptance signals: Q Which metric judges the S0 prediction? → A: stored as text; measured with the A/B harness `R_wall` and `R_tokens`; no ledger data-shape change (owner, round 3 Q3; Decision 10)
- 2026-11-20 Domain entities / data model: Q When does a test read a file, for the wave proof? → A: when it holds the file's full path or its basename, as written (owner, round 3 Q4; U4, sp-proof)
- 2026-11-20 Technical constraints & tradeoffs: Q Which stream do the wave-proof criteria read? → A: stdout; `bin/wave-proof.sh` prints every `proof:` line there, and each contract's criteria read the stream the script writes (owner, round 3 Q5; Decision 6)
- 2026-11-20 External dependencies & integrations: Q Does the plan wait for crsi-followups? → A: yes; built after every crsi-followups unit passes; no crsi-followups contract was committed at this revision, so the dependency is plan text only (coordinator instruction; Build precondition)
- 2026-11-20 External dependencies & integrations: Q Can S0 store a free-text prediction with a shipped ledger command? → A (self-resolved): no; `propose` needs a patch and refuses `hooks/` targets, `open-problem` stores only a name; how to store it is Open Question 1
- 2026-11-20 External dependencies & integrations: Q How does S0 store the prediction text? → A: option (a), `open-problem` with the prediction as the problem name; no ledger code change; Decision 10 is the lasting record (owner)

## Constitution check (.claude/constitution.md v1.2.0)
- P1 "Verify, don't assume": satisfied — U0a/U0b measure worktree hook behaviour before U6/U7 are contracted (Decision 7).
- P2 "Prefer deterministic scripts over LLM re-derivation": satisfied — the wave proof and the join are scripts (U4, U7); ports are regenerated, never hand-edited (Decision 5).
- P3 "Version-stamp discipline": satisfied — content units add `[Unreleased]` bullets; the release commit is separate; in waves the join step owns release files (Decision 9).
- P5 "`tests/validate.sh` is the merge gate": satisfied — every hook unit ends on it; new suites are registered there.
- (SHOULD) P4 "Optional personas degrade gracefully": U5 and U6 prose names reviewer and scribe conditionally.

## Self-check
- CHK1: Is G1 (spike before design) mapped to a runnable criterion? — PASS (U0a AC2, U0b AC1-AC2)
- CHK2: Is G2 (flag names its unit, scoped clearing) mapped? — PASS (U1 AC1, (sw-3) mutation)
- CHK3: Is G3 (route gate same-unit only) mapped? — PASS (U2 AC1)
- CHK4: Is G4 (per-unit writer stamp) mapped? — PASS (U3 AC1)
- CHK5: Is G5 (wave proof) mapped, including test readers? — PASS (U4 AC1 (wp-7) mutation, AC3)
- CHK6: Is G6 (spec-master waves) mapped? — PASS (U5 AC1)
- CHK7: Is the treatment of derived copies at rebase defined? — FAIL (missing) — converted to Open Question 1; answered 2026-11-20, revised in place (Decision 9)
- CHK8: Is it defined how a merge conflict becomes a FAIL the cap counts? — FAIL (missing) — converted to Open Question 2; answered 2026-11-20, revised in place (Decision 9, U7)
- CHK9: Are G7 and G8 (U6, U7) criteria exact? — FAIL (ambiguous) — revised in place: Decision 6 defers those contracts until after U0b, and each must pin exact counts before dispatch; the plan gives the cases each must contain
- CHK10: Is the ledger metric for the prediction defined? — FAIL (missing) — converted to Open Question 3; answered 2026-11-20, revised in place (Decision 10)
- CHK11: Is G9 mapped? — PASS (S0 AC, U8 AC)
- CHK12: Do Decision 2 and the D1 manifest agree that flag files stay agent-keyed? — PASS
- CHK13: Do Decision 3 and U1-U3 agree that adapter ports keep today's behaviour? — PASS
- CHK14: Does any unit change text a test pins in a file it edits? — FAIL (missing) — revised in place: U1 names `tests/self-report-tally.test.sh:34` and C2/D1; U2 and U3 name their must-stay-green suites; each contract repeats the full sweep (Decision 6)
- CHK15: Does any unit add a `source` to a file a test copies alone into a temp dir? — FAIL (missing) — revised in place: Decision 6 now requires the copy sweep per contract
- CHK16: Is U4 AC3 non-vacuous? — PASS (U1 and U3 both edit `hooks/scripts/lib/stop-gate-core.sh`, so a proof that skips overlap prints no such line)
- CHK17: Do Decision 8 and the Units agree that no unit here is wave-eligible? — PASS (U1-U3 share `stop-gate-core.sh`; U4-U8 each depend on an earlier unit)
- CHK18: Does U1 AC2 (`tests/stop-gate.test.sh`) still fail under its own mutation, given unit 262's recorded class host? — PASS (non-targeted regression gate; vacuity is covered by the targeted (sw-n) cases above `failures > 0`)
- CHK19: Does the fail-open path in U1 clear every flag, unlike gate-audit-step3's bounded clear that cleared none? — PASS (U1: unresolved reviewer unit deletes every flag; the contract adds a case for it)
- CHK20 (2026-11-20): Does a shipped ledger command store S0's prediction as text, as Decision 10 requires? — FAIL (missing) — converted to Open Question 1 (current list); answered 2026-11-20 (owner, option a), revised in place (S0, sp-ledger contract)
- CHK21 (2026-11-20): Does each criterion that reads `bin/wave-proof.sh` output read the stream the script writes? — FAIL (missing) — revised in place: sp-proof Objective and U4 put every `proof:` line on stdout; sp-specwaves criterion 2 reads only the exit code; the other contracts read test suites through `2>&1`
- CHK22 (2026-11-20): Can sp-proof criterion 5 and sp-specwaves criterion 3 pass? — FAIL (conflicting) — revised in place: both ran `tests/escalation-retired.test.sh` with no mode, which exits 2 (usage) every time; both now run it in `prose`, `code-hdg` and `code-bin`; measured exit 0, stdout empty at this revision
- CHK23 (2026-11-20): Do the Build precondition and the contracts agree on crsi-followups? — PASS (plan text only; no contract names a crsi-followups unit, none was committed)

Replay source: `docs/audits/unit-outcomes/2026-10-06.jsonl`; one representative unit is cited per hook criterion, as crsi-memory did (its ranges are coarse).

## Prior FAIL screen and marker-notes sweep
- No `sp-` record exists (`ls .claude/reviewed | grep -c '^sp-'` = 0). Of 187 `.fail` records, 34 name `stop-gate`, `reviewer-route-gate`, `pending-review` or `writer-dispatch-stamp` (including 222, codex `block()` loop guard, and 262, the review-join build). U1-U4 are full lane and are not tagged below the Implementer-tier ratchet.
- `bash bin/marker-audit.sh . --notes --surface=...` ran once over eight surfaces (`marker-notes-sweep=779`, `spec=192`). 53 spec notes concern the hook surfaces. Dispositions:
  - gate-audit-step3, lo2-1, lov-5 (join stamps consumed by any reviewer stop; bounded clear cleared zero on fail-open): required input to U1; its contract adds cases for a cross-unit reviewer stop and for the unresolved-unit path.
  - rv-tools (flag rewrite TOCTOU can create a flag): required input to U2; `--unit` must never create a flag, with a case.
  - l2-sg2 (`stop-gate-core.sh:30` stamp comment stale): U3 rewrites that comment.
  - lp-cfx, lp-tidy2 (`persona-config.json` fileHashes change on every regeneration): evidence for Open Question 1.
  - rgo-1 (flags left over across a mode flip): covered by Decision 3 (unit-less flags behave as today).
  - The rest name orchestrator, glossary or adapter prose this plan does not change; not affected.
  This sweep is best-effort: `.claude/reviewed/` is untracked.

## Glossary pass (advisory)
- Lens 1: "wave" at `CONTEXT.md:543` means task-master's turn boundary; Decision 1 gives the new meaning and U8 marks the old one historical.
- Lens 2: "swarm" must not alias agent-teams mode (U8 `_Avoid_`).
- Lens 3: wave, swarm, wave plan, wave proof, join step, release file, append-only registry (Scribe hint).

## PRD mapping (publish deferred)
- Problem Statement: Goal; Solution: Decisions; User Stories: S0, U0a-U8; Implementation Decisions: Constitution check; Testing Decisions: unit AC lines; Out of Scope: agent-teams wave dispatch, auto-approval of waves, conflict resolution by agents; Further Notes: this appendix.
- Not published to the tracker: this spawn writes only under `docs/plans/`.

## Convergence follow-ups (2026-11-20, spike `verdict: revise`)

Clarifications (scorecard unchanged: categories 6 and 7 reopened as Partial, closed below):
- 2026-11-20 Technical constraints & tradeoffs: Q How does a worktree writer start at the dispatch baseline when the harness bases it on `origin/master`? → A (self-resolved): its first command is `git reset --hard <start>`, its second `git rev-parse HEAD` (A1)
- 2026-11-20 Technical constraints & tradeoffs: Q How does a worktree writer run compound criteria the harness refuses? → A (self-resolved, owner to confirm, Open Question 2): `review-precheck.sh <unit> <baseline> --contract <path> --criterion <n>` (A2)
- 2026-11-20 Edge cases / failure handling: Q What replaces the stop-time scope check the worktree hides? → A (self-resolved, owner to confirm, Open Question 3): the reviewer's precheck run from the worktree and the join's base, scope and protected checks (A3, A4)
- 2026-11-20 Technical constraints & tradeoffs: Q Rebase-and-fast-forward or squash at the join? → A (self-resolved): squash-apply each branch's diff without `.claude/`, then one regeneration (A4)

Incumbent baseline (finding id, finding, revised criterion, prior criterion):

| Id | Finding | Revised criterion | Prior criterion |
|----|---------|-------------------|-----------------|
| F1 | worktree based on `origin/master` | sp-join C1 (wj-3 base); sp-wave C1 `git reset --hard <start>` | none (U6/U7 uncontracted) |
| F2 | path gates blind to worktree writes | sp-join C1 (wj-4 scope, wj-5 protected); sp-docs C3 `blind to worktree writes` | U0b `scope_gate_log` |
| F3 | no `.claude/reviewed` or `bookkeeping` in the worktree | sp-wave C1 `Worktree: <path>`; sp-wave C2 `from the unit's worktree` | U0b `reviewed_visible_in_worktree` |
| F4 | compound Bash refused in a worktree | sp-wave C1 `--criterion <n>` | none |

Evidence: `writer-scope-gate.sh` replayed with `CLAUDE_PROJECT_DIR` set to the main clone on the probe transcript (`agent-ae3d43b8da3ecfa88.jsonl`): exit 0, `scope-gate.log` unchanged at 11 lines. `harness-integrity-gate.sh:87,155` and `protected-paths-core.sh:25` strip the main project dir only. The probe worktree, after its stop, still has no `.claude/bookkeeping`, so no hook ran with the worktree as project dir.

Lanes (`unit-size.sh --contract`, scratch `CLAUDE_PROJECT_DIR`): sp-join full (files=5, sensitive); sp-wave full (files=3, sensitive); sp-docs medium (files=5, contract). Bytes: 3072, 2983, 3061.

Marker-notes sweep (surfaces `agents/orchestrator.md`, `templates/persona-protocol.md`, `bin/wave-join.sh`, `CONTEXT.md`, `docs/adr`): no `NOTE[spec]`; untagged notes only on long-dispatched units. Dispositions: 125/137 (unconditional optional-persona names) → sp-wave says reviewer and scribe "(if present)", unbackticked; 189 (`git worktree remove --force` on a re-read path) → sp-join removes without `--force`, branches kept; 194 (ADR back-pointer gap) → sp-docs C4 requires the pointer in both ADR-0044 and ADR-0037; the rest are not affected.

Self-check:
- CHK24: Do U6 item 4 and sp-wave C1 agree on the reset and runner literals? — PASS (each literal of C1 is in U6 once)
- CHK25: Do A5, the Dispatch order and each `## Depends on` agree? — PASS (sp-join after sp-specwaves, sp-wave after sp-join, sp-docs after sp-wave)
- CHK26: Does criterion C1 of sp-wave still fail under its own `mutation:` line, given gh310's recorded class vacuous? — PASS
- CHK27: Does criterion C2 of sp-wave still fail under its own `mutation:` line, given gh348-3's recorded class vacuous? — FAIL (missing) — revised in place
- CHK28: Does criterion C3 of sp-join still fail under its own `mutation:` line, given gh413's recorded class host? — FAIL (missing) — revised in place
- CHK29: Do criteria C1 and C3 of sp-docs still fail under their own `mutation:` lines, given human-review-cleanup-1's recorded class host? — FAIL (missing, C1) — revised in place
- CHK30: Is it decided whether running criteria through precheck in a worktree is sanctioned? — FAIL (missing) — converted to Open Question 2
- CHK31: Is it decided that blind path gates are acceptable for waves? — FAIL (missing) — converted to Open Question 3
- CHK32: Are the plan and every contract within the size caps? — PASS (`bash tests/plan-size-cap.test.sh` exit 0)
