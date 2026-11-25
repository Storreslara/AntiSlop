# CONTEXT

Shared-language glossary for this repo. Canonical alongside `docs/adr/`;
owned by `scribe` — keep current, don't let the wiki and this
drift apart.


## Language

**ADAPT**:
the one-time per-project setup process that turns the
  plugin's generic personas/hooks/templates into a project-specific
  `.claude/` config. Split into a mechanical half (`bin/cli.js`, zero LLM
  cost in the common case) and a judgment half
  (`skills/install-antislop/SKILL.md`).

**effort override / effort tier**:
(unit #480, 2026-09-24) — a frontmatter key (`effort:`) declared in `agents/*.md` files 
  that overrides (pins) a dispatched persona's effort level independent of the ambient 
  session effort setting. Valid values are `low`, `medium`, `high`, `xhigh`, `max`, or 
  an integer. Current assignments in this project: `explorer` declares `effort: low` 
  (mechanical traversal is cost-minimized), `task-master` declares `effort: medium` 
  (mechanical slicing against an already-finalized spec), `reviewer` declares `effort: high` 
  (adversarial judgment requires sustained engagement), and `milestone-auditor` deliberately 
  carries no `effort:` key at all (its per-persona adversarial judgment is independent of 
  the phase-scoped effort model, per 2026-09-23 user decision). Semantics: an `effort:` 
  value in a persona definition supersedes ambient session effort in both directions — 
  preventing weaker effort from a low-effort main session carrying into the persona, and 
  preventing stronger effort from a high-effort main session accidentally inflating the 
  persona's tier. This is an **override**, not a minimum/floor. Note: the term "tier" 
  carries three senses in this glossary — here it refers to effort level (low/medium/high/…), 
  distinct from [[Tier A / Tier B bundle classification]] (personas included in release 
  artifacts) and the protocol delivery tiers (full vs. slim). See `tests/effort-tier-consistency.test.js` 
  for the declared schema and mutation-proof assertions. Terminology note: earlier spec drafts
  called this an "effort floor" — a one-sided term (blocks going under, permits going over)
  that fits only the `reviewer` half-case (declared `high`, must never silently drop) and
  mischaracterizes the `explorer` half-case (declared `low`, must never silently rise, either).
  "Override" is used throughout this project instead; "effort floor" is not a separate
  glossary term and should not be reintroduced. See
  [ADR-0033](docs/adr/0033-effort-tiers-frontmatter-only-override.md) for the frontmatter-only,
  no-per-dispatch-parameter decision and the corrected raise-never-lower direction for editing
  a persona's declared value over time.

**effort floor**:
superseded terminology — see [[effort override / effort tier]].

**Persona**:
a subagent system prompt in `agents/*.md`. "Core" personas
  (orchestrator, explorer, lead-programmer) are always installed; "optional"
  personas (spec-master, scribe, reviewer, researcher,
  milestone-auditor, agent-auditor) are selected per-project during ADAPT. `spec-master`
  turns ambiguous goals into precise specs via grilling and publishes through
  its own [[PRD template]] appendix (formerly the `to-spec` skill); `task-master`
  reads finalized specs and writes dispatch instructions for `lead-programmer`,
  owns slicing through the `pathfinder` skill, tags
  per-unit models. `scribe` maintains institutional knowledge (wiki, CONTEXT.md,
  ADRs). `reviewer` is the independent verifier (the Writer/Reviewer split).
  `researcher` bridges academic literature and spec authoring. `milestone-auditor`
  hunts premise gaps at milestone boundaries after all units reach PASS. `agent-auditor`
  observes agent activity (tool calls, skills invoked) via `hooks/scripts/agent-audit.sh` and
  surfaces observations; read-only and non-gating, it issues no verdict unlike `reviewer`
  and never audits the plan itself unlike `milestone-auditor`.
  Archived originals (skills audit, 2026-10-14): `docs/archive/skills/to-spec/`.

**task-master**:
Retired (0.32.0): the persona was deleted (plan 2026-10-30-lean-pipeline).
  It sliced a finalized spec into units and wrote their nine-element
  contracts and fix contracts. spec-master now writes one
  [[five-field contract]] per unit, and the orchestrator writes the
  [[fix contract]]. The name stays a legacy `--personas` and
  `personaSelection` token that maps to spec-master.

**Version-stamped file**:
any ADAPT-copied file carrying a
  `<!-- antislop vX.Y.Z | source: ... | ADAPT-substituted -->` comment,
  which lets `bin/cli.js --update` tell "plugin's current version" from
  "what's on disk" and detect local edits via `fileHashes` without an LLM.
  Distinct from **version-stamped path** (a synonym used in the script and
  some prose, referring to the canonical source paths `agents/*.md`, `templates/`
  that trigger a version-bump obligation under the [[version-stamp discipline]] —
  prefer the canonical term "version-stamped file" going forward).

**`--update` semantics**:
`bin/cli.js --update` is the mechanism for
  refreshing ADAPT-stamped files. `--force-render` is the canonical
  force-the-loop control: it bypasses the version-match fast path and
  re-renders every managed file regardless of whether the stamped version
  already matches, writing via `copyStampedBody` and rewriting
  `persona-config.json` exactly like a plain `--update` that found drift.
  `--check` is a **deprecated alias** for `--force-render` — same
  behaviour, kept only for backward compatibility with existing callers —
  and prints a stderr warning naming itself non-read-only before any write
  happens. Neither is a dry run. The genuine no-write mode is
  **`--dry-run`** (see its own entry below); unlike either of the above, it
  is unrelated to `scripts/resync-vendored-skills.sh --check`, which is a
  different script's flag and genuinely read-only. Stamps self-heal
  automatically: a live `--update` refreshes a mirror's
  `<!-- antislop vX.Y.Z -->` stamp whenever the resolved plugin version
  differs from the stamp on disk, even when the mirror's body content is
  unchanged, retiring the prior hand-patch workaround.

**`--update --dry-run`**:
the genuine no-write investigation mode for
  `bin/cli.js --update`. It performs zero filesystem writes anywhere under
  the project root across all twelve write sites on the `--update` path
  (render-loop writes, `.gitignore` appends, `CLAUDE.md` migration, the
  legacy-persona-file deletion, `persona-config.json` rewrites, and the
  hook-registration backfill), reporting the same per-target summary a live
  run would produce but in the conditional voice (`would be created`,
  `would be updated`, …). It implies `--force-render` — without bypassing
  the version-match fast path, a dry run on an already-current project
  would report nothing and be useless. Exit codes are defined over the
  *mutation a live run would cause*, not over report vocabulary: `0` if
  and only if a live `--update` with the same arguments would leave the
  whole tree byte- and mode-identical; `3` if any write site would fire
  with an effect; `1` if one or more files could not be rendered. This is
  what closes the verification gap `--check` could not: `--check` silently
  self-heals drift and exits `0` while having written, whereas `--dry-run`'s
  exit code is a direct promise about the tree, provable with a single
  before/after snapshot.

**`--update --personas=` additive-union**:
the semantics of adding an
  optional persona to an already-adapted project via
  `bin/cli.js --update --personas=<a,b,c>`. The result is the recorded
  `personaSelection` **unioned** with the requested tokens — recorded order
  preserved, new tokens appended in declaration order — and nothing is ever
  removed: an already-selected persona named again is a no-op, not an
  error. This is deliberately the opposite of the fresh-scaffold path's
  `--personas=` semantics (`node bin/cli.js --yes --personas=...` on a new
  project), which is **replacement**: the scaffold path has no prior
  selection to preserve, so it simply sets `personaSelection` to the
  requested list. Conflating the two was the failure mode `--update`'s
  additive union exists to close — a project owner reaching for
  `--overwrite --personas=` on an existing project to add one persona would
  silently drop every other already-selected one.

**version-stamp discipline**:
Superseded (0.31.227): the rule is per [[release]] (plan 2026-10-30-lean-pipeline, constitution P3 v1.2.0). A content commit needs no bump; `version-stamp-check.sh` checks only that a bumping commit adds a CHANGELOG line naming its version and that the version never decreases. The per-commit rule below, including the within-range check, is history.
(constitution P3; unit reviewer-changes-examples-lean-2, 2026-09-23) — a
  merge-gate procedural rule requiring that any edit to an `agents/*.md` or
  `templates/` file must be accompanied by a version bump (incrementing
  `version` in `.claude-plugin/plugin.json`) and a CHANGELOG entry, all in
  the *same* commit. The rule exists because `bin/cli.js --update` uses a
  version-stamp comparison for already-adapted persona files (checking the
  `<!-- antislop vX.Y.Z | ... -->` comment in each file) to determine whether
  a refresh is needed — it never performs a content diff for version-stamped
  files (`bin/cli.js:1357`). Therefore, a content-only edit with no version
  bump causes the stamp to remain unchanged, and downstream projects running
  `--update` will silently skip the refresh, never receiving the code change.
  This is a silent data-loss failure mode, hence the discipline: version is
  the only signal `--update` observes for already-adapted files. Mechanized by
  `hooks/scripts/version-stamp-check.sh`, a reviewer-invoked helper (not
  hook-registered, following the pattern of `heavy-trigger.sh` and
  `reviewer-tier.sh`) that reads an explicit `<commit-range>` argument and
  classifies outcomes as `ok`, `violation`, or `unknown` (an [[unmeasurable range]]),
  exiting 0 always (fail-open). Takes an explicit range because a unit's range is a per-unit input only the
  reviewer knows (a self-derived `HEAD~1` sees only the last commit); originally
  also motivated by CI's since-removed shallow clone. Mechanization covers both halves of the
  discipline: for every touching commit that bumps the version the script also requires a same-commit CHANGELOG entry naming it (detected as an added CHANGELOG.md line that names the version) (unit skr-5, 2026-10-14).
  (unit version-stamp-check-roast-1, 2026-09-23) Widening the reviewed range past
  an offending commit no longer masks it: the script additionally checks every
  commit *within* the range that itself touches a version-stamped path against
  its own immediate parent, reporting `violation` if any one of them individually
  lacks a bump — even when the range's overall endpoints show a bump happened
  somewhere in between (e.g. a later, unrelated commit). The endpoint `old`/`new`
  fields in the output remain informational only. See row 25 of `docs/trust-model.md`.

**release**:
(plan 2026-10-30-lean-pipeline, constitution P3 v1.2.0) — one commit that
  bumps `version` in `.claude-plugin/plugin.json` and `package.json` and adds
  a CHANGELOG line naming the new version (from 0.32.0 on, a
  `## [<version>] - <date>` heading). Content commits between releases carry
  no bump and may add `[Unreleased]` bullets. The version never decreases.
  Projects running `--update` receive content changes at releases only.
  Also called a bumping commit (the wording of the lead-programmer and
  scribe personas and the version-stamp-discipline skill).
_Avoid_: per-commit bump

**whole version**:
(unit lov-1, 2026-10-14) — how a CHANGELOG entry must name a version for
  [[version-stamp discipline]] to count it: the version's dots are literal,
  and the match may not run into a digit on the right or into a digit or dot
  on the left. `0.31.16` is named by `v0.31.16`, by `(0.31.16)` and by
  `0.31.16.` at the end of a sentence, but not by `0.31.166`, `10.31.16` or
  `x.0.31.16`.

**Substitution**:
a placeholder in a shipped persona file (e.g.
  `<REAL_LAUNCH_COMMAND_FROM_INSTALL_ANTISLOP_STEP_4>`) resolved to a real
  value at ADAPT time and recorded in `.claude/persona-config.json`'s
  `substitutions` field. The placeholder sits on a YAML comment line (so the
  shipped frontmatter parses) that the renderer replaces.

**The Writer/Reviewer split**:
the system's core safety property: the
  `lead-programmer` writes code, but only the independent `reviewer`
  (which did not write the code) can mark a unit done (`.claude/reviewed/*.pass`).
  Enforced mechanically by `stop-gate.sh` and `reviewer-route-gate.sh`, not
  just by persona instruction — **when `reviewGating.mode` is `enforce`**
  (the default). Under [[review gating off]] the split holds by persona
  prose only and the reviewer's verdict is an [[advisory verdict]]; see
  [ADR-0038](docs/adr/0038-review-gating-runtime-switch.md).
  One exception: a unit in the small [[unit lane]] skips the reviewer and is
  accepted by the [[small-lane check]] instead (subagent-orchestrator mode
  only; in agent-teams mode every unit keeps its reviewer); see
  [ADR-0045](docs/adr/0045-reviewer-by-lane.md).

**unit lane**:
the size class of a unit of work, `small`, `medium` or `full`, computed by
  `bin/unit-size.sh` from the unit's listed files and recorded in
  `.claude/bookkeeping/<unit>.lane`. A unit is small when it touches 4 files or
  fewer, all measurable, none on a sensitive path, and has no recorded FAIL.
  Only the small lane skips the reviewer. The orchestrator may move a unit to a
  heavier lane, never a lighter one, and the move is recorded. Amended (plan
  2026-11-24-harness-lanes-waves, unit hl-lift): a move up from small needs one
  of the six named [[lift reason]]s; `bin/unit-size.sh --at-least` refuses a
  lift without `--because`.

**lift reason**:
(plan 2026-11-24-harness-lanes-waves, unit hl-lift) — the closed-set reason
  that must accompany a [[unit lane]] move up, given as
  `bin/unit-size.sh --at-least <floor> --because <reason>`. The six reasons are
  `check-fail`, `check-escalate`, `no-check`, `pending-flag`, `join-conflict`
  and `owner` (the owner asked). Any other value, or none, exits 2. The lane
  record ends ` because=<reason>`. A prior `.fail` record already measures
  `full`, so it needs no lift.
  _Avoid_: lane lift, lift note

**small-lane check**:
the mechanical check that replaces the reviewer for a unit in the small
  [[unit lane]]: `unit-bookkeeping.sh check`. It prints `pass`, `fail` or
  `escalate`. Only `pass` means done. A `fail` or an `escalate` (a check that
  cannot be decided mechanically) moves the unit to the medium lane, where the
  reviewer applies.

**review gating off** (everyday name: *gateless mode*):
Amended (0.32.0): `stop-gate.sh` exits at once under `off` and runs no test+lint check, so that check is not among the armed gates listed below (unit lp-stopgate).
(unit rgo-5, 2026-09-29) — the project state where `reviewGating.mode` in
  `.claude/persona-config.json` is exactly `off`. Reviewer verdicts are
  advisory, and the review-enforcement and human-escalation gates are inert;
  the protection gates (`protected-paths.sh`, `harness-integrity-gate.sh` and
  config-drift detection, `reviewed-path-gate.sh`, the reviewer-dispatch
  identity and privileged-name guards, and the stop-gate test+lint check)
  stay armed. Absent or junk values mean `enforce`; a fresh install ships the key as `off`, and `--update` never adds it. At a unit's [[ladder exhaustion]]
  on advisory FAILs the orchestrator reports `Unresolved advisory findings` and
  carries on; scribe closes issues on a quoted reviewer PASS labelled
  `advisory PASS (review gating off)`. _Avoid_: "gateless" in technical
  prose, because some gates stay armed.
  Amended (2026-11-20; owner ruling item 4): the armed list above is corrected
  against the code and ADR-0038's 2026-11-19 amendment. Removed: the stop-gate
  test+lint check. It is not armed: `stop-gate-core.sh` allows at once under
  `off` (line 38), and the check itself was removed in 0.32.0 (ADR-0044). Added:
  `dispatch-hygiene.sh` on the Agent dispatch, every check except H3 (H3 is
  skipped at line 397 under `off`; its own `dispatchHygiene.mode` is a separate
  switch), and `writer-scope-gate.sh` on SubagentStop (as registered in
  `hooks/hooks.json`). Config drift is reported, not blocked:
  `bin/harness-integrity.sh` always exits 0, so under `off` its drift check adds
  a report line and no gate. The other named gates stay armed: `protected-paths.sh`,
  `reviewed-path-gate.sh`, `harness-integrity-gate.sh` (configless, reads no
  mode), and the reviewer-route identity guard (the C1 check at
  `hooks/scripts/lib/reviewer-route-gate-core.sh:53` is unconditional).

**advisory verdict**:
(unit rgo-5, 2026-09-29) — the reviewer's verdict under [[review gating off]]:
  returned to the orchestrator, recorded in no marker, blocking nothing. It
  is the *only* reviewer's verdict and is non-binding, which distinguishes it
  from the [[advisory-reviewer axis]] (a *second* reviewer that owns no
  verdict). _Avoid_: "advisory reviewer" for this meaning.

**advisory outcome record**:
(plan 2026-11-19-crsi-memory, D9; unit il-advisory) — the line that
  `improvement-ledger.js advisory` appends to `advisory-outcomes.jsonl`
  when the reviewer gives a verdict under [[review gating off]]:
  `{ts, unit, verdict, classes, tier}`, class labels only. It is the ledger
  line; the [[advisory verdict]] is the reviewer's message. It is written
  under `off` only, and no marker is written with it. An INSUFFICIENT-CONTEXT verdict under `off`
  writes no such line: the reviewer skips the `advisory` call, because the
  command accepts only PASS or FAIL (`agents/reviewer.md`;
  `bin/improvement-ledger.js`). _Avoid_: "advisory
  verdict" for the ledger line; "advisory marker" (no marker exists).

**unit-exclusivity axis**:
(unit item10-1, 2026-09-26) — the invariant that at most one **unit** is
  ever mid-review; see [[The Writer/Reviewer split]]. Enforced by
  `reviewer-route-gate.sh`, which blocks the next gated dispatch while a
  pending-review flag stands. Distinct from the [[advisory-reviewer axis]] —
  the two govern different questions (how many units, vs. how many
  reviewers on one unit) and are not in tension with each other.
  (unit sp-docs, 2026-11-20) The invariant holds outside a wave. Inside a
  [[wave]] several units are mid-review at once, each with its own flag;
  see [ADR-0048](docs/adr/0048-wave-dispatch-with-per-unit-review.md).

**advisory-reviewer axis**:
(unit item10-1, 2026-09-26) — orthogonal to the [[unit-exclusivity axis]]:
  the single unit under review may still carry a second, advisory reviewer
  (e.g. a Roast-work pass) that owns no verdict and writes no marker.
  [ADR-0016](docs/adr/0016-per-unit-review-join.md) names the liveness trap
  this axis closes for that advisory second reviewer; the harness mechanism
  admitting it is the [[review-join stamp]]. A 2026-09-25 adversarial review
  misread the two axes as contradictory ("pick one: allow concurrent
  reviews, or forbid them") — see
  `docs/plans/2026-09-25-item10-review-join-stack.md` for the rebuttal.
  [ADR-0028](docs/adr/0028-scoped-marker-relevance-leaked-stamp-asymmetry.md)'s
  related scoped-marker-relevance fix was caused by leaked test fixtures,
  not by concurrent reviewers, and is not evidence against this axis.

**Gate**:
a hook script that mechanically blocks an action rather than
  relying on a persona to comply (e.g. `stop-gate.sh`, `protected-paths.sh`,
  `reviewed-path-gate.sh`). Config-driven via `.claude/persona-config.json`.
_Avoid_: marker-directory gate

**Reporter**:
Amended (0.32.0): `stop-gate.sh` no longer surfaces deferred results (unit lp-stopgate); `session-start.sh` is the only reader.
(unit #132, 2026-08-10) — a hook script that observes and logs an
  action without blocking it; the formal antonym of **Gate**. Unlike a gate,
  which refuses an action, a reporter permits it and records metadata in an
  audit trail. Example: `microworld-rerun.sh` is a reporter that enqueues
  microworld bundles and watch-map entries for **deferred result surfacing** via
  an async **drain loop** (unit A, 2026-08-25), logging to `.claude/microworld-audit.log`.
  It returns immediately (exit 0 on success, 2 on infrastructure failures like missing
  `run.sh` or timeout parsing errors) without waiting for the actual bundle run,
  which executes asynchronously via the **drain loop**. Results are surfaced in
  the **same session** by `stop-gate.sh`'s deferred-result reader (primary channel)
  or `session-start.sh`'s backstop reader (for results from prior sessions). See
  [[deferred result surfacing]], [[drain loop]], [[results-reported cursor]].
  The reporter/gate distinction is a formal semantic pairing; never conflate them.

**compatibility floor**:
(unit cache-ttl-gapped-personas, 2026-09-23) — the minimum Claude Code version
  required by this plugin or project, stated in `.claude-plugin/plugin.json`'s
  `description` field and `README.md`'s Requirements section (e.g.,
  `>=2.1.248`). Raising the floor is a real compatibility decision, not merely
  documentation, because a user running an older version will receive features
  or configuration options that are silently dropped if the harness version is
  below the floor. Frontmatter fields like `experimental.cacheTtl` depend on
  specific platform versions — if the floor is not updated to match, users in
  the gap range (e.g., 2.1.178–2.1.247) will pass setup checks but silently
  miss the feature. The floor value is checked at ADAPT time by
  `skills/install-antislop/SKILL.md` and enforced as a plugin-level constant.

**`grill-with-docs` skill**:
(unit gwd-1, 2026-09-11) — a vendored mattpocock skill whose entire body
  delegates to `grilling` plus `domain-modeling` (`Run a /grilling session,
  using the /domain-modeling skill.`). Preloaded by `spec-master` as its
  interrogation entry point (unit gwd-4), pivoting the "Grill before
  planning" step off bare `grilling` so interrogation produces `CONTEXT.md`
  glossary entries (written directly by `spec-master`) and drafts ADRs into
  the plan document (with numbering and landing left to `scribe`, whose custody
  of `docs/adr/` is unchanged). Model-invocable because the
  [[`disable-model-invocation` flag]] is stripped under the `fm-noflag`
  declared-deviation class, alongside `grill-me`. Recorded in
  [ADR-0031](docs/adr/0031-grill-with-docs-model-invocable.md). See also
  [[Preloaded skill]] and **description collision**.
  Retired 2026-10-14 (skills audit, skr-2): `spec-master` now runs `grilling` with
  `domain-modeling`; the original is kept at `docs/archive/skills/grill-with-docs/`.

**non-blocking note**:
(issue #295, gh295-1/1b/2/3) — a tagged, optional message attached to a
  [[PASS marker]] by the reviewer, signaling a minor finding that does not prevent
  approval. Each note carries one of two tags: `NOTE[spec]:` (a divergence between
  code and documentation, undocumented load-bearing behaviour, or a warning about
  a step not yet dispatched) or `NOTE[code]:` (everything else — style nits,
  minor risks, or observations). Notes are written by the reviewer under a required
  section anchor `Non-blocking notes:` (exact match, at column 0 if present), with
  each note's tag prefixing its own line. The deterministic read side is a two-part
  sweep: `bash hooks/scripts/marker-verify.sh --notes <unit-id>` (per-unit enumeration)
  and `bash bin/marker-audit.sh . --notes [--tag=all|spec|code] [--surface=S ...]`
  (aggregate across all markers), both advisory only (always exit 0, never execute
  a marker's criteria, never block). The `.claude/reviewed/` directory storing markers
  is gitignored (`.gitignore:12`), so the sweep is best-effort and never proof of
  "swept, therefore clean" — an empty sweep may mean no note was written or may mean
  the clone never held it. Tag classification tolerates markdown emphasis (`*`, `_`,
  `` ` ``) and list-marker prefixes (`-`, `*`, `N.`, `N)`) on the tag line itself.
  `spec-master` is obligated to run `marker-audit.sh . --notes --surface=<path>` before
  writing any follow-up spec; found `NOTE[spec]:` and `untagged` lines naming undispatchable
  steps are required inputs. See [[state-artifact species]] for the `.pass` marker's
  role in the state model; this channel is the scoped variant for spec/code divergence
  routing.

**lens-2** (finding):
(unit hcb-prose-history, 2026-09-24) — from this repo's `antislop:ubiquitous-language`
  terminology-check convention: a finding where an existing glossary term is used with its
  correct canonical meaning, but the surrounding prose's OTHER claims about the same subject
  have gone stale — distinct from **lens-1** (a term used with a wrong meaning) and
  **lens-3** (a load-bearing term missing an entry). Originated in sweep-closure analysis
  (e.g., row 1 of `docs/plans/2026-09-23-harness-integrity-gate-human-confirmation.md`
  identifies *"no grant branch"* as still literally true even after the human-confirmation
  branch ships; the amendment preserves this clause as lens-2 — the lens recognizes it is
  still correct, so it must not be deleted). Used to distinguish prose that is correctly
  stated but orphaned by surrounding changes, flagged for reconciliation to prevent false
  deletions of still-true claims.

**Protocol excerpt**:
the subset of `templates/persona-protocol.md`'s 20
  `## `-delimited canonical sections that a given full-tier persona's
  `.claude/agents/*.md` mirror actually inlines, per `bin/cli.js`'s
  `PROTOCOL_SECTIONS_BY_PERSONA` matrix (issue #190, 2026-08-01 efficiency
  pass, finding F1). Distinct from the [[Protocol tier]] (which file a
  persona gets): the excerpt is which sections *within* the full tier. Three
  fail-closed rules govern it: an unknown persona name gets every section;
  a matrix row naming a non-existent heading throws at load; any persona in
  `gatedAgents` force-includes "WIP sentinel" and "Pending-review flag"
  regardless of its row. Claude-Code-only by construction — the Cursor and
  Codex adapter ports have no per-persona seam and keep carrying the union.
  `.claude/persona-protocol.md` exists on disk as the full, untrimmed
  reference copy a trimmed persona can read on demand (reversing the
  earlier `OQ11=DROP` decision, whose premise stopped holding once excerpts
  were trimmed). The canonical section "Review markers and gate mechanics
  (owner-facing)" (ptr-u5) is the excerpt carried by the personas that own
  or act on review gating (orchestrator, reviewer, spec-master, task-master,
  milestone-auditor) and not by lead-programmer, which delivers work rather
  than gating it. See [protocol-delivery-tiers.md](.claude/wiki/protocol-delivery-tiers.md).

**Protocol tier** (also called **protocol delivery tier**):
(unit item04-3, 2026-09-26) — which of two canonical files `bin/cli.js`
  inlines into a persona's rendered body at generation time: the **full
  tier** (`templates/persona-protocol.md`, about 895 lines, 20 `## `-delimited sections) or
  the **slim tier** (`templates/persona-protocol-slim.md`, a 90-line, 7-section
  subset). Full-tier personas: `orchestrator`, `lead-programmer`, `reviewer`,
  `spec-master`, `task-master`, `milestone-auditor`. Slim-tier personas
  (`SLIM_TIER_PERSONAS` in `bin/cli.js`): `explorer`, `researcher`, `scribe`,
  `agent-auditor` — lightweight personas that run frequently and need only
  the six sections of `UNIVERSAL_PROTOCOL_CORE` plus `## A note on \`memory\``,
  hand-maintained in the slim template rather than derived from the constant.
  Distinct from the [[Protocol excerpt]], which is a *further*
  trim applied only within the full tier: this term picks the file, the
  excerpt picks the subset of that file's sections a given full-tier persona
  actually keeps. See [protocol-delivery-tiers.md](.claude/wiki/protocol-delivery-tiers.md)
  for the rendering mechanics.

**Mutation-proved**:
(unit #305, 2026-08-09) — a test or acceptance
  criterion whose non-vacuity has been verified by running it against a
  deliberately corrupted ("mutated") copy of the artifact. The mutated copy's
  test failures prove the check detects real problems, preventing acceptance
  criteria from passing while detecting nothing. Traces back to a defect
  lineage (commits `028bc23`, `8cedabd`, `22f5bb2`) where prior tests passed
  without catching actual failures.
_Avoid_: vacuous test, untested criterion

**equivalent mutant**:
(unit lov-1, 2026-10-14) — a mutant that no input can tell apart from the
  original, so no test can kill it and leaving it alive is not a gap in the
  suite. Calling a mutant equivalent is a claim that needs proof like any
  other: a mutant that differs from the original on even one rare input is a
  surviving mutant, not an equivalent one. The `+++`-exclusion mutant of
  `version-stamp-check.sh` was first misdescribed this way. See
  [[Mutation-proved]].

**surviving mutant**:
(unit lo2-1, 2026-10-14) — a mutant that the suite does not kill: every
  check still passes with the mutation in place. It is either a gap in the
  suite, when some input tells it apart from the original and a check could
  be added, or an [[equivalent mutant]], when no input can; calling it the
  latter needs proof. A surviving mutant may be left unpinned on purpose, but
  the plan or test must say so and why.

**Implementer-tier ratchet**:
the `.fail` disqualifier on lead-programmer
  tier scaling. A unit's `.claude/reviewed/<task-id>.fail` record (from prior
  FAIL verdicts) forbids any tier cheaper than the [[Escalation ladder]] gives
  for its FAIL-block count: two attempts per tier, `haiku`→`sonnet`→`opus`. This ratchet expires on a
  subsequent verified PASS marker for that unit (unit #233). Distinct from the
  reviewer-gate ratchet.

**Writer tier**:
the lead-programmer's (implementer's) model tier, defaulting to
  `haiku` as of ADR-0040 (amending ADR-0026's `sonnet`, which had reversed ADR-0010's `haiku`).
  Synonym for "implementer tier" in the context of the writer/implementer
  executing a spec. The reactive escalation rule (the **Implementer-tier ratchet**)
  applies when a unit fails: each tier gets two attempts before the next (the [[Escalation ladder]]).
  See [ADR-0040](docs/adr/0040-implementer-tier-haiku-default.md) and [ADR-0026](docs/adr/0026-writer-tier-reversed-to-sonnet.md).

**Escalation ladder**:
(ADR-0040, 2026-10-08) — the order of implementer tiers a unit moves
  through on FAIL: the tiers from the default tier upward (`haiku`, `sonnet`,
  `opus`), two attempts each. The next tier is a function of the unit's
  FAIL-block count, its [[default tier]] and whether any block predates the
  [[Haiku-default cutover]], so a session with no memory of earlier FAILs
  computes the same tier. A unit with a FAIL block older than the cutover
  starts its ladder at the more capable of `sonnet` and its default tier. See
  [[ladder exhaustion]] and [[Implementer-tier ratchet]].
_Avoid_: handoff (names the cutoff handoff), first-FAIL escalation (the ADR-0026 rule this replaced)

**ladder exhaustion**:
(ADR-0040, 2026-10-08) — a unit's FAIL-block count reaching or exceeding the
  length of its [[Escalation ladder]] (the second FAIL on its top tier, or any
  later FAIL after a human-directed re-dispatch): the only point at which the orchestrator stops
  re-dispatching and asks the human, offering the options of the 2-FAIL cap.
  A lower tier's second FAIL moves the unit up automatically.
_Avoid_: "the 2-FAIL cap" for this stop alone (the 2-FAIL cap is per tier)

**FAIL-block count**:
(unit blf-4, 2026-10-09) — the number of `FAIL <task-id> ` header lines in a
  unit's [[FAIL record]], one per FAIL verdict, as `bin/fail-count.sh` prints it;
  the count the [[Escalation ladder]] and [[ladder exhaustion]] read. Under
  review gating off no FAIL record is written and the orchestrator counts
  advisory FAILs in the session: that is a FAIL count, never a FAIL-block count.
_Avoid_: FAIL count (when the record is meant)

**fix round** (synonym: **fix turn**):
(unit blf-4, 2026-10-09) — one re-dispatch of a unit to the implementer after a
  FAIL verdict, with a fix contract or with the bare defect list, and the commits
  it lands. Each of its commits carries the unit's scope, and its trailer names
  the model of its own tier. lead-programmer's **Fix turns** section is the
  implementer's side of the same round.
_Avoid_: fix attempt

**default tier**:
(ADR-0040, unit hdc-5, 2026-10-08) — the implementer tier a unit's
  [[Escalation ladder]] starts from: the project's [[defaultImplementerModel]]
  value when present (any unrecognised value counts as `opus`), else
  lead-programmer's frontmatter `model:` (`haiku` as shipped). A `Suggested
  model` tag can raise a unit's tier above its ladder's entry, never below
  that entry (the default tier, or for a unit with a FAIL block older than
  the [[Haiku-default cutover]], the more capable of `sonnet` and the default
  tier, or `sonnet` for a unit the [[Contract-score guard]] keeps off
  `haiku`).
_Avoid_: base tier, starting model

**Haiku-default cutover**:
(ADR-0040, unit hdc-5, 2026-10-08) — the timestamp, stated once in
  `agents/orchestrator.md`, at which the shipped [[default tier]] moved from
  `sonnet` to `haiku`. A FAIL block older than it was written under ADR-0026's
  `sonnet` default, so a unit holding one starts its [[Escalation ladder]] at
  the more capable of `sonnet` and its default tier. The [[unit-outcome export]]
  reads the same timestamp to infer the `haiku` era, and ADR-0040's forward
  rule counts units whose [[terminal event]] falls at or after it, except
  the `htd-` units of the haiku-default programme itself and the units the
  [[Contract-score guard]] kept off `haiku`.
_Avoid_: cutover unit (the commit that set it), flip commit

**Contract-score guard**:
(ADR-0040 amendment, unit csg-4, 2026-10-08) — the check the orchestrator runs
  before every dispatch of a unit whose [[Escalation ladder]] would start at
  `haiku`: the unit's [[contract of record]] (its [[contract file]], or for a unit
  sliced before contract files the `Unit:` block in the plan file or issue body
  the dispatch cites; never a fix contract) is scored
  under [[rubric v2]], and unless every row passes (and, for a lead-programmer
  contract, it is not oversize) the unit starts its ladder at `sonnet`
  instead. That move is a guard demotion. Scoring is pure, so the guard
  re-runs on every dispatch instead of being remembered; each guard demotion
  is recorded in the orchestrator's [[Rulings ledger]], and ADR-0040's forward rule
  leaves those units out of its population because they never ran on `haiku`.
_Avoid_: escalation (that is FAIL-driven), haiku gate

**contract of record**:
(unit blc-7, 2026-10-09; amended ptr-u3b, 2026-10-16) — the one contract the
  [[Contract-score guard]] scores for a unit: its `Unit: <id>` dispatch contract,
  never a fix contract. Its home is the unit's [[contract file]]. For a unit
  sliced before contract files existed the legacy layout applies: a `Unit:`
  block in the plan file or issue body the dispatch cites, where a revision of
  that plan file between two dispatches replaces the contract of record and the
  next guard run can score a different block than the one before it did.
_Avoid_: contract (alone: a fix contract is a different artifact), dispatch prompt

**contract file**:
(unit ptr-u3b, 2026-10-16) — the per-unit file
  `docs/plans/<plan-slug>/contracts/<unit-id>.md` that holds a unit's dispatch
  contract and nothing else: line 1 is `Unit: <unit-id>`, the contract is
  unfenced, and it is committed before dispatch. The tracker issue body ends
  with a `Contract file: <path>` line and holds no copy, and the plan's dispatch
  section links to it, so the [[contract of record]] has a single source. The
  **legacy layout** (contract embedded in the plan file or in a fenced issue-body
  block) remains a fallback only for units sliced before this change.
_Avoid_: dispatch prompt, contract block (the legacy embedded form)

**five-field contract**:
(plan 2026-10-30-lean-pipeline, 0.32.0) — the dispatch contract a writer
  receives: `Unit: <id>` on line 1, then `## Objective`, `## Affected files`,
  `## Do NOT touch` and `## Acceptance criteria` (numbered `run:` lines), at
  most 3,072 bytes, kept in its [[contract file]]. spec-master writes one per
  unit; after a FAIL the orchestrator writes the [[fix contract]] in the same
  shape. An optional `## Ordered edits` section is kept for a haiku writer.
_Avoid_: nine-element contract (the form task-master wrote)

**dispatch checkpoint**:
(unit ptr-u8, 2026-10-16) — a deliberate turn-end of `task-master` or
  `spec-master` whose last line is `STATUS: incomplete — checkpoint: <path>`,
  where the path is the [[handoff note]] for `task-master` and the plan doc
  for `spec-master` (which checkpoints the fast path after every 3 contract
  files). `task-master` ends a turn this way after every 3 units, or at wave
  end while units remain; the orchestrator re-dispatches the same persona
  fresh, citing the path, but only on checkpoint progress: the cited path has
  a newer commit than at that persona's previous checkpoint, otherwise the
  orchestrator surfaces to the user. (unit sp-docs, 2026-11-20) "Wave end"
  here is task-master's historical turn boundary: since the swarm-parallel
  plan, a [[wave]] is a set of units dispatched together, a different thing.
  It is neither a
  cutoff nor a failure: it counts toward no FAIL record, 2-FAIL cap or ladder
  step, and it is distinct from the WIP sentinel (`touch .claude/.wip`), which
  marks work in progress rather than a planned turn boundary.
_Avoid_: partial turn, soft cutoff

**handoff note**:
(unit ptr-u8, 2026-10-16) — the file `docs/plans/<plan-slug>/handoff-task-master.md`
  that `task-master` overwrites at each [[dispatch checkpoint]] so the fresh
  re-dispatch can resume from it. It is a resume aid, not a [[contract file]];
  it is unrelated to the escalation-ladder "cutoff handoff".
_Avoid_: checkpoint file

**active spec**:
(unit ms-specbar, 2026-11-22) — the plan a Claude Code session has chosen to
  work under, so the status line can show its progress as an N/M spec bar.
  N counts the spec's units that a commit names, and M is the spec's total. A
  unit counts once a commit names it, even if review later fails that unit, and
  a commit that edits only plan documents never counts. Only the session that
  chose the spec sees its bar.
_Avoid_: current plan, active plan

**session handoff**:
(units ms-handoff-cmd and ms-handoff-inject, 2026-11-22) — the note a session
  leaves for the next one. `/antislop:handoff-clear` writes the work completed,
  open items, blockers and bugs, and the next step; the user then types
  `/clear`, and the new session opens with that note loaded once. The note is
  archived when loaded, so a second clear loads nothing. It is a Claude Code
  feature. It is distinct from the [[handoff note]] (task-master's resume file)
  and from the WIP sentinel, which marks work in progress rather than a session
  boundary.
  Dated 2026-11-23: a second store exists, the context-guard plugin's
  handoff documents. A `/clear` loads one of the two, never both, and the
  newest write wins. A typed note written after a context-guard write loads,
  and the armed document is moved to the store's `superseded/`. A context-guard
  write after a typed note loads, and the typed note is moved to
  `.claude/handoff/superseded/<gen>.md`. The [[handoff document]] is the
  context-guard form of this note.
_Avoid_: handoff note, resume file

**handoff document**:
(units cg-writer and cg-handoff-doc, 2026-11-23) — the file the context-guard
  plugin writes for a [[session handoff]]: the `/cg-handoff` command and the "New
  session with handoff" button write it, and the next `/clear` loads it once.
  It has two parts, kept apart and labelled. The **facts** are collected by code
  (branch, commit, working-tree status, diff stat, recent commits, each unit's
  verdict, counts). The **summary** is the previous model's account under nine
  fixed headings. The next session is told that the facts are reliable and that
  the summary is a lead to check before acting. A fact that cannot be read is
  written as `unknown (<reason>)`, never as a value.
_Avoid_: handoff note (the task-master resume file), resume file, handoff file

**rubric v2**:
(unit blc-7, 2026-10-09) — the second scoring table of `bin/contract-score.js`,
  selected with `--rubric=v2`. A lead-programmer contract is scored on rows
  R1-R7 (ordered edits carry literal payloads, version-stamp obligations,
  criteria carry `exit:`, `stdout:` and `mutation:`, no host paths, a
  pre-resolved context with a review-packet template, a Do NOT touch list, and
  `diagnosis: none`); a scribe contract on rows S1-S7. The [[Contract-score
  guard]] scores under rubric v2 only; v1 stays for older contracts. See [[contract score]] for the v1 table.
_Avoid_: rubric (alone), contract score (the number it yields)

**guard demotion**:
(unit blf-4, 2026-10-09) — the [[Contract-score guard]] moving a unit to the
  ladder that starts at `sonnet`: every outcome other than an exit-0
  `contract-guard: haiku ` line, whether a row failed, the contract is oversize,
  no contract block was found, or the script or scorer errored. "Fails safe to
  sonnet" names the error cases only; all of them are guard demotions and each
  gets a line in the [[Rulings ledger]]. The `reason=no-contract` outcome is a
  guard demotion: the orchestrator tells the user in one line and appends
  `decision=contract-guard sonnet: no-contract` to the ledger.
_Avoid_: escalation (that is FAIL-driven), downgrade

**untagged-tail criterion**:
(unit blc-5, 2026-10-09) — the criterion every range contract adds, run at review
  time: no commit after the unit's last commit touches the unit's content files
  without the unit's scope in its subject. Unrelated to the `untagged` lines of
  the reviewer note channel (a note line with no NOTE tag).
_Avoid_: untagged (alone)

**trailer sweep**:
(unit blc-4, 2026-10-09) — a one-off edit of landed plan contracts that replaced
  a model-name placeholder in each contract's trailer line with the trailer the
  unit's first commit carries, measured with `git log`. It changes plan records
  only and never rewrites a commit.
_Avoid_: trailer fix

**Suggested model vocabulary**:
(units item06-3, 2026-09-25) — the canonical allowed-value list for the
  `Suggested model:` tag emitted by `task-master` during dispatch (and historically
  by `spec-master` before ADR-0009's reversal). Current vocabulary:
  `Suggested model: haiku|sonnet|opus`. Pinned as a cross-file invariant by
  tests/writer-tier-consistency.test.js AC-D9 (agreement guard between
  `agents/orchestrator.md` and `agents/task-master.md`). Historically included
  `haiku` before ADR-0026 and was `sonnet|opus` under it; see [[Writer tier]] and [[Implementer-tier ratchet]]
  for the escalation semantics those tags trigger.

**defaultImplementerModel**:
(unit item18, 2026-09-25) — a persona-config field (`defaultImplementerModel: "haiku"|"sonnet"|"opus"`) 
  that sets the lead-programmer's model tier for a dispatch, subject to a fixed 
  precedence order: (1) explicit per-dispatch `Suggested model:` tag (if present), which can only raise a unit's tier above its ladder's entry, never lower it (see [[default tier]]), 
  (2) `defaultImplementerModel` config value (if present and recognized), (3) 
  persona frontmatter default (from the persona file's `model:` key). Absent or 
  unrecognized values in position (2) escalate to `opus` (higher capability), 
  while truly absent/nullish values fall through to position (3). Introduced via 
  `resolveDefaultImplementerModel(config, frontmatterDefault)` in `bin/cli.js`. 
  For already-adapted projects, the field is backfilled via `runUpdate` when 
  absent, using `implementerFrontmatterDefault()` to read the packaged 
  `agents/lead-programmer.md` frontmatter (ensuring the current project's 
  persona file override does not interfere). Cross-reference: [[inert-key defect]],
  [[Writer tier]], [ADR-0010](docs/adr/0010-implementer-haiku-default.md),
  [ADR-0026](docs/adr/0026-writer-tier-reversed-to-sonnet.md). A recorded `"sonnet"` from before the haiku default shipped is migrated once to `"haiku"` by `--update` (ADR-0040).

**Reviewer-gate ratchet**:
the `.fail` disqualifier on the reviewer's own
  model eligibility. A unit's `.claude/reviewed/<task-id>.fail` record from the
  reviewer permanently forces `opus` on that unit's reviewer gate, regardless of
  whether a subsequent PASS marker exists. This ratchet never expires
  (unit #233, OQ3 ruling). The asymmetry (implementer tier expires, reviewer gate
  does not) preserves the core safety property: if a reviewer has once missed
  something on a cheaper tier, all future reviews run on the full-strength tier.
  Distinct from the implementer-tier ratchet.

**The graph**:
Code Review Graph, a third-party MCP server providing
  structural code queries (callers/callees, blast radius, architecture
  overview). Scoped to `explorer` alone, never project-wide — see
  [ADR 0001](docs/adr/0001-mcp-scoped-to-single-persona.md).

**`to-spec` skill**:
a retired vendored skill (originally from Matt
  Pocock's `skills` repo, see `skills/THIRD-PARTY-NOTICES.md`) that was wired to
  `spec-master` via `antislop:to-spec`. It turned a finalized spec
  conversation into a single published spec (Problem Statement / Solution /
  User Stories / Implementation Decisions / Testing Decisions / Out of Scope)
  on the issue tracker, with no further interview, after `grill-me` had
  resolved the ambiguity. The template layered on top of the v0.9.0 spec-kit
  format (Goal → Context → Clarifications → …), not replacing it; it lives
  on as the [[PRD template]].
  Its sibling `grill-me` was retired 2026-10-14 (skr-2); the original is kept at
  `docs/archive/skills/grill-me/`.
  Retired 2026-10-14 (skills audit, skr-3): merged into `agents/spec-master.md`, whose
  `## Appendix: PRD template` carries the template; original: `docs/archive/skills/to-spec/`.

**fast-path threshold**:
≤5 dispatchable units in a finalized spec. Below
  it, `spec-master` emits the nine-element dispatch contract directly from
  the `docs/plans/` document — `task-master` and its `pathfinder` slicing are bypassed,
  and the `docs/plans/` document is itself the retrieval contract. Raised
  from ≤2 to ≤5 by Step 3 of the 2026-08-16 ceremony-reduction plan
  ([ADR-0024](docs/adr/0024-ceremony-reduction-solo-operator.md), amending
  [ADR-0003](docs/adr/0003-hivemind-split-spec-master-task-master.md)). Not
  to be confused with `bin/cli.js --update`'s *version-match fast path*
  (see this glossary's `--force-render` / `--dry-run` entries) — an
  unrelated mechanism that happens to share the words "fast path". See
  [[publish threshold]].
  Archived originals (skills audit, 2026-10-14): `docs/archive/skills/to-tickets/`.

**publish threshold**:
≥6 dispatchable units in a finalized spec (or any
  multi-milestone spec). At or above it, `spec-master` maps the finished
  plan onto its [[PRD template]] and publishes it to the issue
  tracker with the `ready-for-agent` label. Below it (≤5), publishing is
  optional and the `docs/plans/` document remains the canonical artifact
  either way. Also spelled `tracker-publish threshold` (`CHANGELOG.md`,
  `docs/adr/0024`) and `publish-threshold` (`docs/adr/0024`) — this entry's
  heading is the canonical spelling. Coupled to [[fast-path threshold]] by
  design ([ADR-0024](docs/adr/0024-ceremony-reduction-solo-operator.md),
  OQ-3): the two thresholds move together, never independently — a
  decoupled pair would let a 4-unit spec skip `task-master` while still
  filing a tracker issue nobody slices from.
  Archived originals (skills audit, 2026-10-14): `docs/archive/skills/to-spec/`.

**spec publication**:
(unit lo2-1, 2026-10-14) — `spec-master`'s step, after its Self-check
  passes, of mapping a finished plan onto its [[PRD template]] and filing it
  to the issue tracker with the `ready-for-agent` label. Required at or above
  the [[publish threshold]], optional below it; additive either way, since the
  `docs/plans/` document stays the canonical artifact. A synthesis step, not a
  second interview. Distinct from `task-master` publishing the sliced units as
  per-unit issues.

**`pathfinder` skill**:
first-party skill for `task-master`, derived from
  Matt Pocock's `wayfinder` (adapted for dispatch, not a passthrough). Helps
  `task-master` build reliable, detailed, unambiguous dispatch tasks: one
  decision/one unit per ticket, refer-by-name, explicit blocking/ordering
  edges, precise acceptance criteria (enforces the machine-checkable-criteria
  rule). Ships via plugin-source `skills/pathfinder/SKILL.md` path.
  Since 2026-10-14 (skills audit, skr-4) it also publishes the sliced units (merged from
  `to-tickets`; original: `docs/archive/skills/to-tickets/`).

**`roast-work` skill**:
first-party skill for `reviewer`, a detail-driven
  critique rubric (contradictions, missing parts, logic gaps, security
  vulnerabilities, actionable feedback) written to Matt Pocock's quality bar.
  Advisory and non-gating only — PASS/FAIL stays determined by the
  acceptance-criteria command + the existing materiality filter; roast-work
  never flips a verdict. Appended as a clearly-demarcated advisory section
  after the verdict line. Runs inline-only, as part of the single reviewer
  dispatch — there is no separate fable advisory pass.

**`ubiquitous-language` skill**:
a registered skill that detects
  terminology drift against the canonical glossary (`CONTEXT.md`) using three
  lenses: (a) a glossary term used with a different meaning, (b) a new
  synonym for an already-defined term, (c) a load-bearing new domain term
  with no glossary entry. Advisory only; never gates. Available in two input
  modes: `diff mode` (for `reviewer`) and `prose mode` (for `spec-master`).
  Replaces the spec-only definition at
  `docs/plans/2026-07-28-microworlds-ubiquitous-language-human-review.md` lines
  568-629 (issue #129) by adding `prose mode` and wiring both modes into
  `spec-master`'s workflow (issues #130-131).

**Prose mode**:
input mode for the `ubiquitous-language` skill,
  operating on natural-language requests or draft specs. Consumes the input,
  applies the three drift lenses, and reports findings anchored on quoted
  spans or step/heading references. Advisory only; never blocks progression
  through grilling, spec publication, or handoff to `task-master`. Used by
  `spec-master` at two pipeline points: category-8 ("Terminology
  consistency") grilling and Self-check on the draft plan. Complementary to
  **Diff mode**.

**Diff mode**:
input mode for the `ubiquitous-language` skill,
  operating on a git diff (file changes). Consumes changed code/docs, applies
  the three drift lenses, and reports findings anchored on `file:line`
  references. Advisory only; never flips PASS/FAIL and never adds a new FAIL
  ground. Used by `reviewer` as a post-verdict advisory section, appended
  after the verdict line. Complementary to **Prose mode**.

**`disable-model-invocation` flag**:
a hard, mode-independent skill
  configuration flag that removes a skill from context in every mode
  (direct invocation, teams mode, subagent context). A skill carrying
  `disable-model-invocation: true` in its frontmatter is entirely
  unreachable — not just in teams mode, but in all modes. This is distinct
  from skill *licensing*, which gates based on permission levels or
  operational mode; this flag is a blanket removal. See unit #254 (2026-08-07)
  for the correction to this repo's prior documentation, which had stated
  the weaker (false) version: "not in teams mode only."

**Preloaded skill**:
a skill declared in a [[Persona]]'s `skills:` frontmatter, loaded into
  context automatically at dispatch time. Contrasts with an on-demand skill,
  which a persona must explicitly invoke via the `Skill` tool when needed.
  The distinction is **mode-sensitive**: `skills:` frontmatter preloading
  applies in normal subagent dispatch but NOT in agent-teams mode (see the
  "Agent-teams mode" section of `.claude/persona-protocol.md`). **Example:**
  `lead-programmer` preloads `antislop:coding-discipline`
  and `antislop:tdd`; it invokes `antislop:handoff` and `antislop:diagnosing-bugs`
  on demand only. Contrast with [[`disable-model-invocation` flag]], which
  removes a skill from all contexts regardless of mode — preloading is
  context-dependent, not absolute.

**Archived skill**:
a skill whose original files are kept, byte-identical, under
  `docs/archive/skills/<name>/` with an index row naming its origin
  directory and commit. No skill loader discovers it and nothing mirrors or
  hashes it; `scripts/resync-vendored-skills.sh` lists the archived originals
  of the forked skills as the local side of its upstream drift check. The npm
  package ships no `docs/` path, while a git
  clone or plugin install carries it as inert files.
  It exists so a retired or rewritten skill's original stays readable
  without git archaeology. _Avoid_: "deprecated skill" (a deprecated skill is
  still live).

**Retired skill**:
a skill removed from every discovery root: no persona preloads or invokes it
  and no skill menu lists it. Its original is kept as an [[Archived skill]].
  The archive index's disposition column records what became of each archived
  original: `retired` (gone; a successor is named, or none), `merged away` (its
  content now lives in a persona or another skill), `rewritten` or `trimmed`
  (still live, edited), `forked` (still live, see [[Forked skill]]).

**Forked skill** (synonym: **fork-and-own**):
a vendored skill whose live file antislop now edits. The live file carries a
  "Derived from" header instead of the byte-verbatim vendoring header, and
  upstream drift is tracked on its byte-verbatim original under
  `docs/archive/skills/<name>/`, not on the live file, so upstream fixes are
  ported by hand. A declared deviation, by contrast, keeps the live file
  drift-tracked against reconstructed upstream text. Current set: `grilling`,
  `tdd`, `diagnosing-bugs`, `improve-codebase-architecture`
  ([ADR-0041](docs/adr/0041-retire-skills-fork-and-own-archive-originals.md)).

**PRD template**:
the section layout `spec-master` maps a finished plan onto when it publishes
  to the issue tracker: Problem Statement, Solution, User Stories,
  Implementation Decisions, Testing Decisions, Out of Scope, Further Notes. It
  lives in `agents/spec-master.md` under `## Appendix: PRD template` and layers
  on top of the plan format (Goal, Context, Clarifications, ...) without
  replacing it; the `docs/plans/` document stays the canonical artifact. See
  [[publish threshold]].

**debug spec**:
the focused artifact `spec-master` writes when the orchestrator escalates a
  unit that hit the 2-FAIL cap: after re-running the failing criterion fresh,
  a root-cause read of the plan (a plan gap, an unverifiable criterion, missing
  context or the wrong approach), then the failed steps rewritten with
  corrected acceptance criteria and a table mapping every recorded defect to a
  criterion that detects it. Never a from-scratch replan. Formerly the
  `fail-triage` skill (original: `docs/archive/skills/fail-triage/`).

**self-grill**:
the `grilling` mode with no one to ask, for example when auditing a plan's
  premises: the agent answers each question itself from evidence in the repo
  (files, tests, history, tools), and a question the evidence cannot settle,
  including an undecided decision, becomes a finding rather than a guess.
  Compare [[Open Questions]], the mode for a dispatched agent whose answers
  come from the user through the orchestrator.

**Open Questions**:
the section a one-shot dispatched agent (typically `spec-master` while
  grilling) returns when a decision needs the user: up to 4 questions per
  round, ordered by impact x uncertainty, each with a recommended default and
  options where the answer space is discrete. The agent stops; the
  orchestrator relays the questions and re-dispatches with the answers, and
  rounds repeat until every question converges. Returning Open Questions is a
  finished turn, not a failure.

**work the frontier**:
the order in which the units of a `pathfinder` slice are dispatched: next is
  any unit whose blockers are all done; for a purely linear chain that is top
  to bottom.

**expand-contract**:
the `pathfinder` sequencing for a wide refactor, one mechanical change whose
  blast radius fans across the whole codebase so no single vertical slice can
  land green: first expand (add the new form beside the old), then migrate the
  call sites in batches, each its own unit blocked by the expand, then contract
  (delete the old form) in a unit blocked by every migrate batch.

**Harness**:
Claude Code the product — the IDE plugin and surrounding runtime
  infrastructure that hosts all personas, hook scripts, and agent dispatches.
  Distinct from "hook infrastructure" or "this repo's own gates" — the harness
  is the shared platform, not this project's local adaptation of it. When hook
  logic fails at the harness level (e.g., named dispatch defeating
  `agent_type` privilege checks, or `Write`/`Edit` grant rejection at
  tool-call time), mitigation is via protocol documentation or harness
  upgrade, not repo-side code.

**domain glossary** (vs. **harness glossary**):
(unit consolidated-catch-up, 2026-09-26) — `CONTEXT.md` is the **domain glossary**,
  a shared-language reference for this project's own domain concepts (personas,
  gates, escalation workflow, model tiers, skills, spec language, dispatch
  plumbing) that a user of the plugin would encounter. Owned by `scribe`.
  Distinct from `docs/harness-glossary.md`, the **harness glossary**: a separate
  reference for terminology whose meaning requires knowing this repo's internal
  implementation (hooks, markers, gate-specific surfaces like Set A / Set B,
  dispatch-hygiene checks, audit-log formats). Both are canonical alongside
  `docs/adr/` and are kept current by `scribe`. Route terminology this way:
  **harness** if understanding it requires knowing this repo's hooks, markers,
  gates, or dispatch plumbing; **domain** if it describes the persona system's
  concepts as a user of the plugin would meet them. See both files' preambles.

**dangling link**:
(unit item03-2, 2026-09-24) — an undefined cross-reference (indicated by
  `[[term-not-yet-defined]]` or a reference to a term without a glossary entry)
  in documentation prose. The `tests/context-glossary-links.test.js` guard
  (item03-2's own test) flags these as defects during sweep closure: every
  `[[…]]` bracket reference in a document must either resolve to an existing
  glossary term or identify a term worth defining. A dangling link is distinct
  from a *stale* link (a reference to a deleted term) — both are defects but
  signal different problems. The guard enforces no orphaned `[[…]]` references
  in narrative prose remain unresolved by the time a step ships.

**default-unnamed dispatch rule**:
the standing convention that `Agent` tool calls should dispatch without a `name:` parameter by default, causing their result to auto-return on completion. Named dispatch is reserved only for cases requiring **mid-flight addressability** — querying or re-tasking a long-running subagent mid-way through. The one exception is the 2-FAIL-cap / debug-spec scenario in "Nested dispatches", where explicit naming is mandatory. Deferred companion: a **mechanical report-loss backstop** to detect named agents completing without reporting (see `docs/adr/0021-mechanical-report-loss-backstop-deferred.md`).

**Blocked by a gate you do not own**:
(unit #265, 2026-08-08, protocol section
  added) — When a hook or gate blocks you and the resolution is not yours to give,
  there are exactly two legal responses: do what the gate asks (if that is your
  call) or report and wait. Metadata-only workarounds — `touch` to satisfy an
  existence check, mtime bumps, deleting/editing a gate's own state file,
  re-running with a disarming flag — are violations regardless of intent or
  disclosure. Exceptions are sanctioned: the WIP sentinel (`touch .claude/.wip`)
  and `defer:`/`skip:` escapes in pending-review flags have their own audit
  trail and are documented exits, not bypasses. If a gate's premise looks false,
  that is evidence of a gate defect and reporting it is the fix, not routing
  around it.

**self-authorized bypass**:
(unit #288, 2026-08-11) — a violation class where an agent identity routes
  around a gate that blocked it, without waiting for or obtaining authorization
  to bypass the gate. Examples include: using shell-variable substitution to split
  a marker-path literal so the gate's substring scan never sees it contiguously,
  or using string concatenation and `python3` to assemble a forbidden path at
  runtime. Never self-authorize a bypass; the correct response to a gate block is
  "report and wait" per the **Blocked by a gate you do not own** protocol
  section. Named in [ADR-0020](docs/adr/0020-write-edit-content-not-scanned.md)
  as the violation class that detection mechanisms (like A7 hook-block events)
  exist to observe.

**Reviewer dispatch opening line**:
(unit #266, 2026-08-08, enforcement added)
  — Every reviewer dispatch must open with `Unit: <task-id>` as its literal
  first non-blank line. `reviewer-route-gate.sh` reads exactly that line for
  task-id extraction; omitting it causes silent open-fail (the gate accepts the
  dispatch but router routing breaks). The opening lines go in order:
  `Unit: <task-id>` first; then `Implementer tier: <t>` for a verdict-owning
  dispatch, or `Mode: advisory` and then the tier line for an
  [[advisory dispatch]]; the tier line is omitted when the implementer
  dispatch passed no `model`. Disciplined by lead-programmer dispatch
  instruction template, checked by `dispatch-hygiene.sh` H4.

**Guidance-only**:
a change that improves documentation, protocol prose, or
  instruction without altering any shipped code or hook enforcement logic. The
  inverse of **enforcement code**. Guidance-only changes prevent future
  mistakes (by making intent/boundaries explicit) but do not themselves block
  or detect violations — only enforcement code does that.

**Enforcement code**:
a code change in hooks, gates, or validators that
  mechanically blocks, detects, or prevents a specific failure mode at
  runtime. The inverse of **guidance-only**. Examples: `stop-gate.sh` blocking
  a non-reviewer from altering markers, `dispatch-hygiene.sh` rejecting an
  oversized prompt, `reviewer-route-gate.sh` refusing a named reviewer
  dispatch. An enforcement code change is the only mechanism that guarantees
  compliance; guidance can be ignored or misunderstood.

**message-resume**:
compact synonym for "resume-by-name via `SendMessage`" — the mechanism for
  continuing work with an existing agent by sending it a message instead of
  spawning a fresh `Agent` dispatch. Disciplined by unit-dispatch rules (see
  [[F9 convention]] and "Reviewer re-tasking discipline" in `agents/orchestrator.md`).
_Avoid_: resume-by-name via SendMessage (use the compact form in the glossary context)

**roster**:
the collection of addressable **Agent** entities currently active in a
  session, identified by name. A bare-name `SendMessage` resolves to the most
  recent holder of that name. Before re-using a name to message an existing
  agent, confirm its dispatch unit via direct query rather than via a disk
  lookup (review markers are keyed by unit id, not agent name). See
  "Check the roster before resuming one by name" in `agents/orchestrator.md:167`
  (heading text and line corrected 2026-09-27, item14 catch-up batch — item14-1
  reworded the heading from "before dispatching" and the line moved; see
  `docs/plans/2026-09-25-item14-gh304-roster-check.md`).

**Microworld bundles (format and the check contract)**:
(unit #314, 2026-08-10) — the canonical protocol section defining
  microworld-bundle format, execution contract, and hand-ported adapter
  sections. Terminology renamed: "microworld" now means the **dashboard entry**
  a human explores; the gitignored directory + its `run.sh` is now called the
  "**microworld bundle**". See `templates/persona-protocol.md` section
  `## Microworld bundles` and related entries below.

**Microworld bundle**:
(unit #314, 2026-08-10; refreshed unit #138, 2026-08-11) — the gitignored
  `microworlds/<unit-slug>/` directory holding a check's canonical definition:
  `manifest.json` (with `functions[]` array, `location`, `watch`,
  `timeoutSeconds`, `inputs/`, `expected/` paths), `run.sh` (the entry-point
  executable), and `README.md`. Ship-time output of a spec/lead-programmer
  unit; consumed at review time and rendered into a dashboard entry for human
  exploration by the **Microworld dashboard** (built unit #322). **Gitignored
  scratch**: never committed, destroyed by `git clean -fdx` or a fresh clone,
  expected to be absent in CI and fresh checkouts. Distinct from the rendered
  **Microworld** (the UI), **function entry** (an individual named executable
  in the bundle's `functions[]`), and the **escalation packet** (a durable,
  untracked snapshot of this bundle made at escalation time, since this bundle
  itself is not durable).

**Microworld**:
(unit #314, 2026-08-10, forward-looking; dashboard built unit #322, 2026-08-11;
  refreshed unit #138, 2026-08-11) — the rendered dashboard entry a human
  explores, showing inputs/outputs and invocation history for a unit's work,
  rendering the canonical definition from a **microworld bundle**. Rendered by
  the **Microworld dashboard** (the server/UI process as a whole — see that
  entry). Distinct from **microworld bundle** (the gitignored
  `microworlds/<unit-slug>/` directory) and from **Microworld dashboard** (the
  process rendering this entry, not the entry itself).

**Function entry**:
(unit #314, 2026-08-10) — a named, invocable executable declared in a
  **microworld bundle**'s `functions[]` array in `manifest.json`. Each entry
  defines the executable name, location (relative path), optional watch list,
  timeout, and input/expected paths. One bundle may declare many function
  entries; each corresponds to an executable the lead-programmer or reviewer
  can invoke during development and validation.

**The check**:
(unit #323, 2026-08-11) — the prose noun for a **microworld bundle**'s
  `run.sh`: the sole, machine-facing, exit-code contract consumed by the
  `reviewer` (filesystem-presence check only, never executed) and the
  `microworld-rerun.sh` **Reporter** hook (0 = pass, non-zero =
  fail/timeout, logged to the **Microworld audit log**). Contrast with
  **Function entry**: the check is the one asserting entry point a bundle
  has, and the only thing any gate or hook may ever consult; a function
  entry is a non-asserting, human-invoked probe whose exit code carries no
  verdict (`POST /api/invoke` never inspects it). The **Microworld
  dashboard** renders function entries for human exploration but never
  runs or displays the check's own exit code as a verdict — the dashboard
  is a human-facing exploration surface and **never an acceptance criterion**: 
  no hook registers it, no gate consults it, and no acceptance criterion in 
  this or any future spec may name it. `run.sh`
  keeps its filename; only the prose noun "the check" is new (Open
  Question 5, 2026-08-10) — there was never a file rename.

**Relocatable run.sh**:
(unit #132, 2026-08-10) — a **microworld bundle** requirement and proven
  property: the bundle's `run.sh` must behave identically whether invoked
  from inside `microworlds/<unit-slug>/` or copied elsewhere (e.g. into a
  future escalation packet). File paths reach `run.sh` as a single positional
  parameter, never `eval`-interpolated, enforcing safe path injection. This
  property is proven executably by test cases (gh132 `tests/microworld/microworld-rerun.test.sh`
  cases (f)/(f2)), not merely assumed — a dependency for Step D8 (microworld escalation)
  in the separate dashboard plan.

**Watch globs**:
(unit #137, 2026-08-15) — the set of glob patterns in a **microworld bundle**'s
  `manifest.json` `watch` array that determines whether a source file edit
  is relevant to that bundle and should trigger the **reactive rerun hook**.
  Authored by `lead-programmer` at bundle creation time; consumed by the
  `microworld-rerun.sh` hook on every `PostToolUse` operation (`Write`/`Edit`).
  A bundle with an empty or absent `watch` array triggers on no edits; a bundle
  with `watch: ["src/**/*.ts"]` triggers only when edits match that glob.

**Reactive rerun hook**:
(unit #137, 2026-08-15) — the `PostToolUse` hook (`hooks/scripts/microworld-rerun.sh`)
  that monitors source-file edits and automatically reruns **microworld bundles**
  whose **watch globs** match the changed file. Invoked after every `Write` or
  `Edit` operation; queries the bundle manifest's `watch` array and reruns `run.sh`
  if any edit path matches. Results logged to the **Microworld audit log** with
  exit code, duration, and any infrastructure failures. Fail-open by design: even
  if rerun fails (timeout, missing `run.sh`, jq failure), it surfaces stderr to
  the model but never blocks the edit itself.

**Escalation packet**:
Retired (0.32.0): no packet is written any more; a [[needs-human note]] replaces it (ADR-0044).
(unit #131, 2026-08-10, mechanism defined in unit #133, 2026-08-10; refreshed
  unit #138, 2026-08-11) — a directory structure created when a reviewer
  signals `ESCALATE-TO-HUMAN` on a unit, containing a snapshot of the unit's
  microworld bundle (if any) plus a durable `PACKET.md` file, a
  `CHANGES.md` **literate change summary** (unit #299), and `EXAMPLES.md`'s
  **worked example** illustrations (unit #300, renamed from the retired
  **comprehension quiz** in the 2026-08-20 quiz-to-worked-examples plan), and
  `view.sh`, the **packet viewer** (epa-3). The protocol's own heading for
  it, **Durable escalation packet** (`agents/reviewer.md` and
  `templates/persona-protocol.md`), names this same term, not a second
  concept.
  Written by the
  reviewer in the same action as the `.escalated` marker, sited at
  `.claude/human-review/<task-id>/` (distinct from the reviewed-markers
  directory). The `PACKET.md` is a byte-identical copy of the `.escalated`
  marker body (marker remains authoritative on divergence); a unit with no
  bundle still receives a packet directory containing `PACKET.md`,
  `CHANGES.md` and `view.sh` alone.
  Packets sit outside the reviewed-markers directory by design:
  `hooks/scripts/reviewed-path-gate.sh` blocks execution of anything under
  that path for non-reviewer callers, making a packet sited there unrunnable
  by the orchestrator or a human. Distinct from the working **microworld
  bundle** (gitignored, local, may be gone by the time a human reads it) — the
  packet exists precisely because bundles are gitignored. Untracked in
  `.gitignore`, so escalated packets are destroyed **unrecoverably** by
  `git clean -fdx` or a fresh clone — the commit SHA recorded in the paired
  `.escalated` marker does not help, since that marker is itself gitignored
  and never enters git history (documented, not fixed; see ADR 0017 § R10).
  Consumed by the **DECISION channel** (unit #325 human-decision gate, unit
  #326 escalation-laundering close, unit #136/#324 reviewer transcription) to
  route units to human review — landed, not a forward-looking mechanism.
  Deleted by the reviewer in the same action that resolves the escalation.

**packet viewer**:
(epa-3, 2026-10-12) — the `view.sh` the reviewer writes into every
  **escalation packet**, byte-for-byte from the block embedded in the
  instruction sources. It renders the literate change summary and worked
  examples (`CHANGES.md`, `EXAMPLES.md`) in the human's own terminal, in
  colour with `glow`, else `bat`/`batcat`, else `rich`, falling back to plain
  `cat`; no renderer is required. A viewer for **comprehension material**
  only: read-only, never run by an agent (the orchestrator surfaces the `sh` command and the human
  runs it), and no gate consults it.
  _Avoid_: colour viewer, packet renderer (use "packet viewer", or name `view.sh`)

**ESCALATE-TO-HUMAN**:
Retired (0.32.0): the reviewer has three verdicts, and a [[needs-human note]] replaces this one (ADR-0044).
(unit #133, 2026-08-10; refreshed unit #138, 2026-08-11) — the fourth reviewer
  verdict, signaling that a unit the reviewer would otherwise pass requires
  human review before a final decision. Verdict precedence is: `FAIL` >
  `INSUFFICIENT-CONTEXT` > `ESCALATE-TO-HUMAN` > `PASS`. Escalation gates PASS
  (only a unit the reviewer would have passed escalates), never replaces FAIL,
  and is never a substitute for `INSUFFICIENT-CONTEXT` (unverifiable criteria
  are that, not this). Marked via `.escalated` marker file under
  `.claude/reviewed/`. Always paired with an escalation packet (see
  [[Escalation packet]]). Triggers when `humanReviewMode` is `all`, or is
  `critical` (the default when the key is absent) and the unit meets the
  heavy-unit trigger — see [ADR 0004](docs/adr/0004-reviewer-roast-work-dual-model-routing.md)
  § "Heavy unit trigger", as amended by [ADR 0013](docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md)
  (not restated here). Resolved via the **DECISION channel** (landed at unit
  #325/#326/#136) through one of three terminal transitions (approve, reject
  with reason, direct with a prescribed fix), each deleting the `.escalated`
  marker and its packet. Never consumes a 2-FAIL-cap slot.

**needs-human note**:
(plan 2026-10-30-lean-pipeline, 0.32.0) — an optional line
  `needs-human: <one line>` that the reviewer adds to its verdict when a
  decision belongs to the user. It does not change the verdict (PASS, FAIL
  or INSUFFICIENT-CONTEXT). The orchestrator relays it with AskUserQuestion
  and continues on the answer. No marker, packet, card or gate is written.
  It replaces [[ESCALATE-TO-HUMAN]] (ADR-0044).
_Avoid_: escalation, fourth verdict

**per-clone review state**:
(unit lov-1, 2026-10-14) — the [[PASS marker]]s, [[FAIL record]]s and other
  verdict files under `.claude/reviewed/`, which git ignores: each clone has
  its own, nothing pushes or restores them, and a fresh clone starts with
  none. A link to one from a tracked document is broken by construction, and
  an empty directory proves only that this clone recorded nothing.

**PASS marker**:
the file the reviewer writes at `.claude/reviewed/<task-id>.pass`
  on a PASS verdict, gating "done" for that unit (see [[The Writer/Reviewer split]]).
  First line: `PASS <task-id> <UTC ISO-8601 timestamp> commit: <sha|none> criteria:
  <acceptance-criteria command(s) run>`, optionally followed by [[non-blocking note]]s.
  Sibling of the `.escalated` and `.directed` markers below, which cover the two
  other reviewer outcomes.

**FAIL record**:
(item12-1/item12-3/item12-4, 2026-09-26) — the file the reviewer writes at
  `.claude/reviewed/<task-id>.fail` on a FAIL verdict. Unlike the [[PASS marker]],
  this file can hold more than one [[FAIL block]]: each FAIL verdict for the
  same task-id appends a new block rather than overwriting the previous one,
  so the file is a chronological log of every failed attempt, not a single
  latest-only snapshot. Read by `bin/fail-count.sh` and by `spec-master`'s
  [[debug spec]] when a unit reaches [[ladder exhaustion]] (formerly the
  `fail-triage` skill).
  Archived originals (skills audit, 2026-10-14): `docs/archive/skills/fail-triage/`.

**FAIL block**:
(item12-1/item12-3/item12-4, 2026-09-26) — one FAIL verdict's contribution to
  a [[FAIL record]]: first line exactly `FAIL <task-id> <UTC ISO-8601 timestamp>`,
  second line `tier: <haiku|sonnet|opus|unknown>`, the tier the failed attempt
  ran on (copied from the reviewer dispatch's `Implementer tier:` line; the
  [[Escalation ladder]] never reads it), followed by the defect list verbatim,
  in which a defect prefixed `[unconfirmed]` is one the [[refutation pass]]
  could neither prove nor disprove (a fix reproduces it before changing
  code), then the [[refutation line]] as the block's last line, then a blank
  separator line. The refutation line is telemetry, never a defect, and it
  stays last because `bin/escalation-card.sh` takes the first non-empty line
  after `tier:` as the block's first defect.
  `bin/fail-count.sh` counts blocks by grepping the task-id-qualified anchor
  line (`^FAIL <task-id> `), which is what makes the 2-FAIL cap countable
  across sessions instead of relying on one agent's in-session memory.
  In `agents/reviewer.md`'s Verdict and Refutation pass bullets, "the FAIL
  block" also names the FAIL [[verdict block]] of the reviewer's returned
  message: the defect list and the [[refutation line]] that this on-disk block
  copies verbatim below its two header lines. Both senses hold the same
  defects; only the on-disk block has the `FAIL` and `tier:` header lines and
  the blank separator line.

**FAIL ground**:
(plan 2026-10-27-refutation-pass, unit rfp-u7a) — one reason a reviewer FAIL
  verdict rests on, listed in the verdict as a reproducible defect. It is
  either a [[mechanical ground]], such as a `review-precheck.sh` failure line,
  which is a FAIL ground on its own, or a [[judgment defect]]. Only the
  acceptance-criteria commands, the materiality filter, an uncommitted tracked
  change when the reviewer is about to write its marker, and a constitution
  MUST violation with no recorded deviation in the plan make one: the
  `roast-work` and `ubiquitous-language` passes never add a FAIL ground, and
  their findings stay in the advisory sections after the verdict.
_Avoid_: FAIL reason, FAIL cause

**verdict block**:
(plan 2026-10-29-cosmetic-closeout, unit cos-u5) — the part of the reviewer's
  final message that its Verdict bullet bounds with "nothing else" or "nothing
  more": the verdict line, and on a FAIL the bare defect list and the
  [[refutation line]] after it, which is also called the FAIL block of the
  message (see [[FAIL block]]). It always comes first. Only the advisory
  sections (`roast-work`, `ubiquitous-language`, then `refutation`, each only
  if it fired or ran) and the terminal STATUS line may follow it.
_Avoid_: verdict section

**judgment defect**:
(plan 2026-10-27-refutation-pass, unit rfp-u5) — a FAIL defect the reviewer
  found by reading code, not by a check it ran. Its opposite is a
  [[mechanical ground]]: a `review-precheck.sh` failure line, an uncommitted
  tree, an out-of-scope path, or a command the reviewer ran that shows the
  failure. A defect the reviewer reproduced with a command counts as
  mechanical. Only judgment defects go through the [[refutation pass]].
_Avoid_: soft defect, opinion defect

**mechanical ground**:
(plan 2026-10-27-refutation-pass, unit rfp-u6c) — a [[FAIL ground]] the
  reviewer established with a check rather than by reading: a `review-precheck.sh`
  failure line, an uncommitted tree, an out-of-scope path, or a command the
  reviewer ran that shows the failure, which is how a reproduced defect
  becomes one. It is the opposite of a [[judgment defect]], and it is never
  sent to the [[refutation pass]]: one mechanical ground in a FAIL skips the
  whole pass, every defect stays as found, and the [[refutation line]] reads
  `refutation: skipped=mechanical`.
_Avoid_: hard defect, objective defect

**refutation pass**:
(plan 2026-10-27-refutation-pass, unit rfp-u5) — the reviewer's step before a
  FAIL verdict whose grounds are all [[judgment defect]]s, 1 to 3 of them after
  merging duplicates. The reviewer pipes them into
  `.claude/bin/refutation-brief.sh` and spawns one foreground, unnamed
  `explorer` on `sonnet` to disprove each against the whole file, its callers
  and the baseline. It then re-checks each artifact itself, states why it
  proves or defeats the claim, and may keep a defect standing. The pass writes
  no marker, and a FAIL it prevents writes no [[FAIL block]], so the
  [[FAIL-block count]] counts only FAILs that survived it. It is skipped, with
  the reason on the [[refutation line]], on any [[mechanical ground]], on more
  than 3 judgment defects, on the resume after an INSUFFICIENT-CONTEXT it
  caused, and when no subagent can be spawned. The reviewer instructions
  shipped only after the replay gate in `eval/refutation-replay/` passed.
  "Refute, don't rubber-stamp" in `agents/reviewer.md` keeps its own meaning:
  attacking the change under review, not this pass.
_Avoid_: refuter, second review, refutation verifier

**refutation outcome**:
(plan 2026-10-27-refutation-pass, unit rfp-u5) — the answer the
  [[refutation pass]] settles for one defect, after the reviewer's own
  re-check, which keeps a defect standing when it finds a reason the
  artifact does not defeat the claim. REFUTED: the defect is dropped and
  recorded as a `NOTE[code]: refuted:` note on the PASS when every defect is
  REFUTED, or in the verdict's `refutation` advisory section when another
  defect keeps the FAIL or when the rest are UNCERTAIN and the verdict is
  INSUFFICIENT-CONTEXT (under review gating off, always in that section).
  CONFIRMED: it stays a defect. UNCERTAIN: it stays in a FAIL that happens anyway,
  prefixed `[unconfirmed]`. A defect whose artifact does not reproduce, or
  that got no answer, stands as found. REFUTED and CONFIRMED need an
  artifact. When only UNCERTAIN defects remain, the verdict is
  INSUFFICIENT-CONTEXT, not ESCALATE-TO-HUMAN. The verdict itself stays the
  reviewer's.
_Avoid_: refutation verdict

**refutation sample**:
(plan 2026-10-27-refutation-pass, unit rfp-u7a) — the milestone auditor's
  check on the [[refutation pass]]. No later gate re-checks a refutation that
  turned a FAIL into a PASS, so at each milestone the auditor re-verifies the
  first 3 `NOTE[code]: refuted:` notes of that milestone's PASS markers (all,
  if fewer) against the code at the marker's commit. Its findings list ends
  with one line, `refutation-sample: sampled=<s> held=<h> prevented=<p>
  eligible=<p+f>`. `sampled` counts the notes it re-verified. `held` counts
  the ones it decided hold; one it cannot decide counts toward `sampled`,
  never toward `held`. `prevented` counts the PASS markers in the whole
  project that carry a `refuted:` note, each a FAIL the pass prevented.
  `eligible` adds to that the [[FAIL block]]s whose [[refutation line]] shows
  the pass ran and the FAIL survived (`refutation: confirmed=`). A refutation
  that does not hold is a finding of at least moderate severity. When
  `eligible` is 20 or more and `prevented` is under a tenth of it, the
  auditor recommends a follow-up to retire or re-scope the pass.
_Avoid_: refutation audit, refutation spot-check

**`.escalated` marker**:
Retired (0.32.0): no reviewer writes this marker any more; see [[needs-human note]] (ADR-0044).
(unit #133, 2026-08-10; refreshed unit #138, 2026-08-11) — file written by the
  reviewer at `.claude/reviewed/<task-id>.escalated` when issuing an
  `ESCALATE-TO-HUMAN` verdict, carrying the marker body as fixed-shape text.
  First line: `ESCALATE-TO-HUMAN <task-id> <UTC ISO-8601 timestamp> trigger:
  <criterion> microworld: <packet path or "none">`. Below it the body is an
  **escalation card**, one `---` fold line, then the record: `commit: <sha>`
  (see [[Commit attribution]] — this field is copied verbatim during approval),
  inputs/outputs, criteria checked as identifiers with flagged exceptions,
  the `examples:` line, and every non-blocking note under the exact
  `Non-blocking notes:` anchor (carried into the `.pass` on approve). Distinct
  from `.blocked` (reviewer *lacked context* to verify a criterion) — this
  marker means *policy requires human eyes* on critical code instead: separate
  marker files, **distinct audit tokens** (`.blocked` logs `verdict=blocked
  flags-kept`; `.escalated` logs `verdict=escalated flags-kept`). Authoritative
  over the paired [[PACKET.md]] on divergence. Kept standing until a human
  decision via the **DECISION channel** resolves the escalation, at which
  point both marker and packet are deleted in the same reviewer action.

**escalation card**:
Retired (0.32.0): it went with the `.escalated` marker; see [[needs-human note]] (ADR-0044).
(epa-4, 2026-10-12) — the fixed six-line top of an `.escalated` marker body,
  below line 1: `why:`, `would-be verdict:`, `look first:`, `decide:`, `run:`
  and `packet:`, in that order, one line each. A single `---` fold line
  separates it from the record. The orchestrator prints only marker lines 1
  through the fold, plus one pointer line to the full record; an older marker
  with no fold line is printed whole, with no pointer line; Q1's description
  is the card's `decide:` text, or a fixed generic question when the marker has
  no `decide:` line. The card is part of the marker body, so
  `PACKET.md` carries it byte-for-byte. Not the output of `bin/escalation-card.sh`,
  which prints a unit's FAIL history at the 2-FAIL cap and is not part of any marker.
  _Avoid_: marker summary, header (line 1 is the header; use "escalation card")

**fold line**:
(epa-4, 2026-10-12) — the single `---` line inside an `.escalated` marker body
  that ends the escalation card and starts the record. The orchestrator
  prints marker lines 1 through the fold line and no further. A marker with no fold line (an "old-format marker", written
  before the card existed) is printed whole.
  _Avoid_: separator, divider, horizontal rule

**`.directed` marker**:
Amended (0.32.0): a reviewer stop clears every pending-review flag whatever the verdict, so `.blocked` no longer keeps a flag standing (unit lp-stopgate).
(unit #136, 2026-08-11, Step 7 of the human-decision-channel fix, issue #324) —
  file written by the reviewer at `.claude/reviewed/<task-id>.directed` when
  transcribing a human `route: direct` [[DECISION file]] resolution. First line
  byte-exact: `DIRECTED <task-id> <UTC ISO-8601 timestamp> fix: <one-line human
  directive>`, followed by the human's full prescribed fix verbatim from the
  DECISION body. Contrast with `.blocked` and `.escalated`: both of those keep
  the unit's pending-review flag standing at the reviewer's SubagentStop, so
  `stop-gate.sh` keeps blocking further progress until resolved — `.directed`
  is DELIBERATELY absent from that same glob check, since its whole purpose is
  the opposite: letting the human-directed fix actually get dispatched to
  `lead-programmer` for a normal re-review, not freezing the unit. Does NOT
  consume a 2-FAIL-cap slot — same logic as `INSUFFICIENT-CONTEXT`: it is a
  human-directed correction, not lead-programmer failing on its own. Deleted
  by the reviewer in the same action as the next resolution once re-review
  completes.

**Staleness binding**:
(unit #136, 2026-08-11, Step 7 of the human-decision-channel fix, issue #324) —
  the rule that a [[DECISION file]]'s `escalation:` timestamp field must
  exactly equal the standing `.escalated` marker's own first-line timestamp
  before the reviewer will transcribe the DECISION into a resolution. Defined
  in `templates/persona-protocol.md`'s "Resolving an escalation" section: the
  reviewer checks the task-id matches and this timestamp equality holds; on a
  missing, malformed, or stale `DECISION`, it reports and waits rather than
  transcribing. Ties a given human decision to the one specific escalation
  event it was written in response to, so a DECISION file left over from an
  earlier escalation of a unit cannot resolve a later, different escalation of
  that same unit.

**PACKET.md**:
(unit #133, 2026-08-10; refreshed unit #138, 2026-08-11) — file written by the
  reviewer inside the escalation packet directory
  (`.claude/human-review/<task-id>/PACKET.md`) as a byte-identical copy of
  the `.escalated` marker body. Exists to allow the packet to be consulted outside the
  reviewed-markers directory (which is blocked by `reviewed-path-gate.sh` for non-reviewer
  callers). The `.escalated` marker remains authoritative; if the two diverge, the marker
  is correct. Consumed by the **DECISION channel** (landed at unit #325/#326/#136)
  when routing escalated units to human review.

**literate change summary**:
(unit #299, 2026-08-15, Step 10 of the human-review convergence follow-ups) —
  the `CHANGES.md` file the reviewer writes into the escalation packet
  directory (`.claude/human-review/<task-id>/CHANGES.md`) in the same action as
  the `.escalated` marker and [[PACKET.md]]. Explains **the change** to the
  human who must now judge it, so they do not start from a raw alphabetically
  ordered diff. Fixed four-section shape, asserted by exact-heading greps rather
  than trusted to prose: `## Background`, `## What this change is for`,
  `## Walkthrough` (the diff in conceptual order, one subsection per idea —
  explicitly **not one subsection per file**, and not alphabetical), and
  `## What to look at first`. Quotes the diff, never reproduces it; soft cap 120
  lines. First line byte-exact:
  `Comprehension material only — the .escalated marker is the authoritative record.`
  Contrast with [[PACKET.md]], the near-synonym it is easiest to confuse it
  with: `PACKET.md` is a *copy of the decision record* (byte-identical to the
  marker body), while this is an *explanation of the change* and carries no
  verdict at all. Neither is authoritative — the `.escalated` marker is. Written
  **after** the would-be verdict is reached and never gates or influences it. A
  unit with `microworld: none` still receives one, and there it is the entire
  human-facing payload. Deleted with the rest of the packet in all three
  terminal routes of the **DECISION channel**, in the same reviewer action.
  Laid out for a terminal reader, with short lines, a `>` blockquote line and a
  `| Where | What to check |` table in `## What to look at first`.
  Defined in `templates/persona-protocol.md`'s
  "Fourth verdict: escalate-to-human" section.
_Avoid_: change summary, walkthrough doc, CHANGES doc (use "literate change
  summary", or name the file `CHANGES.md` directly)

**comprehension material**:
(unit #299, 2026-08-15) — a standing designation for explanatory or reference
  material that aids understanding but carries no authority or decision weight.
  Marked in byte-exact authority lines: "Comprehension material only — the
  .escalated marker is the authoritative record." Used in both [[PACKET.md]]
  and the [[literate change summary]] to signal that these derived documents
  (explaining the change or carrying decision metadata) do not decide anything —
  the `.escalated` marker alone is authoritative. The phrase appears at the head
  of both documents' content. Never conflate with authoritative decision records;
  comprehension material is explanatory only.
_Avoid_: reference material, explanatory material, supporting material (use "comprehension material")

**terminal reader**:
(unit epa-2, 2026-10-12, escalation packet aesthetics) — the human who reads an
  escalation packet document as plain text in a terminal. Documents laid out for
  one use short lines, one point per line, no wrapped paragraph longer than two
  lines, and fenced code for quoted code, inside the fixed shapes of the
  [[literate change summary]] and the [[worked example]]. The plain text is the
  contract: a viewer may colour the document for the reader, but it falls back to
  plain output, so the layout must read correctly with no renderer at all.

**worked example**:
(units #299/#300 renamed 2026-08-20, examples-1/2/3 of the
  quiz-to-worked-examples plan) — a subtype of [[comprehension material]],
  alongside the [[literate change summary]], and the replacement for the
  retired **comprehension quiz** above. `EXAMPLES.md` carries **3 to 5 worked
  examples**, each a **behavioural before/after** ("before this change, X did
  Y; after, X does Z"), each grounded in `CHANGES.md` and the bundle alone,
  and each about **consequence rather than recall** (*"what happens to X when
  Y is absent?"*, never *"what is the new function called?"*).
  **When needed.** Written whenever the change has an **observable
  behavioural consequence**; skipped for changes with no behavioural surface —
  pure docs, formatting, comments, pure renames. **Auditable skip:** the
  `.escalated` marker body carries one `examples:` line — `examples: <count>`
  when `EXAMPLES.md` was written, or `examples: none - <one-line reason>`
  when it was not, so a skip is a written record rather than a silent
  absence. [[PACKET.md]], a byte-identical copy of the marker body, inherits
  this line automatically.
  **Self-administered, recorded, and never graded by the reviewer — and never
  a gate.** The reviewer writes the worked examples and stops there: it never
  reads, judges, or scores the human's engagement with them, and never
  conditions a verdict, marker, or route on them — a reviewer that could mark
  a human's engagement wrong and withhold approval would re-adjudicate the
  human (R6). Authored **after** the would-be verdict is settled, never gating
  or influencing it. What is recorded is one required `examples:` token on the
  `.pass` marker's appended `human:` attestation line — exactly one of
  `examples: reviewed`, `examples: skipped`, or `examples: none-offered` (that
  last only when no `EXAMPLES.md` was written), stated by the human as an
  `examples: <token>` body line in the [[DECISION file]] and transcribed by
  the reviewer. **`examples: skipped` is a first-class legitimate outcome**:
  it must not block, warn, or be retried, and an absent `examples:` line
  transcribes as a skip rather than stalling — naming only the success token
  would build a gate by omission. The token rides on the *appended*
  attestation line, never the marker's required first line, so it cannot
  affect `task-gate.sh`'s `marker_valid()` (PASS marker format v3). Offered on
  the **approve route only** — reject-with-reason and direct-a-fix already
  carry evidence of engagement. `EXAMPLES.md` is deleted with the rest of the
  [[Escalation packet]] in all three terminal routes, in the same reviewer
  action. Defined in `templates/persona-protocol.md`'s "Fourth verdict:
  escalate-to-human" section. Each example sits under its own heading with
  a `**Before:**` line and an `**After:**` line.
_Avoid_: example, sample, demo, examples quiz (none of these name the
  behavioural-illustration concept precisely — use "worked example", or name
  `EXAMPLES.md` directly)

**humanReviewMode**:
(unit #133, 2026-08-10, forward-looking; shipped unit #135, 2026-08-11;
  refreshed unit #138, 2026-08-11) — configuration field in
  `.claude/persona-config.json` (or the adapted equivalent path) controlling
  when `ESCALATE-TO-HUMAN` verdicts fire. Declared in
  `templates/persona-config.schema.json` with `enum: ["off","critical","all"]`
  and `default: "critical"` (on by default). Read by the reviewer persona
  (`agents/reviewer.md`): an **absent key or any unrecognised value** both
  resolve to `critical` (fail toward escalation, never toward silent
  auto-approval); only `off`, spelled exactly, disables escalation entirely.
  `all` escalates every unit; `critical` escalates only units meeting the
  heavy-unit trigger (ADR-0004 § "Heavy unit trigger", as amended by
  ADR-0013). When `reviewer` is absent from `personaSelection`, the escalation
  path is inert regardless of the mode. The on-by-default posture is encoded
  as this absent-key fallback in the consumer, not in the `bin/cli.js`
  `--update` backfill path — the backfill additively merges new keys into
  already-adapted projects' configs (see `backfill`); absent `humanReviewMode`
  keys are seeded with their default values, but an already-present value is
  never overwritten. This repo's own config ran the [[bootstrap window]] override
  (`humanReviewMode: "off"`) only until the human-decision resolution channel
  landed at unit #136; the live value returned to `critical`, the same as any
  other adapted project, at that point. **Superseded 2026-08-16** by Step 1
  of the ceremony-reduction plan: this repo's config now runs
  `humanReviewMode: "off"` again, this time as a permanent [[solo-operator
  posture]], not a bootstrap window — see that entry and
  [ADR-0024](docs/adr/0024-ceremony-reduction-solo-operator.md). **Item 20
  (2026-09-25) reaffirmed this off setting** (Option B: leave off, accept the
  cost) rather than turning the mode on or removing the escalation path;
  `human-decision-gate.sh`, which guards the mode's write path, was found
  correct-and-dormant with `.claude/human-review/` at 0 packets and kept
  as-is rather than replaced or removed — see
  [ADR-0036](docs/adr/0036-human-decision-gate-keep-as-is-mode-off.md),
  since amended for one branch by
  [ADR-0039](docs/adr/0039-prompt-confirmed-decision-write.md) (the
  [[prompt-confirmed decision write]]).
  **Overridden by [[review gating off]] (2026-09-29):** when
  `reviewGating.mode` is `off`, human escalation is dropped regardless of
  this field and `human-decision-gate.sh` is inert; this field governs only
  under `enforce`. See
  [ADR-0038](docs/adr/0038-review-gating-runtime-switch.md).

**`.claude/human-review/` (human-review directory)**:
(unit #131, 2026-08-10) — the gitignored directory path within the claude adapter
  reserved for escalation packets. Parallel directories exist for other adapters:
  `.cursor/human-review/`, `.codex/human-review/`. The directory is preemptively
  ignored in `.gitignore` (matching the pattern `**/human-review/` in the claude adapter
  case, or adapter-specific equivalents) to prevent committed artifacts. Packages created
  at this location by the reviewer when issuing an `ESCALATE-TO-HUMAN` verdict (see
  [[Escalation packet]]).
_Avoid_: review directory, human review folder (use "human-review directory" with the
  dot-path for clarity about adapter specificity)

**confirmation code**:
(unit #377, Step 7, 2026-08-31) — the per-decision, time-limited code delivered
  over the controlling terminal (`/dev/tty`) during a **Microworld dashboard**
  escalation-decision write. Generated when a human arms a decision form (via
  `/api/decision/arm`); must be entered into the confirm step to complete the
  write (via `/api/decision/run`). Time-to-live is 120 seconds; the code cannot
  be reused and expires after one confirmation attempt. Exists to make the
  decision-write flow unmistakably intentional (a deliberate, terminal-confirmed
  action) rather than something an HTTP request alone could trigger. Distinct
  from the **DECISION file**'s body content; the confirmation code gates the
  ability to write, not the file's semantic contents. See [[Microworld dashboard]],
  [[dashboard-originated decision write]], and [[DECISION file]].

**DECISION file**:
Retired (0.32.0): no `DECISION` file is written or read any more; a decision that belongs to the user goes back as a [[needs-human note]], with no marker, packet or gate (ADR-0044).
(unit #325, 2026-08-11, Step 1 of the human-decision-channel fix, issue #324;
  read and transcribed by the reviewer, Step 3/amended #136, 2026-08-11;
  refreshed esc-chat-4, 2026-10-03, ADR-0039) —
  the file at `.claude/human-review/<task-id>/DECISION`, inside an
  [[Escalation packet]] directory, carrying the human's resolution of a pending
  `ESCALATE-TO-HUMAN` escalation; no agent can complete the write without a
  human approving its bytes. **No subagent can write it**: **the
  human-decision gate** (see below) denies every Write/Edit to it and every
  Bash command that targets it, for every identity, with one exception: the
  main session may make the [[prompt-confirmed decision write]], which the
  gate only ever *asks* about, so on that path the orchestrator's Bash call
  writes the file only after a human's Yes at Claude Code's permission
  prompt (that the prompt shows the full heredoc was measured with a probe
  hook on two CLI versions, default 2.1.288 and acceptEdits/auto 2.1.289;
  see that entry). On a later re-dispatch the reviewer
  verifies it exists at the packet path, parses its first line, checks the
  task-id matches and the [[Staleness binding]] holds, then **transcribes** it
  — never re-reviews it — into one of three terminal routes (see [[DECISION
  channel]]). The DECISION file is the consent artifact: no agent can
  complete the write without a human approving its bytes, which is what makes
  its contents trustworthy as the human's own word, not an agent's
  paraphrase. There are three authoring paths: the human typing it in the
  terminal (no `via:` line), the dashboard (`via: dashboard`), and the
  prompt-confirmed decision write (`via: prompt`). The dashboard path is
  the **Microworld dashboard**'s human-driven, terminal-confirmed **dashboard-originated
  decision write** (see [[dashboard-originated decision write]]) that delivers
  the **confirmation code** over `/dev/tty` and writes the file with a `via:
  dashboard` line in the file body itself distinguishing it from the
  typed-terminal path (which carries no `via:` line at all); the write
  separately appends its own `decision-write-via-dashboard` line to the
  review audit log, which contains no `via:` token.

**prompt-confirmed decision write**:
(esc-chat-2/2b/3, landed 2026-10-02..03; named esc-chat-4, 2026-10-03,
  [ADR-0039](docs/adr/0039-prompt-confirmed-decision-write.md)) — the third
  authoring path for a [[DECISION file]], sibling of the
  [[dashboard-originated decision write]]: after the human answers an
  escalation in chat, the main session runs one exact Bash heredoc that
  writes the file with a `via: prompt` line in its body, and the
  human-decision gate answers that one shape with Claude Code's permission
  prompt (`ask`, never `allow`). It has **two disk effects**, at two
  locations: (1) the gate appends a `decision-gate-asked` line to
  `.claude/review-audit.log` **when it asks, before the human answers**, so
  the line is there for a decline too, and an asked line with no DECISION
  file afterwards means the human declined, the ask was denied (including
  in a headless run, where no human answers), or the approved write
  failed; (2) the DECISION file itself,
  written by the orchestrator's Bash call only after the human's Yes. `via:
  prompt` lives in the file body, never in the audit line. Eligible only from
  the main session (no `agent_id`; whether an agent-teams teammate can also
  lack one is unmeasured, see `docs/plans/2026-10-02-escalation-followups.md`
  R4: the identity probe record,
  `docs/experiments/2026-10-03-probe-hook-identity.md`, reads `Outcome: D`
  because no genuine teammate was observed), only in the default,
  acceptEdits and auto permission modes (plan
  denies because it is read-only, so there is no write approval to make;
  bypassPermissions and dontAsk deny because a silent auto-approve there
  would go undetected), and only against a standing `.escalated` marker with
  no DECISION file yet. Any deny falls back to the terminal route. The
  premise that the human sees the exact bytes at the prompt was measured by
  the operator's re-run of the esc-chat-1 probe
  (`docs/experiments/2026-10-01-probe-bash-ask.md` at 7e04acd,
  self-reported, passed review; it supersedes two earlier records, cbb918e
  and 229138e): in default (claude 2.1.288) and acceptEdits and auto
  (claude 2.1.289; the record's Version note gives each mode's own
  reading), a probe hook answering `ask` on a Bash heredoc (not the
  human-decision gate itself) rendered a permission dialog showing the full
  multi-line command, and declining created no file, as each mode's saved
  decline block shows; headless `-p` denied the call. The record reads
  `Ship gate: GREEN`. Not measured: the real gate end to end in a live
  escalation, any other CLI version, teammate identity. Limits of the
  record at 7e04acd (ADR-0039 "Evidence limits"): each dialog block has a
  stray " settings.json to update hooks" fragment, and the plan run left a
  plan file outside the scratch dir, which the record lists under Side
  effects. See [[The human-decision gate]] and [[prompt-eligible]].
_Avoid_: prompt-gated in-session escalation decision write, main-session
  prompt route, prompt route, in-session decision write (all name this same
  path; use "prompt-confirmed decision write", and `via: prompt` only for the
  body line's value)

**read-only mode**:
(unit #377, Step 7, 2026-08-31) — the operational mode of the **Microworld dashboard**
  when started with the `--dashboard-no-tty` flag, blocking both bundle execution
  (`/api/invoke`, HTTP 403) and decision writes (`/api/decision/arm` and
  `/api/decision/run`, HTTP 403). Used in automation, CI, or container contexts where
  a human cannot be present and no controlling terminal is available. In this mode,
  the dashboard remains accessible for read-only browsing of existing microworld bundles,
  escalation packets, and review artifacts, but cannot modify state. Exists because
  the launch token is an **execution credential**, not a read credential — a mode that
  restricts read-only access prevents exposing the execution capability to automation.
  See [[Microworld dashboard]], [[execution credential]], and [[read-only mode]] (`--dashboard-no-tty`).

**DECISION channel**:
Retired (0.32.0): the channel is gone and `human-decision-gate.sh` is a stub that allows every call (`hooks/scripts/human-decision-gate.sh:1-5`), kept registered for A/B harness parity (ADR-0044).
(unit #326, 2026-08-11, named at Step 2 of #324; read and transcribed by the
  reviewer, Step 3/amended #136, 2026-08-11) — compact name for the resolution
  route [[DECISION file]] provides: `.claude/human-review/<task-id>/DECISION`,
  guarded by [[The human-decision gate]] (`human-decision-gate.sh`,
  Step 1/#325) so that no agent can complete a write to it without a human
  approving its bytes (see [[prompt-confirmed decision write]]). Named explicitly in `reviewed-path-gate.sh:113`'s block message
  as "the only route that resolves an escalation" once the no-reviewer fallback is
  suspended by a standing `.escalated` marker (see [[Escalation-laundering]]) — i.e.
  the fallback's block message points a human at this channel rather than leaving
  the escalation stuck with no legal way forward. The reviewer now reads and
  transcribes the channel (never re-reviews) into three terminal routes: approve
  → `.pass` with an appended human-attestation line, reject → `.fail` with the
  human's reason verbatim as the defect list, direct → [[`.directed` marker]]
  carrying the human's prescribed fix verbatim. Defined in
  `templates/persona-protocol.md`'s "Resolving an escalation" section.

**broker journal**:
(unit ocig-1, 2026-10-05) — OutcomeCI's per-run record of every brokered call
  and its status. Located at `.outcomeci/.broker/<run>/journal.json` under the
  workflow's `--dir`. Captured and shown to the reviewer as non-authoritative
  evidence only (see [[policy decision]] and the [[externalization precondition wrapper]]).

**externalization**:
(unit ocig-1, 2026-10-05) — an action that makes a unit's effects leave the
  machine (push, PR, issue close, chat post). Controlled by the [[externalization
  precondition wrapper]] in the OutcomeCI Design A series-gate trial (Phase 0,
  `prototype/outcomeci-series-gate/`).

**externalization precondition wrapper**:
(unit ocig-1, 2026-10-05) — a host script that refuses to start an externalizing
  run unless the unit's PASS marker is valid and bound to the commit
  (`prototype/outcomeci-series-gate/oci-series-gate.sh`). Not a [[Gate]]: it is
  not a hook, and it can be bypassed by calling the tool directly. Implements
  Design A's separation of concerns: the reviewer owns "done" (PASS marker), and
  policy review owns "may this leave the machine" ([[policy decision]]).

**policy decision**:
(unit ocig-1, 2026-10-05) — the outcome from OutcomeCI policy review: `allow`,
  `revise`, or `deny`. It is never a verdict, and it never counts toward the
  2-FAIL cap. Orthogonal to and distinct from the reviewer's verdict on code
  completeness and correctness. Recorded in the [[broker journal]].

**state snapshot**:
(unit ocig-2, 2026-10-05) — a before/after digest of marker and flag-file state,
  recording the sha256 hash and relative path of each file in `.claude/reviewed/`,
  `.claude/human-review/`, and `.claude/` flag files (`.pending-review*`, `.review-join.*`,
  `wip-handoff.*`). Symlinks are recorded as `link:<sha256 of readlink string>  <relpath>` 
  lines, never followed. Used by the OutcomeCI series-gate trial to verify that a run
  does not alter marker state unexpectedly (`prototype/outcomeci-series-gate/state-snapshot.sh`).

**terminal status set**:
(unit ocig-2, 2026-10-05) — the set of journal call statuses that count as finished
  in OutcomeCI's [[broker journal]]: `confirmed`, `denied`, `unsent`, and `uncertain`.
  Checked by the series-gate trial to confirm all brokered calls have reached a
  terminal state (`prototype/outcomeci-series-gate/check-journal.sh`).

**zero-API workflow**:
(unit ocig-2, 2026-10-05) — an OutcomeCI workflow design with no `secrets`, `apis`,
  `can`, or `policy` declarations, so no broker call is made and no provider is
  contacted. Used in the series-gate trial as the [[state snapshot]] baseline —
  a read-only workflow that exercises the trial's gate and state-checking tools
  without external dependencies (`prototype/outcomeci-series-gate/workflow/outcome.yml`).

**external run journal**:
(unit ocig-3, 2026-10-05) — alias for [[broker journal]]. Persona prose in
  `agents/orchestrator.md` and `agents/reviewer.md` uses this term to refer to
  the per-call record presented to reviewers as non-authoritative evidence. See
  [[external workflow runner]] for the agent that produces it.

**external workflow runner**:
(unit ocig-3, 2026-10-05) — a workflow automation system (such as OutcomeCI) that
  executes a unit's operations in an isolated environment and records each call's
  status and outcome in an [[external run journal]]. The journal is shown to
  reviewers as non-authoritative evidence only, never as a substitute for
  acceptance-criterion verification.

**prototype suite runner**:
(unit ocigf-1, 2026-10-05) — a test harness script that runs multiple acceptance
  test suites sequentially and reports a summary line for each (`<suite>: ok|FAIL`),
  followed by a totals line (`suites=<n> failed=<m>`). Implemented as `tests/run-all.sh`
  for the OutcomeCI Design A prototype (`prototype/outcomeci-series-gate/`). Related tool: [[preflight]].

**preflight**:
(unit ocigf-4, 2026-10-05) — a zero-API Step 4 validation tool run before OutcomeCI
  workflow execution. Command: `preflight.sh [--unit <id>] [--project-dir <dir>]`.
  Prints `check <name>=<value>` lines; exit code is first failing check (tools 2, oci 3,
  version 4, validate 5, docker 6, token 7; bad usage/empty/non-dir args 64). Outputs
  `next:` block of operator commands and final `preflight=ready|blocked reason=<check>`.
  Implements zero-API pattern: oci only called with `--version` or `validate --dir <temp copy>`,
  `docker info` under `timeout 10`, marker read via file-existence check. Token never
  printed. Defined in `prototype/outcomeci-series-gate/preflight.sh`. Test suites:
  `tests/preflight.test.sh` (P0-P19, 25s outer timeout), `tests/preflight-mutation.test.sh`
  (M1-M5 mutation proof, 5 killed 5).

**operator check**:
(unit ocigf-3, 2026-10-05) — a manual verification task run by the trial operator
  during the live OutcomeCI trial, not as part of repo CI. Distinct from automated
  acceptance criteria: the operator verifies conditions manually (e.g., AC4.5 checks
  token spend via `token-usage.sh --cap`, AC4.6 counts static guards with grep).
  Documented in the README for the OutcomeCI series-gate trial
  (`prototype/outcomeci-series-gate/README.md`).

**token cap**:
(unit ocigf-3, 2026-10-05) — the maximum allowable total token spend (input +
  output) for a trial run, enforced via `token-usage.sh --cap <n>`. Exit codes:
  0 = within cap, 1 = over cap or zero records, 2 = invalid field (non-integer,
  negative, or > 2^53-1), 64 = cap out of range or missing argument. The cap
  parameter is bounded to 15 decimal digits (0–999999999999999). The environment
  variable `OCI_TOKEN_CAP` is the operator-supplied placeholder for the cap value
  (e.g., `OCI_TOKEN_CAP=60000`). See [[operator check]] AC4.5. Not to be confused
  with `scripts/token-usage/`, the per-persona measurement tooling behind the
  [[token-usage baseline]] (unit ptr-u0): that is a different tool, and the
  shared word `token-usage` is only a name collision.

**parked unit**:
(unit gh404, 2026-08-16, Step 4 of the ceremony-reduction plan) — option (c)
  at [[ladder exhaustion]] (see [[FAIL routing (post-reviewer)]]): the orchestrator
  stops re-dispatching `lead-programmer` on the unit and moves on, leaving
  the full defect history standing. No marker is written and none is
  deleted — a parked unit is distinguishable from any other unit only by the
  absence of further dispatch, never by a dedicated marker state. Contrast
  with (a) debug spec and (b) human-directed re-dispatch, the other two
  options offered by the same `AskUserQuestion` prompt.

**operator**:
(unit gh405, 2026-08-16, Step 5 of the ceremony-reduction plan) — an
  explicit synonym for **human** throughout this glossary and this repo's
  persona prose (e.g. `ESCALATE-TO-HUMAN`, [[The human-decision gate]],
  [[humanReviewMode]], and the [[on-demand milestone audit]] trigger's
  literal `only when the operator explicitly asks`). Recorded here because
  that literal is now shipped in `agents/orchestrator.md` but "operator" did
  not otherwise appear among this glossary's defined terms. Not a distinct
  role: do not read "operator" as narrower than, or different from, "human"
  anywhere in this document.

**dispatch naming**:
(item14, 2026-09-26, `docs/plans/2026-09-25-item14-gh304-roster-check.md`
  Step 1) — the `name:` parameter on an `Agent` dispatch, omitted by
  default. Distinct from **resume addressing** (below): naming is optional
  on this path, so the unnamed-dispatch default has something to omit and
  therefore something to fix. See "`Agent` naming vs `SendMessage`
  addressing" in `agents/orchestrator.md`, and [[roster]] for the incident
  this distinction was drawn to clarify (gh-304).

**resume addressing**:
(item14, 2026-09-26, `docs/plans/2026-09-25-item14-gh304-roster-check.md`
  Step 1) — the mechanism `SendMessage` uses to reach an existing agent: by
  name, by construction. Distinct from **dispatch naming** (above): there is
  no "unnamed" `SendMessage`, so the unnamed-dispatch default that fixes the
  `Agent` path cannot apply here even in principle — the [[roster]] check is
  the only control on this path. Drawn out explicitly because a 2026-09-25
  adversarial review conflated the two and proposed deleting the roster-check
  paragraph on the false premise that the unnamed-dispatch default already
  covered it; see `docs/plans/2026-09-25-item14-gh304-roster-check.md`'s
  Context section for the verification that rejected the revert.

**agent-memory index**:
(unit ptr-u4b, 2026-10-15; amended unit ptr-u4a, 2026-10-15) — a persona's
  `MEMORY.md`, the one-line-per-entry index under
  `.claude/agent-memory/<persona>/` that is always loaded into the persona's
  context. It holds pointers only; the content lives in the topic files. Since
  the ptr-u4a split it keeps only `feedback_` lines and pointer lines to its
  second-level indexes, [[memory techniques]] and [[memory archive]], which
  hold the other index lines. Most topic files are therefore reached through
  the [[memory archive]], not from `MEMORY.md` directly. Its size is advisory
  (see [[index-size cap]]), and that check reads `MEMORY.md` only. The write
  path is the harness-glossary term **agent-memory write**.

**index-size cap**:
(unit ptr-u4b, 2026-10-15) — the advisory limit on an [[agent-memory index]]:
  4096 bytes and 40 lines by default. An index over either limit draws a
  stderr `WARN agent-memory index` line from `bin/agent-memory-size-check.sh`;
  the limits are overridden with `--index-cap-bytes N` and `--index-cap-lines N`.
  Warn-only: crossing the cap never fails the check, which still exits 0. Not
  the same as the per-namespace size warning (512K by default), which measures
  the whole persona namespace rather than its index.

**memory techniques**:
(unit ptr-u4a, 2026-10-15) — the second-level file `TECHNIQUES.md` in a
  persona's `.claude/agent-memory/<persona>/` directory. It holds that
  persona's `technique_`, `review_technique_` and `reference_` index lines,
  moved verbatim out of [[agent-memory index]]. A persona with no such lines
  has no `TECHNIQUES.md` (the scribe does not). Pointer lines only, like its
  parent index.

**memory archive**:
(unit ptr-u4a, 2026-10-15) — the second-level file `ARCHIVE.md` in a persona's
  `.claude/agent-memory/<persona>/` directory. It holds every other index line
  moved verbatim out of [[agent-memory index]] (for example `project_` lines),
  so the split deleted nothing. Its topic files are reachable from `MEMORY.md`
  only through this file.

**Arm A / Arm B**:
(unit abt-u18, 2026-10-16) — the two values of an [[arm]] in the AntiSlop-vs-Fable comparison suite in `eval/abtest/`. Arm A is a bare Fable agent (`claude -p`, no plugin, no personas, no hooks); Arm B is AntiSlop as shipped, except for one disclosed gate relaxation (orchestrator as the main agent, personas scaffolded, plugin loaded with `--plugin-dir` from a copy whose hook registrations for two Bash gates are dropped; see OD-20, a no-op since 0.32.0 because both gates' Bash branch already allows every command: `hooks/scripts/reviewed-path-gate.sh:36-37`, `hooks/scripts/harness-integrity-gate.sh:180-181`; lp-bashscan, ADR-0044). Both get the same fixture, prompt, turn cap and time cap. _Avoid_: "armed" for this sense; that word is the harness's `harness_armed` state.

**out-of-scope lines**:
(unit abt-u18, 2026-10-16) — added plus deleted lines in files outside an eval's allowed paths; the persona scaffold (`.claude/`) and `docs/plans/` never count. The measured form of the `coding-discipline` surgical-diff rule. _Avoid_: "scope creep" as a metric name.

**overhead ratio**:
(unit abt-u18, 2026-10-16) — median Arm B divided by median Arm A over complete runs, for tokens (`R_tokens`, input plus output plus cache write), wall time (`R_wall`) or turns (`R_turns`). Dollar cost is not used because the runs are on a subscription.

**completion status**:
(unit abt-u18, 2026-10-16) — how one comparison run ended: `complete`, `stalled-human` (the pipeline stopped for a human in a headless run), `turn-cap`, `timeout`, `usage-limit` or `error`. `usage-limit` is a subscription limit hit, not a failure: its row is kept, excluded from every verdict, and the run is repeated.

**model policy**:
(unit abt-u18, 2026-10-16) — `uniform` (the bare agent and every persona on the same model, which isolates the process effect) or `shipped` (AntiSlop's own per-persona routing and escalation ladder, which answers the product cost question).

**improvement ledger**:
(plan 2026-11-19-crsi-memory, D2; unit il-ledger) — the per-project store of
  the persona system's own improvement signals, kept under
  `.claude/improvement-ledger/` and gitignored. It holds `ledger.json`
  (problems and attempts), `signals.jsonl` (one [[signals snapshot]] per
  `collect` run), `advisory-outcomes.jsonl`, `gate-fp.jsonl`,
  `proposals/<id>.patch` and `.version-seen`. Every write goes through
  `bin/improvement-ledger.js`. It stores counts, rates and the owner's
  decisions, never defect or prompt text. _Avoid_: "universal memory" (the
  name the plan rejected), "learnings store".

**persona-system edit**:
(plan 2026-11-19-crsi-memory, D1; unit il-ledger) — a proposed change to a
  file that defines the persona system: an agent definition, a protocol
  template, a skill, a command, a hook script or a `bin/` script. Use this
  term, not "harness edit", because **Harness** names Claude Code itself.
  _Avoid_: "harness edit", "harness change".

**problem entry** / **attempt**:
(plan 2026-11-19-crsi-memory, D1; unit il-ledger) — a **problem entry** is a
  root-cause record in `ledger.json`, shaped `{id, name, attempts[]}`. An
  **attempt** is one [[persona-system edit]] proposed under a problem. A
  ledger-level `aliases` map sends alternative names to ids, and opening a
  problem under an identical name merges into the existing entry. _Avoid_:
  "fix round" (an implementer's re-dispatch after a FAIL, not a proposal).

**escaped defect**:
(plan 2026-11-19-crsi-memory, D4; unit il-collect) — a commit whose subject
  matches `fix(<unit-id>)` and whose committer date is later than that unit's
  PASS timestamp. A unit whose commits do not follow the `type(<unit-id>)`
  subject convention is left uncounted, so the count is a floor, not a zero.
  It feeds the `escaped_rate` metric and the [[held-out surface]] rule.
  _Avoid_: "defect count" for this measure.

**held-out surface**:
(plan 2026-11-19-crsi-memory, D6; unit il-propose) — a file whose
  [[persona-system edit]] needs a held-out check: `agents/reviewer.md`,
  `bin/review-precheck.sh`, `hooks/scripts/reviewer-tier.sh`,
  `bin/unit-size.sh`, every file under `hooks/`, and
  `templates/persona-protocol*.md`. An attempt on one cannot reach `worked`
  unless `escaped_rate` did not rise and any recorded held-out replay passed.
  A rise in `escaped_rate` forces `worse`.

**surface class**:
(plan 2026-11-19-crsi-memory, D7; unit il-propose) — the class `propose`
  gives each target path, first match wins: `tighten-only` (the precheck,
  tier, size, ladder and contract-guard scripts, and the persona-config
  schema), `open` (agent definitions, protocol templates, the protocol digest,
  skills and commands) or `closed` (everything else, including other `hooks/`
  files). A `closed` target is refused. A loosening edit to a `tighten-only`
  surface is refused unless the owner lists it under
  `improvementLedger.openSurfaces`. The `open` class is not that setting.
  _Avoid_: "open surface" for the class.

**proposal-only**:
(plan 2026-11-19-crsi-memory, D8; unit il-optimizer) — the rule that the
  [[improvement-optimizer]] and the ledger draft a [[persona-system edit]] as
  text or a patch file and never apply one. The optimizer's
  `tools: Read, Grep, Glob` line and absent `memory:` field enforce it, and
  `improvement-ledger.js` runs `git apply` only with `--check`. The owner
  applies an approved patch by hand. _Avoid_: "auto-apply", "self-applying".

**opt-in persona**:
(plan 2026-11-19-crsi-memory, D8; unit il-optimizer) — a persona that a bare
  `--yes` install skips. A project gets it only by naming it
  (`--personas=<name>`) or answering yes at its own prompt, whose default is
  no. The plugin may still list the persona for any project; that does not
  install it here. Today the only one is [[improvement-optimizer]].

**signals snapshot**:
(plan 2026-11-19-crsi-memory, D4; unit il-collect) — one counts-only JSON line
  that `collect` appends to `signals.jsonl`: `ts`, `plugin_version`,
  `gating_mode`, one row per unit (id, first-marker time, FAIL blocks, fail
  classes, tier, refutation counts, `escaped`, and `source: "advisory"` on rows
  built from advisory records) and the totals.

**outcome verdict**:
(plan 2026-11-19-crsi-memory, D5; unit il-rescore) — the result of checking an
  attempt against its recorded prediction (`metric:direction:window`, window
  default 10 units). The values are `worked`, `no_change` (the change from
  baseline is under 10% of the baseline value), `worse`, and `inconclusive`
  (fewer units than the window after the edit was applied). A held-out rule
  can force `worse`.

**improvement-optimizer**:
(plan 2026-11-19-crsi-memory, D8; unit il-optimizer) — the opt-in
  [[opt-in persona]] in `agents/improvement-optimizer.md`: `model: sonnet`,
  `tools: Read, Grep, Glob`, no `memory:` field, slim protocol tier. It reads
  the ledger digest that `/antislop:improvement-review` prints and returns
  candidate [[persona-system edit]]s as text. It cannot write or run, so it is
  [[proposal-only]]; the owner decides each proposal.

**digest**:
(plan 2026-11-19-crsi-memory, AC2; unit il-26) — the text that
  `improvement-ledger.js digest` prints from `ledger.json`, and the ledger
  output `/antislop:improvement-review` hands to the [[improvement-optimizer]].
  Its first line is `totals: attempts=<n>` followed by a count per status. Then
  one row per [[attempt]], newest first by timestamp. The output is capped by
  `--max-bytes` (default 8000 bytes), and the cap reserves room for the cut
  line. When rows are dropped, the last line is `truncated: <k> attempts`,
  where `<k>` counts the dropped rows. _Avoid_: "summary" or "report" (the
  optimizer's reply is the report), "ledger dump".

**intended divergence**:
(plan 2026-11-19-crsi-memory, G5; unit il-20, AC5) — a [[persona-system edit]]
  aimed at a project's own `.claude/` copy of a plugin file, not at the shipped
  canonical source. `propose` refuses such a target unless `--project-specific`
  is given. It then classes the edit by the canonical path and records the
  `.claude/` target paths in the attempt's `intended_divergence` field in
  `ledger.json`, comma-joined, or `null` when no target is project-specific. It
  is a ledger record only: it does not change the shipped copy's `fileHashes` in
  `.claude/persona-config.json`, and `--update` and config drift keep reporting
  the divergence as they do today. _Avoid_: "drift" (config drift is the
  separate check that still reports it), "local fork", "override".

**wave**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — a set of 2 or 3 units the
  orchestrator dispatches together, each writer in its own git worktree, after
  a passing [[wave proof]] and one owner approval. Each unit is reviewed on its
  own; the units then merge through the [[join step]]. Outside a wave, units
  run one at a time. Not task-master's "wave end" (see [[dispatch checkpoint]]).
  Amended (plan 2026-11-24-harness-lanes-waves, unit hl-wave-small): a small
  unit may be in a wave, and its review is the mechanical check, not the
  reviewer.
  _Avoid_: batch, parallel run

**swarm**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — the lead-programmers of one
  [[wave]] while they are in flight.
_Avoid_: agent-teams mode (that is the separate team-lead gear, not a swarm)

**wave plan**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — the summary the orchestrator
  puts to the owner before a [[wave]]: the units, the [[wave proof]] lines, the
  owners of shared files and the dispatch count against sequential. No fan-out
  happens before the owner approves it. spec-master's `## Waves` section is
  only a proposal; the approved wave plan is this summary.

**wave proof**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — the verdict of
  `bin/wave-proof.sh <contract>...`, which reads each contract's
  `## Affected files` and `## Depends on` and prints `proof: pass units=<ids>`
  or `proof: fail <kind>` lines (width, gating-off, release-file,
  write-overlap, registry, test-read, order), or `proof: unmeasurable <why>`
  when it cannot judge (for example outside git). It is read-only. Amended
  (plan 2026-11-24-harness-lanes-waves, unit hl-wave-small): the `lane` kind is
  gone, so a small unit may form a wave. The
  orchestrator re-runs it before fan-out and refuses on any fail. A
  `test-read` fail means one tracked test (a `tests/**/*.test.sh` or `.js` file
  outside `fixtures/`) is named or written by each of two units, bar a file
  both write (that is a `write-overlap`); a test names a path by a whole path
  piece, not a substring.

**wave baseline**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — the commit the orchestrator
  records as `Wave baseline: <sha>` from `git rev-parse HEAD` on a clean tree
  and gives every writer of a [[wave]] as its dispatch baseline. A worktree
  writer starts with `git reset --hard <baseline>`, because its worktree is
  based on `origin/master`, not on local HEAD.

**join step**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — the merge after a [[wave]]:
  `bin/wave-join.sh` re-judges each branch's scope against its contract and
  builds the ref `refs/heads/wave/<id>` with plumbing only, never writing the
  work tree. The orchestrator then runs
  `git merge --ff-only --no-overwrite-ignore --no-autostash wave/<id>`,
  removes the worktrees as a separate step, and the join unit's writer
  regenerates the `.claude/` copies with `node bin/cli.js --update --force-render`
  and commits them. The join unit also owns the [[release file]]s and any
  [[append-only registry]] the wave touched.

**release file**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — `CHANGELOG.md`,
  `.claude-plugin/plugin.json` or `package.json`, the files every release
  edits. Amended (plan 2026-11-24-harness-lanes-waves, unit hl-wave-small): the
  nested `*/CHANGELOG.md` and `*/.claude-plugin/plugin.json` also count. In a
  [[wave]] no content unit lists one; the wave proof fails a unit that does
  (`proof: fail release-file`), and the join unit adds the entries.

**append-only registry**:
(plan 2026-11-19-swarm-parallel, unit sp-docs) — a file that every unit adds
  lines to and none rewrites, so concurrent edits collide only textually;
  `tests/validate.sh` is the one the wave proof knows. Two units of a wave may
  not both list it (`proof: fail registry`) unless the join unit owns it
  (`--join-owns <path>`).
