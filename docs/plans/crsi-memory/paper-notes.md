# arXiv 2611.18856v1, full read (2026-11-19)

All 35 pages read as extracted text. These notes are paper claims, with page and section. Our inference is kept in `optimizer-edit-catalog.md`.

## Mechanism
- The proposer drafts k=5 candidates per round. The selector screens them, weighing "performance, complexity, domain specificity, and regression risk" (§3.1). N=10 rounds.
- A SIM entry is a root cause plus ordered attempts. Each attempt holds the edit and rationale, the tasks it is predicted to fix (recorded before evaluation), what it actually fixed and missed, passed/total, and provenance (domain, benchmark, policy, round) (§3.2, App. D.3).
- Only the selected candidate is recorded. Rejected candidates are not. Accepted edits that fixed nothing stay in the record (P8: 0 of 4 predictions realised).
- The proposer decides matching itself, with no similarity model. Identical root-cause text is merged deterministically, and aliases keep the merged ids (App. D.1).
- The whole SIM goes into the proposer's system prompt, with no retrieval or truncation (§3.2).
- Prompt rules (App. D.2) include: check the domain and model behind each entry, revisit a tested direction only on new evidence, and weight evidence less when both benchmark and model change.

## Evidence
- Full SIM beats harness-only continuation in all 6 cross-dataset settings (+2.43 to +4.35) and all 4 cross-model domains (+3.60 to +11.33). These are single runs per condition (§4.2, §4.3.1, Limitations).
- Problem-only memory (root causes without edits or outcomes) is mixed: -1.82 to +2.40 against no memory. The outcome history is what carries the gain (§4.2, App. E.4.1).
- Generation chain: CRSI beats fresh RSI on 2 of 3 later Gemini generations, and is 0.8 lower on the strongest one, "4 Argon" (Table 1).
- Replicated only in coding: 9 of 10 pairs, +2.36 mean, p=0.003 (Table 3).
- Proposer/selector ablation: Opus in place of Gemini Flash gains only +1.06 (AHE) and +0.05 (Terminus-2) held-out (App. E.4.2, Table 7). A cheap optimizer model is nearly as good.
- Cost: about 4 h per coding round, 1.7 h of it evaluation. Token use is not reported and not matched across methods (App. C.1).

## What kinds of edits the optimizer made (App. F)
- Tool transport and parsing: command chunking, JSON quote repair, keeping stdout after timeouts.
- **Completion gates.** The optimizer *built* gates: an execution interlock that refuses a completion claim without execution evidence, grown from 137 to 437 lines. It is **bounded** ("never lock out a done task", at most 3 rejections). In the workspace domain it is **graded**: an advisory notice, then a mandatory instruction at 75% of the budget, then a conditional block, each firing once.
- A blocking attempt (P8, round 4) failed its predictions and was later softened to a warning. The record kept the failed block (F.2, F.6).
- Without SIM, the same run edited the inherited gate 4 times, twice to repair completion deadlocks, and credited the gate to its own round 1 (F.3). This is drift on the optimizer side: lost rationale leads to churn.
- Without SIM, the engineering run reverted the inherited prompt guidelines in round 1. With SIM, they were kept and extended (F.5.4).
- Context budgets and truncation constants, retrieval top-k, and intervention thresholds (step ratios 0.75/0.8, a 600 s wall clock) were re-tuned per model. Table 8 lists "calibrations to one model's failure rate" as setting-dependent. Thresholds do not transfer; interfaces do (F.5.4).

## Risks the paper names
- "A self-modifying harness could satisfy an evaluator without solving the intended task." The mitigation is held-out feedback kept away from the optimizer (Ethics).
- Only evolve-set feedback may drive proposals, selection, SIM updates or stopping (§3.1).

## Not covered
Human approval, token cost, runtime drift, multi-agent handoffs, removing gates, field (non-benchmark) outcomes, cross-project or cross-user memory.
