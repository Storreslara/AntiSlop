# What the optimizer could edit, and how it could improve interaction

Inference for the owner's questions (a) and (b). Paper claims are cited to `paper-notes.md` as [P §x]. Everything else is our inference from this repo. Nothing here self-applies: each row is a *proposal surface*, and every proposal still needs the owner's approval.

"Auto-propose" means the optimizer may draft a proposal of this kind on its own initiative. "Owner opt-in" means it may draft one only for a surface the owner has explicitly opened.

## Seed signal the brief missed
`scripts/unit-outcomes.js` already exports one redacted JSON line per unit (`docs/audits/unit-outcomes/2026-10-06.jsonl`, 356 units). It holds `fail_classes` (mirror, version, vacuous, spec-gap, scope, host, unverified), `attempts`, `cap_hit`, `implementer_tiers`, `reviewer_tiers`, `contract_score`/`_v2` and timestamps, and it carries **no defect or prompt text**. It is a deterministic collector (constitution P2), and its redaction rule is a ready-made boundary for cross-project export.

## Goodhart rule (applies to every row)
[P Ethics] warns about a harness that satisfies the evaluator without solving the task. Here, the evaluator *is* our gates and reviewer. An edit that weakens the reviewer, raises the small-lane threshold or loosens a precheck will lower the FAIL rate and look like a win. So any proposal on a surface that produces the outcome signal (reviewer, precheck, lanes, gates) needs a held-out check it cannot move. Candidates are Loop B replay with the holdout test, and "escaped defects": later FAILs or fix commits on files of a unit that PASSed, plus overturned FAILs.

## (a) Edit surfaces

| # | Surface | Signal that would justify an edit | Risk | Auto-propose? |
|---|---|---|---|---|
| 1 | Persona prompts (`agents/*.md`) | A `fail_class` recurring on units written by one persona; repeated lessons in that persona's agent-memory | Low-medium. Shipped `.claude/agents` copies must stay in sync. Byte budget | Yes |
| 2 | Shared protocol block (`templates/persona-protocol.md`, inlined per persona) | The same failure class across 2 or more personas; the same lesson in several personas' memories | High blast radius. Token cost on *every* dispatch | Yes, flagged high-blast; needs Loop B replay |
| 3 | Dispatch contract shape and `contract-score` rubric | `contract_score` against `attempts`/`cap_hit` (both already in unit-outcomes); INSUFFICIENT-CONTEXT verdicts | Medium. Changes what spec-master writes | Yes |
| 4 | `unit-size.sh` lanes (small is 4 files or fewer and skips the reviewer) | Small-lane units with later escaped defects (tighten); medium units that PASS first time with zero findings (loosen) | **Loosening removes review from units, so it is a gate change.** Goodhart-prone | Tighten: yes. Loosen: owner opt-in |
| 5 | Tier ladder, `defaultImplementerModel` (haiku), Contract-score guard | FAIL rate and `cap_hit` by start tier; observed tiers | Cost against quality. [P F.5.4]: thresholds are model-specific and need re-checking whenever the model changes | Yes, with replay; must name the model it was calibrated on |
| 6 | Reviewer precheck and `reviewer-tier.sh` (sonnet/opus) | Overturned FAILs; `refutation:` counts (refuted means the reviewer over-flagged); sonnet-reviewed units with escaped defects | **Highest Goodhart risk**: the reviewer produces the signal | Tighten: yes. Loosen: owner opt-in, held-out check required |
| 7 | persona-config defaults (`dispatchHygiene.maxPromptBytes` 30000, `maxInlineBlockLines` 80, mode defaults) | `dispatch-audit.log` warnings; blocked or oversized prompts | Defaults reach every fresh install. Mode flips are gate changes | Numeric budgets: yes. Mode flips: owner opt-in |
| 8 | Protection hooks (`protected-paths`, `harness-integrity-gate`, `reviewed-path-gate`, decision gate) | False-positive refusals in `wip-audit.log` and rulings; known cases are in agent-memory (decision-gate blocks approve marker, reviewed-path asymmetry) | Highest. These protect the user | Precision fixes that keep the protection: yes. Disarming: never proposed unless the owner opens it |
| 9 | Process gates (`stop-gate`, `reviewer-route-gate`, `task-gate`) | Deadlock or retry loops; time to clear a flag | High | Owner opt-in. Shape: bounded and graded, not removal (see below) |
| 10 | Skills (`coding-discipline`, `grilling`, ...) | A defect class that a skill's own rule names | Low | Yes |
| 11 | Agent-memory to canonical text | The same lesson written in N memories or re-learned | Low. Moves cost out of every session's `MEMORY.md` | Yes |

**Gate evidence from the paper, for the owner's "fewer hard gates" goal.** The paper does not remove gates. Its optimizer *adds* completion gates, bounds them so they cannot lock out finished work, grades them (notice, then mandatory, then block, each firing once), and softens a block to a warning once its predictions fail [P F.2, F.5.3]. The data-backed route to a freer team is therefore: give each gate a memory entry (its rationale, predicted catch, observed catches and false positives), then propose one gate at a time for conversion from hard to bounded or graded, each with a prediction. That is a different decision from removal.

## (b) Interaction

- **Handoffs.** Signals: INSUFFICIENT-CONTEXT verdicts, lead-programmer reports of missing `## Pre-resolved context`, re-spawned explorers, the "doubted claim" lines. Proposals target the contract template and the pre-resolved context that the orchestrator assembles. [P F.5.4] finds stable interfaces transfer and thresholds do not, so keep the five-field contract fixed and tune what fills it.
- **Drift.** The paper covers *optimizer* drift (lost rationale leads to gate churn and reverted guidance [P F.3, F.5.4]), not runtime drift. The matching risk here is a later persona-system edit silently undoing an earlier fix. Mitigation: before proposing, the optimizer re-scores every applied edit after each plugin version change (the analogue of the paper's model or benchmark change [P D.2]), and any proposal touching a file must cite the existing entries for that file. Runtime drift is still caught only by the gates and the reviewer.
- **User steering.** The owner can open a problem entry directly ("I keep correcting X"), and the optimizer must predict and then measure against it. Rejections and amendments are recorded with a reason. The paper records only selected edits, so recording rejections goes beyond the paper; it is our inference that it helps. A per-problem view shows what was tried, predicted and observed, which gives the owner leverage over the persona system. Influence over *what gets built* is still spec-master's job.
- **More with less.** A cheap optimizer model loses little [P E.4.2], so default the optimizer to sonnet. Keep the ledger out of runtime context. Cap what the optimizer reads (the paper reads it all, at a cost it does not report). Use a deterministic collector (P2). Expect small or no gains on the strongest models [P Table 1].
