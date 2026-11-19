# crsi-memory: open questions (grilling round 1, paper-informed)

Status: questions only. No spec, no units, no contracts until the owner answers.
Date: 2026-11-19. Inputs: `synthesis.md` (non-authoritative), `paper-notes.md` (full read), `optimizer-edit-catalog.md`.
Original Q6 (read the rest of the paper) is resolved: read in full on 2026-11-19.

## Facts checked against the tree
- The brief's counts are correct: 186 `.fail`, 791 `.pass`, 1 overturned, a 212-line rulings log. `.claude/reviewed/` is gitignored.
- ADR-0038: `off` writes no marker of any kind. Fresh installs ship `off`. This repo runs `enforce` (it has no key).
- Loop A is outside the plugin and stale. `persona-improver` lives only in `~/claude_trace`, still targets `~/seb_claude_setup` (which no longer exists), has no ledger at `~/otel/improvements.duckdb`, and its last patches are dated 2026-07-12.
- The brief missed `scripts/unit-outcomes.js`, a deterministic, redacted per-unit export (356 units, with fail classes, tiers and contract scores, and no defect text).
- Constitution MUST: P1 verify, P2 scripts over LLM re-derivation, P3 version stamps, P5 validate.sh.

## Terminology (advisory)
- CONTEXT.md **Harness** means Claude Code the product, but the paper's "harness" means our personas, hooks and skills. The spec will say **persona-system edit**.
- "Universal memory" / SIM is a new term, close to **agent-memory index**. Proposed term for scribe: **improvement ledger**.

## Questions (round 1 = Q1-Q4, round 2 = Q5-Q7)
These are the same as the handback message; see it for options and defaults.
1. Where the optimizer lives
2. Observed outcome
3. Surfaces open to proposals
4. Edit target
5. Privacy boundary
6. Gate scope
7. Trigger

## Assumption (self-resolved, owner may override)
Rejected and amended proposals are recorded with the owner's reason. The paper records only selected edits; this goes beyond it, to serve the owner-input goal.
