# CRSI memory for Antislop: synthesis brief

Input for spec-master; nothing here is implemented.
Paper: arXiv 2611.18856v1 (Yu et al.). Paper claims are as reported by the researcher, who read about the first half; the rest is unread.

## 1. What the paper supports and what it does not

**Reported evidence**
- CRSI continues an offline harness optimizer (prompts, tools, scaffolding) across compatible benchmarks or policy models. It is not an agent-interaction protocol.
- Self-Improvement Memory (SIM) belongs to the optimizer and groups edits by recurring harness problem and records rationale, predicted outcome, observed outcome and evaluation context. Proposer and selector read the whole memory every round.
- Gains were about 2-4 points, positive in every cross-dataset and cross-model transition, minus 0.8 on the strongest model, and replicated only for coding (9 of 10 paired runs, p=0.003).

**Not covered**: gates, runtime drift, token cost, human in the loop, false success claims.

**Our inference, not evidence**: that SIM works when "observed outcome" comes from field logs instead of a benchmark; that it transfers across unrelated projects; that it pays off on strong models (the one data point is negative).

## 2. Existing signals and gaps

| Signal | Path | Use as seed |
|---|---|---|
| FAIL records (186), PASS markers (791), one overturned FAIL | `.claude/reviewed/<task-id>.fail`, `.pass`, `gh-304.fail.overturned` | Defect text, tier, timestamp. Overturns flag reviewer error. |
| Escalation ladder history | FAIL count per unit (`bin/fail-count.sh`), `tier:` line in each record | Cost of a problem in retries and tier climbs |
| Rulings log (212 lines) | `.claude/orchestrator-rulings.log` | Overrides and guard decisions, with reasons |
| Audit logs | `.claude/review-audit.log`, `wip-audit.log`, `dispatch-audit.log` | Blocked-writer reasons, hygiene warnings |
| Persona memories | `.claude/agent-memory/<persona>/` | Hand-written lessons, grouped by theme |
| Harness version | `pluginVersion` and `fileHashes` in `.claude/persona-config.json` | Which persona text was live |
| Prior loops | `docs/self-improvement-loops.md`, `eval/results.jsonl`, `docs/experiments/` | Loop A already tracks proposal, baseline, outcome; Loop B pre-registers predictions |

**Missing**
- No link from a signal to the edit that addressed it; no grouping by problem; no predictions outside Loop B.
- Signals are gitignored and local; nothing crosses projects.
- With `reviewGating.mode` off, no FAIL record is written (CONTEXT.md, "FAIL record"), and fresh installs now ship off. The gateless default removes the richest signal.
- User corrections and rejected proposals are recorded nowhere.

## 3. Proposed shape

**Entry** (one JSON line per harness edit, grouped by `problem_id`):
- `problem`: id, one-line statement, evidence references (task ids, log lines)
- `edit`: target file, patch reference, plugin version before and after
- `rationale`
- `predicted`: metric, direction, window
- `observed`: value, verdict (`worked`, `no_change`, `worse`, `inconclusive`), sample size
- `eval_context`: project id, plugin version, file hashes, models, gating mode
- `decision`: approved, rejected or amended by the user, with reason

**Location**: per project in `.claude/sim/` (gitignored like the logs), written by a collector that only reads existing logs.

**"Universal"**: recommend a user-level store on the same machine (for example `~/.claude/antislop-sim/`) that aggregates the owner's own projects. Export is opt-in per project and redacted to problem class, persona file, versions and counts. Wider sharing is question 2.

**Optimizer**: an offline, user-invoked run, never a runtime agent, extending Loop A's `persona-improver` pattern: re-score applied edits first, then propose patch files.

**Approval**: each proposal reaches the user as one patch with problem, evidence, prediction and blast radius. The user approves, rejects or amends each one. The optimizer never applies, commits or edits `.claude/`, `agents/` or `templates/`.

## 4. Fit with the goals

- **Drift**: indirect only. The memory can show recurring drift classes and whether an edit reduced them. It does nothing at runtime.
- **More with less**: the paper reads the whole memory each round and reports no token cost. Keep the memory out of runtime persona context, cap what the optimizer reads, and expect small gains, possibly none on the strongest models.
- **User input**: per-edit approval gives the user leverage over the harness, and rejections become memory. It does not give more say in what gets built; that needs separate spec-master work.
- **Gates**: the paper gives no evidence for removing gates. Recommendation: keep the protection gates armed, leave review gating on its existing switch (ADR-0038), and remove no further gates on this paper's strength. Treat each gate removal as a memory entry with a prediction and an observed outcome. First restore signal under gating off by writing advisory FAIL records.

## 5. Open questions for the owner

1. **Observed outcome without a benchmark**
   a. Field proxies: FAIL rate, ladder climbs, blocked-writer events, overturns, before versus after an edit. Cheap, confounded.
   b. Replay on `eval/` fixtures (Loop B). Causal, narrow.
   c. Both: field data proposes, fixture confirms before the user sees it.
   d. User rating per proposal only.
2. **Privacy boundary**
   a. Per project only.
   b. Same machine, opt-in, redacted (recommended).
   c. Shared with other Antislop users; needs a redaction spec and consent.
3. **Gate pivot scope**
   a. No change; revisit with data.
   b. Keep protection gates, keep review gating off by default, add advisory FAIL records (recommended).
   c. Remove named gates now, without evidence.
4. **Edit target**: canonical plugin sources (reaches every project through `--update`) or a project's adapted copies (diverges from `fileHashes`).
5. **Trigger**: manual only, or a session-start reminder as in Loop A.
6. **Rest of the paper**: read it before the spec is final?
