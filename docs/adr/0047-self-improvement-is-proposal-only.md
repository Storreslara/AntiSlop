# ADR 0047: Self-improvement is proposal-only; the optimizer is a tool-less persona

Date: 2026-11-19
Status: Accepted
Related: ADR-0038, ADR-0044

## Context

The improvement ledger (plan `docs/plans/2026-11-19-crsi-memory.md`) reads outcome signals from this project's own runs and drafts persona-system edits from them. Those edits change the reviewer, the gates and the protocol that govern every later unit, so a wrong edit does not stay local. The plan had to decide who may put a drafted edit on disk, and whether a person must do it.

## Decision

1. The improvement optimizer is a persona, `agents/improvement-optimizer.md`, with `tools: Read, Grep, Glob`, `model: sonnet` and no `memory:` field. It returns its proposals as text.
2. Nothing applies an edit. `bin/improvement-ledger.js` stores each proposal as a patch under `.claude/improvement-ledger/proposals/` and calls `git apply` only with `--check`. An owner's `decide ... approve` records a decision, and the owner applies the patch by hand.
3. The persona is opt-in. A bare `--yes` install skips it, and a project gets it only by naming it or answering yes at its own prompt.

## Alternatives considered

- **A skill instead of a persona.** Rejected. A skill runs with its invoker's tools, so its file cannot show that it never writes. A persona's `tools:` line can be checked by the test suite (plan criterion il-25).
- **A persona with Write and Edit, plus a review step after the write.** Rejected. The plan adds no gate, so the edit must not reach disk before the owner decides.
- **Auto-apply when the held-out check passes.** Rejected. The held-out replay covers only the surfaces listed in plan D6, so a passing check does not show that an edit is safe, and reversing a bad automatic edit costs more than a manual apply.

## Why it passes the three tests

- Hard to reverse: an edit to the reviewer, gates or protocol changes what every later unit is held to. The ledger's decision record is then the only trace of why.
- Surprising without context: the optimizer reads the whole digest yet cannot write one line, and an approved diff is still applied by a person.
- A real trade-off: each proposal costs the owner a manual apply. The alternatives trade that cost for unreviewed edits to the enforcement layer.

## Consequences

- An approved edit waits for a human to apply it. The ledger records the decision and its reason, and the next `rescore` detects the applied state with `git apply --check -R`.
- The no-write property comes from the file's `tools:` line and the absent `memory:` field, not from the model. `memory:` must stay absent because memory auto-grants Write and Edit (plan criterion il-25 pins both).
- `Read` is not sandboxed. The persona can read any file the session can; the ledger itself holds only counts, rates and the owner's reasons (plan D4).
- The plugin loader may list `antislop:improvement-optimizer` in every project regardless of the project install. The owner accepted this. Opt-in governs the project install only.
- Loosening a tighten-only surface needs `improvementLedger.openSurfaces`. The optimizer declares each edit's direction; the ledger does not prove it (plan D7).
