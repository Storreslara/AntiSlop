# swarm-parallel: findings and question rounds

Date: 2026-11-19. Research note behind `docs/plans/2026-11-19-swarm-parallel.md`. Each finding names a
sequential rule, the reason it exists, and whether that reason still holds when units run in parallel.
Explorer answers were grep-derived, not graph-derived.

## Findings

**F1. The review flag is global.** `hooks/scripts/lib/reviewer-route-gate-core.sh:33-48` globs
`.pending-review.*` and refuses any gated dispatch while one exists. The flag is keyed by the writer's
agent id, not the unit (`hooks/scripts/lib/stop-gate-core.sh:123`; `hooks/scripts/lib/state-access.sh:115-127`).
A reviewer's stop deletes every flag, whatever unit it reviewed (`stop-gate-core.sh:17-18,44-48`). Rule:
`.claude/agents/orchestrator.md:467`; glossary **unit-exclusivity axis** (`CONTEXT.md:245`). Reason: the
"done = reviewer PASS" backstop. It still holds per unit; the all-or-nothing mechanism does not.

**F2. The per-unit join was built, then retired.** ADR-0016 (`docs/adr/0016-per-unit-review-join.md:37-66`)
added `.review-join.<unit>` stamps for a concurrency defect (issue #226); its residual gap is that concurrent
reviews cross-satisfy (`:89-91`). ADR-0044 retired them because "the protocol already allows one unit
mid-review" (`docs/adr/0044-retire-escalation-and-bash-scans.md:21`). Nothing writes or reads the stamp now;
only `bin/cli.js:164` and test assertions of absence remain. ADR-0016 `:25-27` records why keying by agent id
is wrong: stop time carries no unit id, so the unit must be bound at dispatch time.

**F3. The writer-dispatch stamp is one global file.** Touched at `hooks/scripts/dispatch-hygiene.sh:181`,
compared at `stop-gate-core.sh:98-103` against every unit's markers. Reason: catch a writer forging a verdict.
In a wave, reviewer A's `A.pass` makes writer B's stop trip falsely.

**F4. The reviewer's checks assume one unit in the tree.** The whole-tree `git diff --quiet HEAD` check is
"safe ... because the protocol guarantees only one unit is ever mid-review" (`docs/adr/0037-agent-memory-excluded-from-clean-tree-precondition.md:15-26`;
`agents/reviewer.md:195-205`). `blast-radius.sh <baseline>` and the marker's `commit:` read `baseline..HEAD`,
which would mix sibling commits in one shared tree. Per-unit worktrees restore both reasons.

**F5. Scope checks are already per dispatch.** `hooks/scripts/writer-scope-gate.sh:2-10` takes changed paths
from the writer's own transcript and checks them against `## Affected files` (`hooks/scripts/lib/unit-scope.sh:20-40`),
against the HEAD recorded per `tool_use_id` (`dispatch-hygiene.sh:26-31,155`). `unit-size.sh` writes
`.claude/bookkeeping/<unit>.scope` (`.claude/bin/unit-size.sh:4-5,27-28`). Worktree gap: `dispatch-hygiene.sh:149`
records the main clone's HEAD; `writer-scope-gate.sh` reads that log through `CLAUDE_PROJECT_DIR` (`:134`) but
runs git in the hook's cwd (`:58,127-141,181,235-262`). `.claude/reviewed/`, `.claude/bookkeeping/` and the
flags are gitignored per-clone state (`.gitignore:16,20,40`). Unmeasured; hence the spike.

**F6. Shared files.** Across crsi-memory's 10 contracts, 10 list `CHANGELOG.md` and `.claude/persona-config.json`,
8 list `bin/improvement-ledger.js` and its shipped copy, 2 list `tests/validate.sh`, 2 list `bin/cli.js`. Strict
disjointness gives a width near 1. Constitution P3 stamps per release (`.claude/constitution.md:18-26`), so
release files can move to a join step.

**F7. Hidden test coupling.** il-ledger moved `CLASSES`; `tests/fail-record-refutation.test.sh` case (d) read
the old place and was in no `## Affected files` list. It cost fix commit 65efa47b and amendments 3a493420 and
c8b9f28f (`docs/plans/crsi-memory/appendix.md:63-64`, CHK20-21).

**F8. Mid-unit contract amendments.** All 10 crsi contracts carried uncommitted edits at the start of this
session. An amendment can break a disjointness proof made at fan-out.

**F9. The scribe already runs at a join** (`.claude/agents/orchestrator.md:25-33`). `knowledgeWrites` is
`apply` (`.claude/persona-config.json:128`).

**F10. Agent-teams parallelism is prose only.** "5–6 tasks at a time. Don't let two teammates edit the same
files" (`commands/start-feature-team.md:78-80`). `hooks/scripts/task-gate.sh` is per task-id.

**F11. The FAIL cap and ladder are per unit** (`.claude/agents/orchestrator.md:121-126,135`).

**F12. Cost.** Reviewer about $1.08 and 88 s per dispatch (N20); explorer $0.60 (N21); over-delegation is the
most reported multi-agent failure (N6). A swarm saves wall time, not tokens.

**F13. Prior art.** `docs/plans/2026-08-25-streamlining-rollout-sequencing.md` ran waves W0-W10 with
file-ownership locks, in order. task-master once ended a turn "at wave end" (`CONTEXT.md:543`).

**F14. Overlap with crsi-memory.** Shared surfaces: `agents/reviewer.md`, `bin/cli.js`, `tests/validate.sh`,
`CHANGELOG.md`. crsi-memory says "No gate changes"; this plan is mostly gate changes, mirrored in
`adapters/codex` and `adapters/cursor` (generated from `hooks/scripts/lib/*-core.sh` by
`node bin/cli.js --update --force-render`, `bin/cli.js:678-687`). 15 test files reference the flags.

**F15. The stop gate can already resolve a writer's unit.** `hooks/scripts/stop-gate.sh:33-50` finds the
writer's `dispatch-lane.log` record by `toolUseId` and prompt hash; that record carries `unit=`
(`dispatch-hygiene.sh:157-171`). Reviewer dispatches are not recorded there.

**F16. Tests that pin the semantics.** `tests/state-access-constraints.test.sh:73-80` (C2: a reviewer stop
clears every flag), `tests/state-distinctions-manifest.test.sh:25` (D1: flags are agent-keyed),
`tests/self-report-tally.test.sh:34` ("no structured unit-id field").

## Question rounds (2026-11-19)

Round 1 and round 2 were relayed by the orchestrator. The owner chose the recommended option on all eight:
- Q1 workspace: one worktree and branch per unit; one merge step rebases passed branches in plan order; a
  rebase conflict means the proof failed and the unit returns to its writer as a FAIL.
- Q2 review: a flag per unit, bound at dispatch; the route gate blocks only a second dispatch of the same
  unit; a reviewer's stop clears only its unit's flag; the writer stamp is per unit; cap and ladder per unit;
  an exhausted or parked unit does not stop siblings that do not depend on it.
- Q3 independence: write sets disjoint; test-read relation disjoint; no ordering edge. Release files go to the
  join; registries go to the join or per-unit anchors; a module shared by units means different waves; the
  proof re-runs on a mid-wave amendment.
- Q4 approval: wave plan shown before fan-out, approved or edited in one question; width at most 3; refuse
  when fewer than 2 medium-or-heavier units, a failed or unmeasurable proof, or review gating off.
- Q5 scribe: one at the join.
- Q6 crsi-memory: spec now, build after crsi-memory lands; gate changes logged in the ledger with a prediction
  first (wall time down, tokens at most 1.2x sequential).
- Q7 mode: subagent-orchestrator only; agent-teams gets the shared gate fixes.
- Q8 spike: yes, read-only, first.

## Question round 3 (2026-11-20)

Relayed by the orchestrator (AskUserQuestion; `.claude/orchestrator-rulings.log`, unit=swarm-parallel item7). The owner
chose the recommended option on all five:
- Q1 derived copies at rebase: the join step regenerates the `.claude/` shipped copies and the
  `.claude/persona-config.json` file hashes with the update command after merging; they never count as a proof failure
  or a rebase conflict (Decision 9).
- Q2 rebase conflict: the orchestrator sends the conflicted unit to the reviewer with the conflict line; the reviewer
  returns the FAIL; only the reviewer writes FAIL records (Decision 9, U7).
- Q3 S0 metric: the prediction (wall time down, tokens at most 1.2x sequential) is stored as text; the outcome is
  measured with the A/B harness ratios `R_wall` and `R_tokens`; no ledger data-shape change (Decision 10).
- Q4 test-read: a test reads a file when it holds the file's full path or its basename, as written (U4, sp-proof).
- Q5 streams: `bin/wave-proof.sh` prints its verdict line on stdout, because `review-precheck.sh` discards stderr
  (`bin/review-precheck.sh:102`); every swarm contract's criteria read the stream the script writes (Decision 6).

**F17. Ledger CLI and S0 (2026-11-20).** No shipped command stores a free-text prediction without a patch: `propose`
needs a patch passing `git apply --check`, takes only `fail_rate`, `cap_hit_rate`, `refuted_rate` or `escaped_rate`, and
refuses `hooks/` targets as closed (`bin/improvement-ledger.js:283-286,308,335-348`); `open-problem` stores a name of at
most 200 bytes. The ledger file is gitignored (`.gitignore:41`). Open Question 1 in the plan.

**F18. A contract criterion that could never pass (2026-11-20).** `tests/escalation-retired.test.sh` takes a mode
(`prose|code-hdg|code-bin`) and exits 2 without one; sp-proof criterion 5 and sp-specwaves criterion 3 called it bare.
Both now run the three modes.

Round 3 follow-up (2026-11-20): on Open Question 1 the owner chose option (a): S0 runs `open-problem` with the
prediction text as the problem name; no ledger code change; Decision 10 stays the lasting record (contract `sp-ledger`).
