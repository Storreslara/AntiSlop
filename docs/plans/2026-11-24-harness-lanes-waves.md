# Harness: small lane by default, waves by default (harness-lanes-waves)

Status: proposed 2026-11-24, awaiting owner answers to Open Questions 1-3. Contracts follow the recommended
defaults. A different answer changes the units named in that question.

## Goal

Owner directive (RULING 2026-11-24T17:31:41Z, `.claude/orchestrator-rulings.log`):
- G1. A unit stays in the small lane, with no reviewer, unless a check fails or escalates, a pending-review flag stands, or a prior FAIL record exists. The orchestrator does not lift a unit on its own judgment (hl-lift).
- G2. Small units can run in parallel waves (hl-wave-small).
- G3. spec-master plans wave-friendly by default: disjoint files, a join unit for release and shared files, and a split when the proof fails (hl-spec-waves).
- G4. No second reviewer-skip switch next to `reviewGating` (Decision 1).

Evidence:
- 6 RULINGs record a lift of a unit that measured small, each on the orchestrator's own judgment: sp-proofbreadth, v2-oneline,
  v2-statusline-tests, v2-hook-tests, cg-consume and cg-consume-harden. Four more units were lifted with no RULING at all
  (cg-writer, cg-doc-status, cg-honest-docs and cg-newest-wins; their `.claude/bookkeeping/<unit>.lane` reads `reason=at-least`).
  That makes 9 recent lifts, none of them on a failed check.
- `bin/wave-proof.sh:73` fails `lane` unless 2 or more units of a wave are medium or full. So a wave of small units is always refused, and G1 and G2 cannot both hold today.
- The context-guard waves were serial for these reasons: `release-file CHANGELOG.md`, `lane`, write-overlap on `context-guard/CHANGELOG.md` (a release file the proof does not know as one) and on `consume-handoff.sh`, and an order dependency.

## Decisions

1. **No new reviewer-skip switch.** `reviewGating.mode: off` already makes every verdict advisory. The lane already decides which units get a reviewer. A config key that skips the reviewer for more units would be a second spelling of the same choice. The file cap is a separate question (Open Question 3).
2. **A lift names a reason, enforced by the script (hl-lift).** `unit-size.sh --at-least` requires `--because <reason>` from a closed set: `check-fail`, `check-escalate`, `no-check` (no `check:` line), `pending-flag`, `join-conflict` and `owner` (the owner asked). The recorded line ends ` because=<reason>`. A prior `.fail` record needs no lift, because it already measures `full` (`bin/unit-size.sh:115`). Prose alone did not stop the 9 lifts, so the script refuses a lift that has no reason. `owner` is the owner's own way in.
3. **Small units may form a wave (Open Question 1, default A; hl-wave-small).** The `lane` rule has no recorded reason: the swarm-parallel plan, its appendix and ADR-0048 state the rule but not why. In a wave, a small unit gets `unit-bookkeeping.sh check` run from its worktree, with `CLAUDE_PROJECT_DIR` set to the main repo, instead of the reviewer. A `join:` line for a small unit lifts it `--because join-conflict`, so its FAIL still reaches the reviewer and the ladder.
4. **Nested release files.** Any entry ending `/CHANGELOG.md` or `/.claude-plugin/plugin.json` is a release file, so a plugin subdirectory like `context-guard/` gets join-unit ownership rather than a write-overlap.
5. **Wave-friendly planning prose (hl-spec-waves).** The new spec-master text is given verbatim in that unit's contract and is pinned by a new test.
6. **This plan is serial: the proof says so, and splitting cannot fix it.** I ran the proof on all three pairs:
   - hl-lift with hl-spec-waves fails `test-read` on 9 tests. Pin tests such as `prompt-diet-pins`, `scope-libs`, `cli-backfill` and `unit-size` read both `agents/orchestrator.md` and `agents/spec-master.md`.
   - The two pairs that include hl-wave-small fail `lane`, the rule hl-wave-small removes.
   - Every pair overlaps on `CHANGELOG.md`.

   Relaxing `test-read` for omnibus pin tests is out of scope (assumption A1). The units run in order hl-wave-small, then hl-lift, then hl-spec-waves.
7. **No join unit.** Serial units each add their own `[Unreleased]` bullet, regenerate the `.claude/` copies and commit them, as serial units do today. A join unit exists only after a wave.
8. **Prior FAIL history on the touched scripts.** st-u4 (`bin/unit-size.sh`) has 3 FAIL blocks and sp-proofbreadth (`bin/wave-proof.sh`) has 1. The defects were path judging and test-read matching, and neither unit's `.fail` record names hl-*.
   - hl-lift measures `full` (it touches the sensitive `agents/orchestrator.md`), so it keeps the reviewer.
   - hl-wave-small measures `small` (3 files). Under Decision 2 it gets only the check, unless the owner lifts it `--because owner` (Open Question 2).
   - Neither unit should be tagged below the Implementer-tier ratchet.
9. **The directive has a recorded cost.** 2 of the 9 lifted units had reviewer FAILs on defects the precheck had passed:
   - cg-writer: nested `serial()` deadlock.
   - cg-honest-docs: manifest falsely says `/cg-handoff` clears.

   Under Decision 2 both would have closed on `check: pass`. Open Question 2 offers a plan-time floor that the owner approves.
10. **Assumptions.**
    - A1: `test-read` is unchanged.
    - A2: the check works from a worktree with no code change. hl-wave-small stops blocked if that is false.
    - A3: agent-teams mode is unchanged: every unit there keeps its reviewer.

## Units

| # | Unit | Lane (measured) | Affected files (source; `.claude/` copies regenerated) | Contract |
|---|------|-----------------|--------------------------------------------------------|----------|
| 1 | hl-wave-small | small (3) | `bin/wave-proof.sh`, `tests/wave-proof.test.sh`, `CHANGELOG.md` | [hl-wave-small](harness-lanes-waves/contracts/hl-wave-small.md) |
| 2 | hl-lift | full (5, sensitive) | `bin/unit-size.sh`, `tests/unit-size.test.sh`, `agents/orchestrator.md`, `docs/orchestrator-rationale.md`, `CHANGELOG.md` | [hl-lift](harness-lanes-waves/contracts/hl-lift.md) |
| 3 | hl-spec-waves | full (4, sensitive) | `agents/spec-master.md`, `tests/spec-waves-prose.test.sh`, `tests/validate.sh`, `CHANGELOG.md` | [hl-spec-waves](harness-lanes-waves/contracts/hl-spec-waves.md) |

Acceptance criteria live in each contract. Each contract ends with `bash tests/validate.sh` at `FAIL=0`. Lanes were
measured with `unit-size.sh --contract` under a scratch `CLAUDE_PROJECT_DIR`.

If the answers differ from the defaults:
- Open Question 1 = B: hl-wave-small keeps only the release-file change, and hl-lift drops its wave-dispatch prose.
- Open Question 2 = B: hl-lift adds a `Lane floor:` contract line that `unit-size.sh` reads, and hl-spec-waves adds one sentence telling spec-master when to set it.
- Open Question 3 = B or C: hl-lift adds the cap. Option B also adds `templates/persona-config.schema.json`.

## Waves

Serial; see Decision 6. Proof lines (2026-11-24, current `.claude/bin/wave-proof.sh`):
- hl-wave-small + hl-lift: `fail release-file` (both), `fail lane`, `fail write-overlap ... CHANGELOG.md`, `fail order hl-wave-small->hl-lift`.
- hl-lift + hl-spec-waves: `fail release-file` (both), `fail write-overlap ... CHANGELOG.md`, `fail test-read` on 9 tests.
- hl-wave-small + hl-spec-waves: `fail release-file` (both), `fail lane`, `fail write-overlap ... CHANGELOG.md`, `fail test-read ... tests/wave-proof.test.sh`.
- W1: hl-wave-small. W2: hl-lift. W3: hl-spec-waves.

## Open Questions

1. **May small units form a wave?** Today `proof: fail lane` refuses any wave with fewer than 2 medium or full units.
   - (A, recommended) Drop the rule (Decision 3). Small units in a wave each get the check from their worktree, and a join conflict lifts the unit to the reviewer.
   - (B) Keep it. Only medium and full units form waves, and small units run one at a time. They are cheap, but then G1 and G2 pull against each other.
2. **Which lift reasons are allowed?**
   - (A, recommended: the directive as given) Only the six in Decision 2.
   - (B) A plus a plan-time floor. spec-master may write `Lane floor: medium — <reason>` in a contract, and the owner approves it with the plan. This keeps the reviewer on units like cg-writer and cg-honest-docs (Decision 9) without orchestrator judgment.
   - Either way: should hl-wave-small itself get `--because owner`, given the FAIL history on its script (Decision 8)? Default: no.
3. **The small-lane file cap.** Only 3 context-guard units had 5 or 6 files (cg-button, cg-command-name and cg-handoff-doc). The cap did not cause the lifts.
   - (A, recommended) Keep 4, with no config key.
   - (B) A `unitLanes.smallMaxFiles` key in `.claude/persona-config.json`, default 4. This touches the schema and `bin/unit-size.sh`.
   - (C) Raise it to 6. cg-handoff-doc, at 5 files, failed twice under the reviewer.

## Scribe update hint

Knowledge proposals for `CONTEXT.md`, not written (`knowledgeWrites` is not `apply`):
- Amend **unit lane**: the orchestrator moves a unit heavier only with a named lift reason.
- Amend **wave**: small units may be in a wave.
- Amend **wave proof**: the `lane` kind is gone.
- Amend **release file**: nested `*/CHANGELOG.md` and `*/.claude-plugin/plugin.json` count.
- New term **lift reason**: the closed set in Decision 2.

ADR: Decision 2 does not clearly pass the "hard to reverse" test, so there is no ADR draft. The scribe may add an amendment note to ADR-0045.

Advisory terminology check (prose mode):
- "reviewer-skipping" in the request is not a glossary term. The canonical wording is the small lane skipping the reviewer.
- "join unit" fits the **join step** entry.
- "lift" matches ADR-0045's usage.
