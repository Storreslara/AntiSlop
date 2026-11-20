# ADR 0038: Review gating is a runtime switch (`reviewGating.mode`), not a fork

Date: 2026-09-29

Status: Accepted

## Context

Operators want a fast mode without the reviewer-marker ceremony. Three
alternatives were on the table:

- A permanent `gateless` branch. Rejected: two products to maintain.
- Spec 6's CI-shaped replacement
  (`docs/plans/2026-08-25-ci-shaped-review-architecture-d.md`). Never
  executed; its D0 also disarmed `protected-paths.sh`, which this change
  must not do.
- A runtime key in `.claude/persona-config.json`.

Spec 6 had already reserved the key name `reviewGating.mode` (values
`enforce | warn | off`) and listed it in the disarm surface.

## Decision

Reuse the reserved key with values `enforce | off`. Absent, unreadable or
junk values resolve to `enforce`; only the exact string `off` disables.

Under `off`:

- The reviewer is still dispatched once per unit and returns a verdict, but
  the verdict is an **advisory verdict**: no `.pass`/`.fail`/`.blocked`/
  `.escalated` marker is written and nothing blocks on it.
- Inert: the pending-review flags and review-join verdict check in `stop-gate.sh`,
  unit stamping and unit-exclusivity in `reviewer-route-gate.sh`,
  `task-gate.sh`, the marker-based H3 check in `dispatch-hygiene.sh`, and
  `human-decision-gate.sh`.
- Human escalation is dropped (the human's 2026-09-29 answer, option B): no
  escalation verdict, packet or marker. The fix loop stays; at a unit's
  second advisory FAIL the orchestrator lists `Unresolved advisory findings`
  in its report and carries on.
- Still armed: `protected-paths.sh`, `harness-integrity-gate.sh` and
  config-drift detection, `reviewed-path-gate.sh`, the reviewer-dispatch
  identity and privileged-name guards, and the stop-gate test+lint check
  (the human's answer to the mixed-hook question: all three stay on).
- Scribe closes an issue when the dispatch quotes the reviewer's PASS verdict
  line verbatim; the closing comment is labelled
  `advisory PASS (review gating off)`.
- The key is flipped only through the human-confirmed Edit path
  (`/antislop:gate on|off`); the human commits the change and starts a new
  session so config-drift clears.

This supersedes spec 6's D0 exemption list and its `warn` value, which was
not adopted. Consequence: CONTEXT.md's "enforced mechanically" statement in
The Writer/Reviewer split is now conditional on `enforce`.

## Consequences

- Each consumer inlines the same canonical read, following the
  `dispatchHygiene.mode` precedent; agreement is proven by
  `tests/review-gating-off.test.sh`.
- Not every dispatch gets an audit line: `dispatch-hygiene.sh` logs only when
  a check fires, so the plan's assumption to the contrary was wrong.
- Flipping back to `enforce` leaves stale `.pending-review.*` and
  `.review-join.*` state, which applies again; the slash command warns about
  it. Flags and markers are ignored under `off`, never deleted.
- Running under `off` drops `.fail` history: findings survive only in the
  orchestrator's report (plan risk R5).
- `humanReviewMode` remains the setting for `enforce` projects; `off` here
  overrides it. ADR-0036's keep-as-is disposition of
  `human-decision-gate.sh` is unaffected.

## Amendment (2026-11-04): fresh installs ship off

The skeleton `personaConfig` that `bin/cli.js` writes on a fresh install now
carries `reviewGating: { mode: "off" }`, following the precedent of the
`humanReviewMode` skeleton default. The reader rule is unchanged: absent,
unreadable or any other value still resolves to `enforce`, so existing
installs stay on `enforce`. `--update` and `--overwrite` never add the key.
Config-drift detection treats any later change from the committed `off` as
drift (`drift fields=reviewGating.mode`). The decision recorded above is
otherwise unchanged.

## Amendment (2026-11-19): advisory outcome records

Under `off`, the reviewer now runs `improvement-ledger.js advisory`, which
appends one `{ts, unit, verdict, classes, tier}` line to
`.claude/improvement-ledger/advisory-outcomes.jsonl` (class labels only). It
still writes no marker, so the 2-FAIL cap, the ratchet and `fail-count.sh`
never see it. Under `enforce` or an absent key the command exits 0 and writes
nothing. The decision recorded above is otherwise unchanged.

## Amendment (2026-11-19): corrected armed and inert lists

The Decision section's armed and inert lists were checked against the code on 2026-11-19. The decision itself is unchanged. This amendment corrects two lists, and the lines above stay as first written.

Inert under `off`, corrected:

- The stop gate allows at once under `off` (`hooks/scripts/lib/stop-gate-core.sh:38`), so every stop-gate rule is inert, not only the pending-review flag check. Its test and lint run was removed earlier, in 0.32.0 (ADR-0044), so it is not an armed check and the list above was wrong to name it.
- The review-join stamp is retired (ADR-0044). No hook writes `.claude/.review-join.<unit-id>`, and the stop gate reads none. The "review-join verdict check in `stop-gate.sh`" named above therefore does not exist. The pending-review flag check lives in `hooks/scripts/lib/stop-gate-core.sh`, which `stop-gate.sh` sources.
- The inert "unit stamping" in `reviewer-route-gate.sh` is the pending-flag block (`hooks/scripts/lib/reviewer-route-gate-core.sh:35`) and the `review-dispatched:` marking (`:90`). Both are behind the `off` check.
- `task-gate.sh` exits 0 under `off` (`hooks/scripts/task-gate.sh:36`).
- `human-decision-gate.sh` is inert for another reason. It has been a stub that always allows since 0.32.0.

Still armed under `off`, complete as checked on 2026-11-19:

- `protected-paths.sh` (PreToolUse on Write and Edit)
- `reviewed-path-gate.sh` (PreToolUse on Write, Edit and Bash)
- `harness-integrity-gate.sh` (PreToolUse on Write, Edit and Bash, and PostToolUse on Write and Edit)
- config-drift detection in `bin/harness-integrity.sh`, which compares `reviewGating.mode` with its committed value
- the reviewer-dispatch identity and privileged-name guards in `reviewer-route-gate.sh`, which sit outside the `off` check
- `dispatch-hygiene.sh`, every check except the H3 marker check (`hooks/scripts/dispatch-hygiene.sh:397`)
- `writer-scope-gate.sh` (SubagentStop for the writing personas; Claude only)

Non-blocking under both modes: `lint-on-edit.sh`, `microworld-rerun.sh` and `graph-update.sh` (PostToolUse, never exit 2), and `session-start.sh` (one context line, with its mode check at line 58).

## Amendment (2026-11-20): config drift is reported, not blocked

The 2026-11-19 amendment lists config-drift detection in `bin/harness-integrity.sh` among the still-armed gates. Checked on 2026-11-20: that script is a read-only reporter that always exits 0 (`bin/harness-integrity.sh:116`, `:163`, `:218`), and its only hook caller, `session-start.sh` (Job 7), adds a context line and never blocks. Under either mode a drift of `reviewGating.mode` is reported, not blocked. The list above stays as written; read that bullet with this correction.
