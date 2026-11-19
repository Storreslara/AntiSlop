# crsi-memory appendix (10 units)

Companion to `plan.md`. Plan rules require these sections at 6 or more units.

## Clarifications
1. Functional scope & success criteria: Partial
2. Domain entities / data model: Missing
3. User interaction flow: Partial
4. Non-functional attributes (perf, security, scale): Partial
5. External dependencies & integrations: Partial
6. Edge cases / failure handling: Missing
7. Technical constraints & tradeoffs: Partial
8. Terminology consistency: Partial
9. Completion / acceptance signals: Missing

- 2026-11-19 Functional scope & success criteria: Q Which surfaces may the optimizer propose edits to? → A: prompts, protocol block, skills, contract template, memory-to-persona moves, numeric settings tightening only; loosening only for surfaces the owner opens (owner, Q3)
- 2026-11-19 Functional scope & success criteria: Q Where does the optimizer live? → A: plugin script collector on unit-outcomes plus an optional persona, sonnet default; `~/claude_trace` untouched (owner, Q1)
- 2026-11-19 Domain entities / data model: Q What counts as the observed outcome? → A: field proxies plus a pre-edit prediction; held-out check for reviewer, precheck, lanes, gates and protocol (owner, Q2)
- 2026-11-19 Domain entities / data model: Q What is an "escaped defect"? → A (self-resolved): a `fix(<id>)` commit dated after that unit's PASS; units that do not follow the convention go uncounted (plan Assumption)
- 2026-11-19 Domain entities / data model: Q How are a gate's "caught" and "false positives" measured? → A (self-resolved): caught is a log-line count, or null when the gate writes no log; false positives are only those the owner records (D10)
- 2026-11-19 User interaction flow: Q What triggers a run? → A: manual, plus a one-time prompt after a plugin-version change (owner, Q7)
- 2026-11-19 User interaction flow: Q Are rejections recorded? → A: yes, with the owner's reason (owner confirmed the assumption)
- 2026-11-19 Non-functional attributes (perf, security, scale): Q What is the privacy boundary? → A: opt-in user-level store on this machine, outcome-style fields only (owner, Q5)
- 2026-11-19 Non-functional attributes (perf, security, scale): Q Does the optimizer read the whole ledger, as the paper's does? → A (self-resolved): no; `digest --max-bytes` caps what it reads (the paper reports no token cost)
- 2026-11-19 External dependencies & integrations: Q `scripts/unit-outcomes.js` is repo-only, so how is the collector "built on" it in installed projects? → A (self-resolved): extract its marker and class logic into the shipped `bin/outcome-classes.js` (D3)
- 2026-11-19 Edge cases / failure handling: Q What happens under review gating off, which writes no `.fail`? → A: advisory outcome records go to a separate ledger file, never `.fail` (owner, Q6)
- 2026-11-19 Edge cases / failure handling: Q What if too few units follow an edit? → A (self-resolved): `inconclusive` (D5)
- 2026-11-19 Technical constraints & tradeoffs: Q Should the optimizer be a skill or a persona? → A (self-resolved): a persona with `Read, Grep, Glob` only, because a skill inherits its invoker's tools (D8)
- 2026-11-19 Technical constraints & tradeoffs: Q Do edits target canonical sources or a project's copies? → A: canonical; a project-specific edit is recorded as an intended divergence (owner, Q4)
- 2026-11-19 Terminology consistency: Q "Harness" in the request collides with CONTEXT.md's Harness (Claude Code itself). Which term should the plan use? → A: "persona-system edit"; "improvement ledger" replaces "universal memory" (coordinator)
- 2026-11-19 Completion / acceptance signals: Q What proves the optimizer can never apply an edit? → A (self-resolved): tools exactly `Read, Grep, Glob`, no `memory:` line, and no bare `git apply` (U8 AC1, AC4); every subcommand leaves the tracked tree clean (U6 AC6)
- 2026-11-19 Completion / acceptance signals: Q Should the rest of the paper be read before the spec is final? → A: read in full (owner, Q6 of round 0)
- 2026-11-19 Functional scope & success criteria: Q Which exact paths does D7 class as tighten-only, open or closed? → A (self-resolved): D7 was rewritten to exact path lists, checked in order, first match wins; `hooks/scripts/reviewer-tier.sh` is tighten-only, every other `hooks/` file is closed, and a `.claude/<p>` target needs `--project-specific`. First made by the spec writer while writing contract il-propose; the owner confirmed `hooks/scripts/reviewer-tier.sh` as tighten-only on 2026-11-19 (no change to D7).
- 2026-11-19 User interaction flow: Q Should `--yes` install the improvement-optimizer persona? → A: no, opt-in only (`--personas=` or a yes at its prompt), per owner; U8 and contract il-optimizer amended
- 2026-11-19 Domain entities / data model: Q (il-harden) Add `opened` to problems, or amend D1? → A (self-resolved): amend D1; no later contract reads `opened`, so dropping it changes no code
- 2026-11-19 Edge cases / failure handling: Q (il-harden) Where does the ledger live outside a git repo, and what is `escaped_defects` without history? → A (self-resolved): `--project`, else git toplevel, else cwd (keeps cases il-1 to il-10, which run in a non-git temp dir); `escaped_defects` is `null` (unmeasured), never 0
- 2026-11-19 Domain entities / data model: Q (il-harden) Which log lines are a gate's catches? → A (self-resolved): `<ts> denied|grant-denied hook=<gate>` only, read from the writers' printf formats; `asked` and `completed` are not catches. `task-gate.sh` (`task=<id> marker-accepted`) and `microworld-rerun.sh` (`unit=<id> result=`) never name themselves, so both become `caught: null`. Real-log snapshot 2026-11-19: substring counts 1199/864/14/164, field counts 1162/832/null/null
- 2026-11-19 Edge cases / failure handling: Q (il-advpass) Which `--classes` values does a PASS accept? → A: none, omitted, `''` or `none`, stored as `[]` (owner: accept empty classes for PASS); any class on a PASS exits 2 (self-resolved), and FAIL keeps one or more
- 2026-11-19 Domain entities / data model: Q (il-collectadv) How does a unit in both markers and advisory-outcomes.jsonl count? → A (self-resolved): markers win, advisory lines for that id are ignored; advisory rows take `refutation` all zero (as a marker row with no refutation line) and carry `source: "advisory"`, marker rows no `source` key, so a project with no advisory file differs from before only by the new `escaped` key
- 2026-11-19 Domain entities / data model: Q (il-collectadv) Where does per-unit escaped data live? → A (self-resolved, owner to confirm): a per-row `escaped` in il-collectadv, exported via il-export's whitelist; alternative: keep it out of the export, so the user-level store cannot compute `escaped_rate`

## Constitution check (.claude/constitution.md v1.2.0)
- P1 "Verify, don't assume": satisfied. Brief claims were re-measured. U1 AC1 was changed after measuring that a direct snapshot `cmp` fails at baseline.
- P2 "Prefer deterministic scripts over LLM re-derivation": satisfied. Collection, verdicts, classification and export are all done by `bin/improvement-ledger.js`; the persona only drafts text.
- P3 "Version-stamp discipline": satisfied. Each unit adds an `[Unreleased]` bullet. The bump belongs to the release, outside this plan.
- P5 "`tests/validate.sh` is the merge gate": satisfied. U1 registers the suite; full-lane units end on `validate.sh`.
- (SHOULD) P4 "Optional personas degrade gracefully": U8 adds no unconditional reference to `improvement-optimizer` in shared prose. The command names the persona and says to install it if it is absent.

## Self-check
- CHK1: Does every Goal clause G1-G11 map to at least one unit criterion? — PASS (mapping in the Goal list; G11 maps to U6 AC4)
- CHK2: Do D7 and U6 AC2 agree on what happens to a `closed` path? — PASS (both refuse it)
- CHK3: Is the escaped-defect definition the same in D4, D6 and U2 AC2? — PASS
- CHK4: Do D9 and U4 AC1 agree that `fail-count.sh` ignores advisory records? — PASS
- CHK5: Is "proposal-only" backed by a runnable criterion rather than prose? — PASS (U8 AC1, U8 AC4, U6 AC6)
- CHK6: Does every targeted criterion carry a mutation line? — FAIL (missing) — revised in place (U1 AC3, U6 AC4, U7 AC1, U8 AC3 gained one; the Units preamble now names the non-targeted suite gates)
- CHK7: Could U1 AC1 pass or fail independent of the change? — FAIL (ambiguous) — revised in place (a direct snapshot `cmp` already fails at baseline; it is now a baseline-against-HEAD parity script)
- CHK8: Is U9 AC2's "unchanged output" checkable without a baseline capture? — FAIL (ambiguous) — revised in place (now asserts the absence of the substring and of the directory)
- CHK9: Does criterion U1 AC4 (`tests/validate.sh`) still fail under its own `mutation:` line, given unit 262's recorded class host and unit gh317's class vacuous? — PASS (non-targeted gate per the Units preamble; vacuity is covered by the targeted `(il-n)` cases placed above `failures > 0`)
- CHK10: Same question for U4 AC4 and U8 AC5 (`tests/validate.sh`), given units gh413 and gh409 (vacuous, host)? — PASS (same answer as CHK9)
- CHK11: Does criterion U1 AC1 (`scripts/unit-outcomes.js`) still fail under its own `mutation:` line, given unit gh441's recorded class host? — PASS (the parity script pins `--transcripts` to an empty dir and sets `GH_BIN=false`, so host state cannot differ between the two sides)
- CHK12: Does criterion U1 AC3 and U8 AC3 (`bin/cli.js`) still fail under its own `mutation:` line, given unit gh348-4's recorded class host? — PASS (revised to `HOME=$(mktemp -d)`)
- CHK13: Does criterion U4 AC3 (`agents/reviewer.md`, ADR-0038) still fail under its own `mutation:` line, given unit gh307's recorded class vacuous? — PASS (both greps fail at baseline: the reviewer currently has 0 matches and the ADR has 1 amendment, measured 2026-11-19)
- CHK14: Does criterion U4 AC1 (`bin/fail-count.sh`) still fail under its own `mutation:` line, given unit 262's recorded class host? — PASS (the mutation writes `.fail`, so `fail-count` prints 1)
- CHK15: Does criterion U9 AC3 (session-start tests) still fail under its own `mutation:` line, given unit mw-step1's recorded class vacuous? — PASS (non-targeted; U9's targeted cases are il-27 and il-28)
- CHK16: Does criterion U3 AC1 (`hooks/hooks.json`) still fail under its own `mutation:` line, given unit gh418's recorded class vacuous? — PASS (set equality is computed from `hooks.json` at test time, not from a pinned count)
- CHK17: Do the Units order (U4 after U1) and contract il-advisory AC4 (expects `(il-1)`-`(il-10)`) agree on when U4 may land? — FAIL (conflicting) — revised in place (U4 lands after U3; consistency pass 2026-11-19)
- CHK18: Is the `--help` line that U10's claim 1 anchors to defined by any unit? — FAIL (missing) — revised in place (U10 adds `--help`, built from the dispatch table)
- CHK19: Does criterion U10 AC1 (`il-docs.sh`) still fail under its own `mutation:` line? — PASS (scratch fixture: `6`, then `5` under each of six mutations; `0` at HEAD, measured 2026-11-19)
- CHK20: Does any unit add a `require` or `source` to a file that a test copies alone into a temp dir? — FAIL (missing) — revised in place (U1: `tests/unit-outcomes.test.js` copies `scripts/unit-outcomes.js`; it now copies `bin/outcome-classes.js` too. Swept `tests/` for `cp`/`copyFileSync` of every file U1-U10 edit: the only other hit, the `session-start.sh` mutant copy, is safe because U9 adds no `source` and may not touch `hooks/scripts/lib/`)
- CHK21: Does any unit change text that a test reads, greps or pins in a file the unit edits or moves? — FAIL (missing) — revised in place. Hit: U1 moves `CLASSES`, and `tests/fail-record-refutation.test.sh` case (d) reads it from `scripts/unit-outcomes.js` (confirmed: the only validate.sh failure at dcccdcbc); il-ledger now lists the test. Swept 2026-11-19, no break found: U1 `bin/cli.js` `BIN_HELPER_FILES` (awk-read by `tests/escalation-retired.test.sh`), `.gitignore`, `tests/validate.sh` (all pass at dcccdcbc); U4 `agents/reviewer.md` (presence and absence pins in persona-prose-pins, prompt-diet-pins, unit-scope-prose, review-precheck, blast-radius, marker-verify, effort-tier-consistency, orchestrator-model; the change is one added sentence, so pins hold provided it avoids their `hasnot` phrases; the Cursor and Codex reviewer ports are hand-synced, with no parity test, and stay untouched by design), ADR-0038 (no test reads it); U5/U6 schema (tests pin only `knowledgeWrites`, `defaultImplementerModel`, `orchestratorModel` and JSON validity); U8 new `agents/` file (validate.sh frontmatter loops need `name:` and `description:`; `effort:` must be valid if set; slim personas need no protocol-matrix row; `tests/escalation-retired.test.sh` bans phrases such as `escalation packet` and `decision-gate` in `agents/` and `commands/`), the `tests/validate.sh` optional-persona loop and `tests/cli-backfill.test.js` lists (already in il-optimizer); U9 `hooks/scripts/session-start.sh` (state-access M5 pins the sanitizer spellings, which U9 does not add; the other session-start tests run fixtures with no ledger dir, so the new block stays silent); U10 README and docs (`tests/doc-relative-links.test.js` needs resolvable links; `tests/harness-integrity-gate.test.sh` C4.1 runs a repo-wide `git grep -l` for the four phrases in its `c41_pattern` variable, so new prose must avoid them; this appendix deliberately does not spell them); CHANGELOG (`[Unreleased]` bullets, no bump).
- CHK22: Does every criterion parse under `review-precheck.sh`'s own `crit_items`? — FAIL (ambiguous) — revised in place 2026-11-19. The `exit:` value must be a bare integer. A criterion with no `stdout:` line shifts its long flag into the stdout field, because `read` with a tab IFS merges empty fields, so every such criterion now says `stdout: empty`. A long run is recognised only by `(Bash tool timeout` after the closing backtick. Re-parsed: 50 criteria, all with numeric exits, 4 deferred long, 1 deliberate judge (il-optimizer AC3).
- CHK23: Does il-harden (new cases, ledger-root change, `escaped_defects` null) break a count or case range pinned by a later contract (U4-U10)? — PASS. Swept 2026-11-19: every later total is a scoped `grep -oE '^OK +\(il-...\)'`, which `(ilh-n)` cannot match (`ilh` is not `il-`), and each passes the suite exit through, so an ilh FAIL still fails them; no contract reads `opened`, a cwd-relative path, or a numeric `escaped_defects` from a non-git run (il-propose, il-rescore and il-export use fixture git repos or `--project`). No contract amended. `criteria/il-harden-real-logs.sh` exits 1 at HEAD (four mismatches) and prints `real-logs: ok` on a scratch copy with the fix (measured 2026-11-19).
- CHK24: Does il-advpass (PASS with an empty class list, `(ilp-n)` cases, one reworded `agents/reviewer.md` sentence) break a count, case range, `advisory` reference or reviewer phrase check in a later contract (U5-U10)? — PASS. Swept 2026-11-19: later totals are scoped `^OK +\(il-...\)` greps that `(ilp-n)` cannot match, and each passes the suite exit through; no later contract names `advisory` or `advisory-outcomes.jsonl` (U7 rescore and U9 read `signals.jsonl` and `.version-seen` only), so a PASS row with `classes: []` reaches neither; il-propose's `agents/reviewer.md` reference is a classification fixture, not a phrase check; il-docs.sh has no reviewer or advisory claim. No contract amended. `criteria/il-advpass-pins.sh` exits 0 at HEAD (every test reading `reviewer.md` except validate.sh, plus review-gating-off and harness-integrity-gate; 52 s, measured 2026-11-19). Gap left to the owner: nothing scores `advisory-outcomes.jsonl`, so an `off` project's outcomes stay unscored.
- CHK25: Does il-collectadv (advisory rows, per-row `escaped`, `source` on advisory rows only, `(ila-n)` cases) break a count, case range, row shape, whitelist or fixture in a later contract (U5-U10)? — FAIL (missing) — revised in place 2026-11-19. il-export's unit-row whitelist lacked `escaped` and `source`, so export would drop both: amended to list them. il-rescore defined `escaped_rate` via `collect`'s logic, but no row carried it: amended to `share with row escaped > 0`; its PASS rows with `fail_classes: []` and zero `refutation` fit `fail_rate`, `class:<n>` and `refuted_rate` unchanged. Totals keep their keys, so il-docs' `escaped_defects` claim holds; later totals are scoped `^OK +\(il-...\)` greps that `(ila-n)` cannot match; il-propose, il-optimizer and il-rescore-prompt read no row shape. il-advpass needs no change: its PASS line is the input shape il-collectadv reads. `criteria/il-collectadv-parity.sh HEAD` prints `parity: ok` on a 716-unit copy of `.claude/reviewed`, and a `source` key on marker rows makes it print `parity: outputs differ` (measured 2026-11-19).
- CHK26: Does any undispatched criterion exit non-zero while it states `exit: 0` (a final `grep -c` expecting `0`, a failing `[ ]`, `grep -q` as an absence check, a pipeline hiding a failing step, a post-commit command stated earlier), state a stdout the command cannot print, or run long without `(Bash tool timeout`? — FAIL (conflicting) — revised in place 2026-11-19, after il-advpass FAILed on it (`.claude/reviewed/il-advpass.fail`). Fixed: il-advpass criterion 3 now ends `; true` (stdout `1` then `1` then `1` then `0`, exit 0); il-optimizer criterion 3 stated `1+, ...`, a judge spec no command prints, now `grep -q ... && echo yes` with stdout `yes` then `0` then `1`. Parsed every criterion of il-advpass, il-collectadv, il-export, il-propose, il-rescore, il-optimizer, il-rescore-prompt, il-docs and the seven swarm-parallel contracts with the precheck's own `crit_items`, extracted into the scratchpad: all exits numeric, every long run marked. Run read-only through its `run_one`: il-advpass 1-4 pass on 918305b9; il-collectadv 2 passes; il-collectadv 1, il-docs 1 and 3, sp-flags 3 fail only for unbuilt work, as their baselines say; sp-probe 1 passes. Read only (unbuilt code, or `--update` and validate.sh writes or runs): the rest. Every other final step is an `exit $r`, a `wc`/`tr`, `echo`, `|| true`, a `grep -c` expecting at least 1, or a `|| echo` loop. swarm-parallel was read, not edited (another spec-master owns it); one open point is reported, not changed: sp-proof criterion 2 expects the `unmeasurable` line on stdout, and the precheck drops stderr, but the contract does not say which stream.

The replay source is `docs/audits/unit-outcomes/2026-10-06.jsonl`. 63 units have class vacuous or host and a final commit. Many of them carry baseline..final ranges spanning hundreds of commits, so the intersection is coarse; one representative unit is cited per criterion.

Advisory ubiquitous-language pass on the draft:
- Lens 1: "advisory" now names two things. The **advisory verdict** is the reviewer's message; the **advisory outcome record** is the ledger line. Kept distinct (Scribe hint).
- Lens 2: none found.
- Lens 3: eight new terms, listed in the Scribe hint.

## Marker-notes sweep
`bash bin/marker-audit.sh . --notes --surface=<path>` was run, to completion, for:
- `bin/cli.js`
- `agents/reviewer.md`
- `hooks/scripts/session-start.sh`
- `scripts/unit-outcomes.js`
- `tests/validate.sh`
- `templates/persona-config.schema.json`
- `docs/adr/0038`
- `docs/self-improvement-loops.md`

Correction (2026-11-19): an earlier draft of this section said no `NOTE[spec]` line was returned. That was written from a partial sweep and is wrong. Every untagged line names an already-dispatched unit, so none is a required input. The `NOTE[spec]` dispositions are:
- `scripts/unit-outcomes.js` (fc-1, htd-1, ptr-u13a x2, ptr-u3b, rgh-h10): these concern `contractBlock`, `eraTier`, `gateG3`, rubric era and the README's `final_commit` wording. il-ledger moves only `CLASSES`, `readMarkers` and `failClasses`, and its parity criterion holds output byte-identical. Disposition: not affected; no step changes them.
- `docs/adr/0038` (rgo-5: the still-armed list names only the privileged-name guard; rgo-6: the location of the review-join stamp): il-advisory adds a dated amendment there. Disposition: out of scope for il-advisory, which must not reword existing ADR lines. Recorded for scribe in the il-advisory contract's Do NOT touch list.

This is best-effort only (`.claude/reviewed/` is untracked).

Prior FAIL screen: no unit re-scopes an existing one. 186 `.fail` records exist; none has a `crsi`/`il-` task id (`ls .claude/reviewed | grep -c '^il-'` = 0).

## PRD mapping (publish deferred)
- Problem Statement: Goal
- Solution: Decisions
- User Stories: U1-U10
- Implementation Decisions: Constitution check
- Testing Decisions: the unit AC lines
- Out of Scope: no gate changes; no auto-apply; no cross-user sharing; `~/claude_trace` untouched
- Further Notes: this appendix

Publishing to the GitHub tracker (`issueTracker`) is **not done**: this spawn may write only under `docs/plans/crsi-memory/`. The orchestrator may publish it, or route it to a spawn that is allowed to.
