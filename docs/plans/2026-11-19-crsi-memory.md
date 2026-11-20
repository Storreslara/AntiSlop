# crsi-memory: improvement ledger and proposal-only optimizer

Date: 2026-11-19. Status: approved 2026-11-19; all units landed. Appendix (scorecard, Clarifications, constitution check, Self-check, PRD mapping): `appendix.md`.
Inputs: `open-questions.md` (owner answers 2026-11-19), `paper-notes.md`, `optimizer-edit-catalog.md`.
Canonical location: this file. Supporting notes, the appendix, contracts and criteria scripts live under `docs/plans/crsi-memory/`.

## Goal

Give every Antislop project an **improvement ledger**. It records signals the harness already produces: problems, persona-system edits, their predictions, the measured outcomes, and the owner's decisions. A proposal-only **improvement-optimizer** persona reads the ledger and drafts persona-system edits, and the owner approves, rejects or amends each one. Nothing self-applies. No gate changes.

Goal clauses (each maps to a unit criterion; see the appendix CHK items):
- G1. A deterministic collector, built on `scripts/unit-outcomes.js`, writes outcome-style signals per project (U1, U2).
- G2. Each proposal carries a prediction written before the edit, and an observed verdict is computed afterwards (U6, U7).
- G3. Edits to the reviewer, precheck, lanes, gates or shared protocol also need a held-out check the edit cannot move (U6, U7).
- G4. Surfaces are limited to the open set; loosening is refused unless the owner opens that surface (U6).
- G5. Edits target canonical sources; a project-specific edit is recorded as an intended divergence (U6).
- G6. An opt-in user-level store holds outcome-style fields only (U5).
- G7. Under review gating `off`, advisory outcome records go to the ledger, never to `.fail` (U4, separable).
- G8. Each gate has a ledger entry: rationale, should-catch, caught, false positives (U3).
- G9. Trigger is manual, plus a one-time session-start prompt after the plugin version changes (U9).
- G10. The optimizer is proposal-only, provably: it cannot write, edit or run anything (U8).
- G11. Rejected and amended proposals are recorded with the owner's reason (U6).

## Decisions

1. **Terms.** "Improvement ledger", not "universal memory". "Persona-system edit", not "harness edit": CONTEXT.md's **Harness** is Claude Code itself. A **problem** is a root-cause entry, and an **attempt** is one proposal under it, shaped `{id, name, attempts[]}`; a ledger-level `aliases` map sends names to ids (amended 2026-11-19 for il-harden: dropping the paper's `opened` was smaller than adding it).
2. **Ledger location.** The ledger lives per project in `.claude/improvement-ledger/`, which is gitignored and added to `OPERATIONAL_GITIGNORE_PATTERNS` in `bin/cli.js`. Files:
   - `ledger.json`: problems and attempts
   - `signals.jsonl`: one collector snapshot per run
   - `advisory-outcomes.jsonl`
   - `gate-fp.jsonl`
   - `proposals/<id>.patch`
   - `.version-seen`
   Every write goes through one script, `bin/improvement-ledger.js`, which ships to `.claude/bin/` via `BIN_HELPER_FILES`.
3. **Built on unit-outcomes.** `scripts/unit-outcomes.js` is repo-only (`scripts/` is not in package.json `files`). Its `readMarkers` and `failClasses` (with `CLASSES`) move to a new shipped module, `bin/outcome-classes.js`. unit-outcomes then `require`s that module, and its committed 2026-10-06 snapshot must still reproduce byte-for-byte.
4. **Signals are counts and rates only.** A snapshot holds `ts`, `plugin_version`, `gating_mode`, per-unit rows (id, first-marker ts, fail_blocks, fail_classes, tier, refutation counts, `escaped`; advisory-only units too, via il-collectadv) and totals. An **escaped defect** is a commit whose subject matches `^fix\(<id>\)` and whose committer date is later than that unit's PASS timestamp. The overturned count is the number of `*.fail.overturned` files. No defect or prompt text is ever stored.
5. **Outcome verdict.** The rule follows Loop A. A prediction (`metric`, `direction` up or down, `window` in units, default 10) is recorded at `propose` time. The baseline is the metric over the last `window` units before the edit was detected as applied. The observed value is the metric over the first `window` units after it. Verdicts:
   - fewer units than `window`: `inconclusive`
   - |Δ| under 10% of the baseline (relative): `no_change`
   - moved in the predicted direction: `worked`
   - otherwise: `worse`
   Metrics are `fail_rate`, `cap_hit_rate`, `class:<name>`, `refuted_rate` and `escaped_rate`.
6. **Held-out surfaces.** These surfaces are held-out-required:
   - `agents/reviewer.md`
   - `bin/review-precheck.sh`
   - `hooks/scripts/reviewer-tier.sh`
   - `bin/unit-size.sh`
   - `hooks/`
   - `templates/persona-protocol*.md`
   An attempt on them cannot reach `worked` unless `escaped_rate` did not rise and, where recorded, a Loop B replay (`heldout <id> --replay pass|fail`) passed. A rise in `escaped_rate` forces `worse`.
7. **Surfaces and direction.** `propose` classifies every target path:
   Exact lists, checked in this order, first match wins (made exact 2026-11-19 while writing contract il-propose):
   - `tighten-only`: `bin/review-precheck.sh`, `hooks/scripts/reviewer-tier.sh`, `bin/unit-size.sh`, `bin/ladder-tier.sh`, `bin/contract-guard.js`, `templates/persona-config.schema.json`
   - `open`: `agents/*.md`, `templates/persona-protocol*.md`, `templates/protocol-digest.md`, `skills/**`, `commands/*.md` (the contract shape lives in the protocol; there is no separate contract template file)
   - `closed`: everything else, including every other `hooks/` file
   A `.claude/<p>` target is refused unless `--project-specific` is given; it is then classed as `<p>` and recorded as an intended divergence (G5).
   A `tighten-only` proposal must declare `direction: tighten`. `loosen` is refused unless `.improvementLedger.openSurfaces` in persona-config names that surface; when the key is absent, nothing is open. A `closed` target is refused. Direction is *declared* by the optimizer and shown to the owner. It is not proven.
8. **Optimizer form.** This is a persona, not a skill, because a skill runs with its invoker's tools and so cannot prove it never applies an edit. `agents/improvement-optimizer.md` has `model: sonnet`, `tools: Read, Grep, Glob`, no `memory:` field (memory auto-grants Write and Edit), and the slim protocol tier. It returns proposals as text. It is opt-in: `--yes` does not install it; `--personas=improvement-optimizer` or a yes at its prompt does (owner, 2026-11-19). `commands/improvement-review.md` runs `collect` and `digest`, spawns the persona, saves each returned patch, and calls `propose`. `bin/improvement-ledger.js` has no apply path: it uses `git apply` only with `--check`.
9. **Advisory outcomes (separable, U4).** Under `reviewGating.mode: off` only, the reviewer runs `improvement-ledger.js advisory <task-id> PASS|FAIL [--classes <csv>] --tier <t>`; a PASS omits --classes. Class labels only. It writes only `advisory-outcomes.jsonl`. Under `enforce` it is a no-op (exit 0, nothing written). ADR-0038 gets a dated amendment saying `off` now writes this ledger line but still no marker, so the 2-FAIL cap, ratchet and `fail-count.sh` stay unaware of it.
10. **Gates, export, trigger.**
    - **Gates.** The gate table (gate, rationale, should_catch, log source) is a constant inside the script, so it ships with it. `caught` counts lines `<ts> denied|grant-denied hook=<gate>`, or is `null` (unmeasured) when no log line names the gate (il-harden). False positives are only those the owner records via `gate-fp <gate> <ref> --reason`.
    - **Export.** Export is opt-in via `.improvementLedger.export: true`. It goes to `$HOME/.claude/antislop-improvement-ledger/<project-id>.jsonl`, where `<project-id>` is the first 12 hex characters of sha256 of the absolute repo root, and it includes only the fields in D4.
    - **Trigger.** `session-start.sh` adds one context line once per plugin-version change (when the ledger dir exists and `.version-seen` differs from `pluginVersion`) and writes `.version-seen`. `bin/cli.js --update` is unchanged.

Assumptions: rejections and amendments are recorded (owner-confirmed). Escaped-defect detection relies on the `type(<unit-id>)` commit-subject convention; units whose commits do not follow it are uncounted, not zero. A project-specific proposal is recorded as an intended divergence in the ledger only; `--update` and config-drift still report the divergence as they do today.

## Units

Order: U1 → U2 → U3 → il-harden → U4 → il-advpass → il-collectadv → U5 → U6 → U7 → U8 → U9 → U10. U4 needs only U1's code, but its contract's regression criterion expects cases `(il-1)`-`(il-10)`, so it lands at any point after il-harden, or is dropped, without affecting the others (corrected 2026-11-19 in the consistency pass). Every unit edits the same suite and `CHANGELOG.md`, so units run one at a time. Every new check lives in one registered suite, `tests/improvement-ledger.test.sh`. U1 registers it, and later units append cases *above* its `failures > 0` exit. Every unit adds one `CHANGELOG.md` `[Unreleased]` bullet naming its id, with no version bump (P3 is per release). `.claude/` copies change only through `node bin/cli.js --update --force-render`.

Lane is the expected result of `bin/unit-size.sh <id> --contract <path>` run by the orchestrator. `full` follows from a sensitive path. Criteria that only run an existing suite (`tests/validate.sh`, `tests/unit-outcomes.test.js`, the session-start tests) are non-targeted regression gates and carry no mutation line. Every targeted criterion carries one, and each suite case `(il-n)` sits above the suite's `failures > 0` exit so it can fail. Commands that run `bin/cli.js` set `HOME=$(mktemp -d)` so the host's own config cannot satisfy them.

### U1 `il-ledger` (lane full: `bin/cli.js`, `tests/validate.sh`)
Affected files:
- `bin/outcome-classes.js` (new)
- `scripts/unit-outcomes.js`
- `tests/unit-outcomes.test.js` (its era-null cutover test copies the script alone into a temp dir, so it must also copy `bin/outcome-classes.js` to `<tmp>/bin/`; added 2026-11-19 after the lead-programmer hit MODULE_NOT_FOUND)
- `tests/fail-record-refutation.test.sh` (case (d) reads `CLASSES` as text; it must read `bin/outcome-classes.js`; added 2026-11-19 after validate.sh failed on it)
- `bin/improvement-ledger.js` (new: `init`, `validate`, `open-problem`)
- `bin/cli.js` (`BIN_HELPER_FILES` gains both, `OPERATIONAL_GITIGNORE_PATTERNS` gains `{{DOTDIR}}/improvement-ledger/`)
- `.gitignore`
- `tests/improvement-ledger.test.sh` (new)
- `tests/validate.sh`
- `CHANGELOG.md`

Acceptance:
- AC1. `bash docs/plans/crsi-memory/criteria/il-ledger-parity.sh <baseline>` exits 0. It runs `scripts/unit-outcomes.js` from a worktree at `<baseline>` and from HEAD with identical args (`--until=2026-10-06T00:00:00Z`, an empty `--transcripts` dir, `GH_BIN=false`) and `cmp`s the outputs; `node tests/unit-outcomes.test.js` also exits 0. A direct `cmp` against the committed snapshot already fails at baseline (measured 2026-11-19), so it cannot be the criterion. Mutation: change one `CLASSES` keyword in `bin/outcome-classes.js` and it exits 1.
- AC2. The suite prints `OK (il-1)`-`(il-4)`: `init` creates an empty valid ledger; `validate` rejects an attempt missing `predicted`; `open-problem` with an identical name merges and keeps an alias; `validate` rejects any string field over 200 bytes. Mutation: drop the length check and (il-4) FAILs.
- AC3. After `node bin/cli.js --update --force-render` in a temp install, `.claude/bin/improvement-ledger.js` and `.claude/bin/outcome-classes.js` exist and `.gitignore` contains `.claude/improvement-ledger/`. Mutation: drop the `BIN_HELPER_FILES` entry and the file is missing.
- AC4. `bash tests/validate.sh` exits 0.

### U2 `il-collect` (lane small)
Affected files: `bin/improvement-ledger.js` (`collect`), `tests/improvement-ledger.test.sh`, `CHANGELOG.md`.
Acceptance (fixture repo built by the test: synthetic `.claude/reviewed/` and commits):
- AC1. `(il-5)`: `collect` appends one line to `signals.jsonl` whose totals equal the fixture's (3 units, 2 FAIL blocks, 1 cap hit, 1 overturned). Mutation: count `.fail.overturned` as a FAIL and it FAILs.
- AC2. `(il-6)`: a `fix(u1)` commit dated after u1's PASS gives `escaped_defects=1`, and one dated before gives 0. Mutation: drop the date comparison and it FAILs.
- AC3. `(il-7)`: no fixture defect string (`SECRET-DEFECT-TEXT`) appears anywhere under `.claude/improvement-ledger/`. Mutation: copy defect lines into the snapshot and it FAILs.

### U3 `il-gates` (lane small)
Affected files: `bin/improvement-ledger.js` (`gates`, `gate-fp`), `tests/improvement-ledger.test.sh`, `CHANGELOG.md`.
Acceptance:
- AC1. `(il-8)`: `gates --json` lists one entry per distinct `hooks/scripts/*.sh` command registered in `hooks/hooks.json` (set equality, computed with `jq` in the test), each with non-empty `rationale` and `should_catch`. Mutation: blank one rationale and it FAILs.
- AC2. `(il-9)`: a gate with no log source prints `caught: null`, never `0`. Mutation: default to 0 and it FAILs.
- AC3. `(il-10)`: `gate-fp` without `--reason` exits 2 and writes nothing. Mutation: drop the check and it FAILs.

### il-harden (lane small; owner-approved 2026-11-19)
Affected files: `bin/improvement-ledger.js`, `tests/improvement-ledger.test.sh`, `CHANGELOG.md`. Fixes U1-U3 advisory findings: validation throws on null elements, `__proto__` aliases, no validate on load, cwd-relative ledger path, substring `caught` counts, `collect` without git history (`escaped_defects` null).
Acceptance: cases `(ilh-1)`-`(ilh-6)` and `criteria/il-harden-real-logs.sh`, per the contract.

### U4 `il-advisory` (lane full: `agents/reviewer.md`; separable)
Affected files:
- `bin/improvement-ledger.js` (`advisory`)
- `agents/reviewer.md` (one instruction in its review-gating-off paragraph)
- `docs/adr/0038-review-gating-runtime-switch.md` (amendment)
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/agents/reviewer.md` (via `--update` only)

Acceptance:
- AC1. `(il-11)`: under `off`, `advisory t1 FAIL --classes vacuous --tier haiku` appends one line and creates no file under `.claude/reviewed/`; then `bin/fail-count.sh t1` prints `0`. Mutation: write to `.claude/reviewed/t1.fail` and it FAILs.
- AC2. `(il-12)`: under `enforce` or an absent key, it exits 0 and writes nothing. Mutation: ignore the mode and it FAILs.
- AC3. `grep -c 'improvement-ledger.js advisory' agents/reviewer.md` prints `1`, and `grep -c '^## Amendment (2026-11' docs/adr/0038-review-gating-runtime-switch.md` prints `2`.
- AC4. `bash tests/validate.sh` exits 0.

### il-advpass (lane full: `agents/reviewer.md`; owner-approved 2026-11-19)
Affected files: `bin/improvement-ledger.js`, `agents/reviewer.md`, `tests/improvement-ledger.test.sh`, `CHANGELOG.md`. `advisory` PASS takes no class (omitted, `''`, `none`); FAIL still needs one. Acceptance: cases `(ilp-1)`-`(ilp-4)`, per the contract.

### il-collectadv (lane small; owner-approved 2026-11-19)
Files as il-advpass minus `agents/reviewer.md`. `collect` adds rows from `advisory-outcomes.jsonl` (markers win) and a per-row `escaped`. Acceptance: `(ila-1)`-`(ila-4)` and `criteria/il-collectadv-parity.sh`.

### U5 `il-export` (lane small)
Affected files: `bin/improvement-ledger.js` (`export`), `templates/persona-config.schema.json` (`improvementLedger.export`, boolean, default false), `tests/improvement-ledger.test.sh`, `CHANGELOG.md`.
Acceptance:
- AC1. `(il-13)`: with the key absent, `export` exits 0, prints `export: off` and creates nothing under `$HOME/.claude/antislop-improvement-ledger/`. Mutation: default to true and it FAILs.
- AC2. `(il-14)`: with the key true, every exported line's key set is a subset of the D4 whitelist (checked with `jq 'keys'`), and `SECRET-DEFECT-TEXT` does not appear. Mutation: add a `defects` field and it FAILs.
- AC3. `(il-15)`: the file name equals the first 12 hex characters of sha256 of the fixture root. Mutation: use the basename and it FAILs.

### U6 `il-propose` (lane small)
Affected files: `bin/improvement-ledger.js` (`propose`, `decide`, `heldout`), `templates/persona-config.schema.json` (`improvementLedger.openSurfaces`, array, default `[]`), `tests/improvement-ledger.test.sh`, `CHANGELOG.md`.
Acceptance:
- AC1. `(il-16)`: `propose` without `--predict metric:direction[:window]` exits 2. Mutation: make it optional and it FAILs.
- AC2. `(il-17)`: a patch on `bin/unit-size.sh` with `--direction loosen` exits 2 while `openSurfaces` is absent, and is accepted once it holds `bin/unit-size.sh`. A patch on a `closed` path exits 2. Mutation: skip the classification and it FAILs.
- AC3. `(il-18)`: a patch on `agents/reviewer.md` is recorded with `heldout_required: true`. Mutation: drop it and it FAILs.
- AC4. `(il-19)`: `decide <id> reject` without `--reason` exits 2; with it, the decision and reason are stored. `amend` requires `--patch`. Mutation: make `--reason` optional and it FAILs.
- AC5. `(il-20)`: `--project-specific` on `.claude/agents/x.md` records `intended_divergence: ".claude/agents/x.md"`. A canonical path records none.
- AC6. `(il-21)`: after running every subcommand in the fixture, `git status --porcelain -- . ':!.claude/improvement-ledger'` is empty, and the patch target file is byte-identical. Mutation: add `git apply` without `--check` and it FAILs.

### U7 `il-rescore` (lane small)
Affected files: `bin/improvement-ledger.js` (`rescore`), `tests/improvement-ledger.test.sh`, `CHANGELOG.md`.
Acceptance:
- AC1. `(il-22)`: an approved patch that `git apply --check -R` accepts is marked `applied` with `applied_ts`, and an unapplied one stays `approved`. Mutation: test with forward `--check` instead of `-R` and it FAILs.
- AC2. `(il-23)`: for `fail_rate down window 20` with baseline 12/20, after 8/20 gives `worked`, 11/20 gives `no_change`, 16/20 gives `worse`, and 3 post units give `inconclusive`. Mutation: widen the band to 50% (8/20 becomes `no_change`) or drop it (11/20 becomes `worked`) and it FAILs. (Revised 2026-11-19 while writing contract il-rescore: the earlier figures 0.20, 0.48 and 0.70 cannot occur at window 4, where rates are multiples of 0.25.)
- AC3. `(il-24)`: a held-out-required attempt with a falling `fail_rate` but rising `escaped_rate` gives `worse`; `heldout <id> --replay fail` also gives `worse`. Mutation: ignore the held-out rule and it FAILs.

### U8 `il-optimizer` (lane full: `agents/`, `bin/cli.js`, `tests/validate.sh`)
Affected files:
- `agents/improvement-optimizer.md` (new)
- `commands/improvement-review.md` (new)
- `bin/improvement-ledger.js` (`digest --max-bytes`)
- `bin/cli.js` (`OPTIONAL_PERSONAS`, `SLIM_TIER_PERSONAS`, a new `OPT_IN_PERSONAS` that the `--yes` branch skips and whose prompt defaults to no, ADAPT description)
- `tests/validate.sh` (slim-persona loop at about :326)
- `tests/cli-backfill.test.js`
- `tests/improvement-ledger.test.sh`
- `README.md` (persona table)
- `CHANGELOG.md`

Acceptance:
- AC1. `(il-25)`: the frontmatter `tools:` is exactly `Read, Grep, Glob`, `model:` is `sonnet`, and there is no `memory:` line. Mutation: add `Bash` and it FAILs.
- AC2. `(il-26)`: `digest --max-bytes 4000` output is at most 4000 bytes and ends with `truncated: <n> attempts` when it cuts. Mutation: ignore the cap and it FAILs.
- AC3. In a temp dir with `HOME=$(mktemp -d)`, `node bin/cli.js --yes --personas=improvement-optimizer` creates `.claude/agents/improvement-optimizer.md` containing the line `# Shared persona protocol (slim)`, and a bare `--yes` install leaves it out (owner decision 2026-11-19: opt-in only). Mutation: leave the name out of `SLIM_TIER_PERSONAS` and the line is absent; let `--yes` take every `OPTIONAL_PERSONAS` entry and the file appears.
- AC4. `grep -c 'improvement-ledger.js propose' commands/improvement-review.md` is at least `1`, and `grep -hE 'git apply' commands/improvement-review.md agents/improvement-optimizer.md bin/improvement-ledger.js | grep -vc -- '--check'` prints `0`. Mutation: add a bare `git apply` line and it prints `1`.
- AC5. `bash tests/validate.sh` exits 0.

### U9 `il-rescore-prompt` (lane full: `hooks/`)
Affected files: `hooks/scripts/session-start.sh`, `tests/improvement-ledger.test.sh`, `CHANGELOG.md`, `.claude/hooks/scripts/session-start.sh` (via `--update` only).
Acceptance:
- AC1. `(il-27)`: with the ledger dir present and `.version-seen` = `0.1.0` against `pluginVersion` `0.2.0`, the first run's `additionalContext` contains `improvement-ledger: plugin version changed 0.1.0 -> 0.2.0`. A second run does not. Mutation: skip the `.version-seen` write and the second run FAILs.
- AC2. `(il-28)`: with no ledger dir, `additionalContext` contains no `improvement-ledger:` substring and `.claude/improvement-ledger` still does not exist after the run. Mutation: create the dir and it FAILs.
- AC3. `bash tests/session-start-version-direction.test.sh && bash tests/session-start-microworld-status.test.sh` exits 0.

### U10 `il-docs` (lane small)
Affected files: `bin/improvement-ledger.js` (`--help`: one `subcommands:` line built from the dispatch table; added 2026-11-19 while writing contract il-docs, since no earlier unit defined it), `docs/self-improvement-loops.md` (Loop C section, retitle to three loops, and a stale-Loop-A note that `~/seb_claude_setup` is now `~/AntiSlop`), `README.md` (one usage paragraph), `CHANGELOG.md`.
Acceptance (claim-anchored): `bash docs/plans/crsi-memory/criteria/il-docs.sh` prints `6`. It checks six claims, each a grep for a literal from the shipped code:
- the subcommand list, which equals the line `node bin/improvement-ledger.js --help` prints (at least 12 names)
- the `Read, Grep, Glob` tools line
- the `openSurfaces` key
- the export path
- the `escaped defect` definition text in D4
- "never applies"
Mutation: rename one subcommand in the doc and it prints `5`.

## Open Questions

None blocking. Assumption A1 (escaped-defect convention) is listed above for the owner to override.

1. (from CHK21, 2026-11-19) `package.json` ships `agents/`, so the Claude Code plugin loader may expose `agents/improvement-optimizer.md` as the plugin agent `antislop:improvement-optimizer` (the plugin's other personas appear that way) whether or not `--yes` installs it into `.claude/agents/`. Recommended default: accept. The persona has no write or run tools, and opt-in governs only the project install. Alternative: ship its source outside `agents/` (for example a `templates/` file, like researcher), which changes U8.

## Dispatch section

Contracts live under `docs/plans/crsi-memory/`, where the orchestrator dispatches them from. Status is either written (with the lane measured by `.claude/bin/unit-size.sh`) or pending.
- [`contracts/il-ledger.md`](crsi-memory/contracts/il-ledger.md): written, lane full
- [`contracts/il-collect.md`](crsi-memory/contracts/il-collect.md): written, lane small
- [`contracts/il-gates.md`](crsi-memory/contracts/il-gates.md): written, lane small
- [`contracts/il-harden.md`](crsi-memory/contracts/il-harden.md): written, lane small
- [`contracts/il-advisory.md`](crsi-memory/contracts/il-advisory.md): written, lane full
- [`contracts/il-advpass.md`](crsi-memory/contracts/il-advpass.md): written, lane full
- [`contracts/il-collectadv.md`](crsi-memory/contracts/il-collectadv.md): written, lane small
- [`contracts/il-export.md`](crsi-memory/contracts/il-export.md): written, lane small
- [`contracts/il-propose.md`](crsi-memory/contracts/il-propose.md): written, lane small
- [`contracts/il-rescore.md`](crsi-memory/contracts/il-rescore.md): written, lane small
- [`contracts/il-optimizer.md`](crsi-memory/contracts/il-optimizer.md): written, lane full
- [`contracts/il-rescore-prompt.md`](crsi-memory/contracts/il-rescore-prompt.md): written, lane full
- [`contracts/il-docs.md`](crsi-memory/contracts/il-docs.md): written, lane small

Criteria scripts: [`criteria/il-ledger-parity.sh`](crsi-memory/criteria/il-ledger-parity.sh) is written. Running it at HEAD prints `parity: 356 lines`, and a simulated `CLASSES` mutation makes `cmp` differ (both measured 2026-11-19). [`criteria/il-docs.sh`](crsi-memory/criteria/il-docs.sh) is written. At HEAD it prints `0` and exits 1; on a scratch fixture holding all six literals it prints `6`, and six single mutations (a renamed subcommand, an added one, `Bash` in `tools:`, a `memory:` line, a bare `git apply`, `never applies` moved out of Loop C) each print `5` (measured 2026-11-19).

Recommended dispatch, strictly serial: U1 → U2 → U3 → il-harden → U4 → il-advpass → il-collectadv → U5 → U6 → U7 → U8 → U9 → U10.

## Scribe update hint

CONTEXT.md entries (knowledgeWrites is `apply`, but this spawn may not write outside the plan dir): **improvement ledger**, **persona-system edit**, **problem entry / attempt**, **escaped defect**, **held-out surface**, **advisory outcome record** (distinct from **advisory verdict**: the record is the ledger line, the verdict is the reviewer's message), **gate ledger entry**, **improvement-optimizer**. Size-cap note: `tests/plan-size-cap.test.sh` does not check `docs/plans/crsi-memory/contracts/`, because its contract loop needs a date-prefixed folder name; all ten contract sizes were checked by hand on 2026-11-19 (each at most 3072 bytes). The owner chose to leave the test as is.

ADR candidate (all three tests met): "Self-improvement is proposal-only; the optimizer is a tool-less persona", drafted in D8. scribe numbers it.
