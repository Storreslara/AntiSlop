# crsi-followups: owner-approved follow-ups after crsi-memory

Date: 2026-11-20. Status: draft for owner approval (decisions already ruled; see `.claude/orchestrator-rulings.log`, lines dated 2026-11-20T01:50 and later). Appendix (scorecard, Clarifications, constitution check, Self-check, marker-notes sweep, PRD mapping): `crsi-followups/appendix.md`.
Canonical location: this file. Contracts and criteria scripts live under `docs/plans/crsi-followups/`.
Predecessor: `docs/plans/2026-11-19-crsi-memory.md` (all units landed) and its appendix CHK17-CHK26, whose lessons this plan applies.

## Goal

Close the follow-ups the owner approved after crsi-memory landed: six code units and two docs edits, with a seventh unit (adapter reviewer ports) waiting on Open Question 1. Each unit is small, one at a time, and leaves every existing test green.

Goal clauses (each maps to a unit criterion):
- G1. The reviewer is told to skip the ledger `advisory` call for an INSUFFICIENT-CONTEXT verdict (cf-reviewer AC1).
- G2. `bin/improvement-ledger.js` usage, flag parsing, digest cap and decide reason are made strict, and digest order is pinned (cf-ledger AC1).
- G3. The `(ilp-n)` cases fail one at a time, and the session-start test helper no longer shadows `ssh` (cf-ledger AC3, AC4).
- G4. `session-start.sh` is silent on a missing or unwritable `.version-seen` or watermark, compares versions with the same whitespace handling on both sides, and has failure-path tests (cf-session AC1-AC3).
- G5. `tests/plan-size-cap.test.sh` checks contracts in undated plan folders too (cf-plancap).
- G6. `review-precheck.sh` keeps empty criterion fields, so a criterion with no `stdout:` line keeps its long-run flag (cf-precheck).
- G7. `--overwrite --yes` no longer drops the opt-in optimizer silently (cf-overwrite).
- G8. The crsi-memory plan says it was approved, and D5 says "relative" (docs tasks a and b).

## Decisions

1. **Unit ids and test prefixes.** F1 `cf-reviewer`, F2 `cf-ledger` (cases `(cfl-n)`), F3 `cf-session` (cases `(cfs-n)`), F4 `cf-plancap`, F5 `cf-precheck`, F6 `cf-overwrite`, F7 `cf-ports`. No existing case is renamed or renumbered. Every counting criterion is a scoped `grep -oE '^OK +\(<prefix>-...\)'` that passes the suite's exit through, so a new prefix cannot disturb another unit's count.
2. **Order.** cf-reviewer → cf-ledger → cf-session → cf-plancap → cf-precheck → cf-overwrite → (cf-ports). Build is sequential. cf-session must follow cf-ledger: both edit `tests/improvement-ledger.test.sh`, and cf-session's cases call the helper cf-ledger renames.
3. **cf-reviewer (F1).** One added sentence after the `advisory` command in `agents/reviewer.md`: "For an INSUFFICIENT-CONTEXT verdict, skip that call: `advisory` takes only PASS or FAIL." No code change; `advisory` keeps exiting 2 on other verdicts.
4. **cf-ledger (F2).** (a) The top-level usage string shows `[--classes <csv>]`. (b) In `advisory`, a `--classes` or `--tier` whose next argument starts with `--` exits 2 with `<flag> needs a value`, writing nothing; a trailing `--classes` with no next argument keeps today's meaning (omitted). The shared `flags()` helper is unchanged. (c) `digest --max-bytes <n>` with `n` below the header (the totals line plus, when any attempt would be cut, `truncated: <all> attempts`, each with its newline) exits 2 and prints nothing on stdout, so output never exceeds `n`. (d) `decide --reason` containing a newline or carriage return exits 2 and leaves the ledger unchanged (reject, not normalise: one rule at the one write path). (e) A new case pins newest-first order. (f) Group B: each `(ilp-n)` case gets its own ledger directory; the session-start helper `ssh` becomes `ss_run`.
5. **cf-session (F3).** All four sites in `hooks/scripts/session-start.sh` where `2>/dev/null` follows a `<` or `>` file redirection (the microworld audit read and watermark write, the `.version-seen` read and write) put `2>/dev/null` first, so bash's own open error is silenced. Job 8 strips whitespace from `adapted_version` with the same `tr -d '[:space:]'` it applies to `.version-seen`, in a new Job-8-only variable used for the comparison, the message and the write; the shared `adapted_version` (and every other job) is unchanged. No `source`, no lib dependency, no unit-ID character class spelled.
6. **cf-plancap (F4).** A contract in a folder whose name has no date is dated by the commit that first added it (`git log --diff-filter=A`); a file with no such commit (untracked, or no git) is checked. Dated folders keep their name rule. Legacy undated folders (first added 2026-10-16 to 2026-10-20) stay exempt by the existing 2026-10-31 cutoff. One new self-test: an undated folder with a 3073-byte contract outside git exits 1. Blocked by Open Question 2.
7. **cf-precheck (F5).** `crit_items` emits its fields joined by a non-whitespace separator (ASCII unit separator, `\x1f`), and every reader of its output in `bin/review-precheck.sh` splits on that separator, so an empty field stays empty. A new case in `tests/review-precheck.test.sh` gives a criterion with no `stdout:` line and a `(Bash tool timeout` marker and expects it deferred as long; it fails on the old split. Readers and copiers to list in the contract: `tests/review-precheck.test.sh`, `tests/bin-helpers-scaffold.test.sh`, `tests/blast-radius.test.sh`, `tests/fail-record-refutation.test.sh`, `tests/refutation-replay.test.sh`, `tests/refutation-sample.test.sh`, `tests/scope-libs.test.sh`, `tests/validate.sh` (swept 2026-11-20 by file name; the contract re-sweeps for `crit_items`).
8. **cf-overwrite (F6).** Report, do not remove: when `--overwrite` drops a persona whose `.claude/agents/<p>.md` exists, print one line `Note: <p> is no longer selected; left .claude/agents/<p>.md on disk (delete it to remove the persona).` Chosen because `--overwrite` deletes no agent file today except migrated legacy tokens, and deleting could lose local edits; the note is the smallest change that ends the silence. Whether `--update` should then stop calling the file "already current" is checked when the contract is written; tests reading `bin/cli.js` (`tests/cli-backfill.test.js` and the rest) are swept then.
9. **cf-ports (F7).** Premise checked 2026-11-20: neither `adapters/cursor/agents/reviewer.md` nor `adapters/codex/agents/reviewer.toml` names `improvement-ledger` or an `advisory` command at all (`git grep improvement-ledger -- adapters` is empty); their review-gating-off bullet is the pre-ledger text, and adapter installs ship no `bin/` helpers (`buildBinHelperSpecs` is Claude-only). So the ports do not point at a missing command. Whether they should say anything is a real choice: Open Question 1. No contract until it is answered.
10. **Shared rules.** Every unit adds one `CHANGELOG.md` `[Unreleased]` bullet naming its id, no version bump. `.claude/` copies change only through `node bin/cli.js --update` (`--force-render` for hooks). Contracts are final once committed and dispatched. Each contract lists, up front, the tests that read, copy or pin the files it edits.

Assumptions: the build user is not root (one cf-session case uses a read-only directory). `b5a28b50` is the pre-unit state of `session-start.sh` (its last change is d01757ff, an ancestor) and no unit before cf-session edits it.

## Units

Lane is the expected `bin/unit-size.sh <id> --contract <path>` result. Each targeted criterion carries a `mutation:` line. Read-only runs of each criterion before the build are recorded in the appendix (CHK3).

### cf-reviewer (F1), lane full (measured: `reason=sensitive`)
Contract: `crsi-followups/contracts/cf-reviewer.md`. Affected: `agents/reviewer.md`, `CHANGELOG.md`, `.claude/agents/reviewer.md` and `.claude/persona-config.json` via `--update`. Pins: every test that reads `reviewer.md` plus review-gating-off and harness-integrity-gate, through the committed `crsi-memory/criteria/il-advpass-pins.sh` (escalation-retired runs in all three modes there).

### cf-ledger (F2), lane small (measured: `files=3 reason=contract`; no reviewer, the orchestrator runs `unit-bookkeeping.sh check`)
Contract: `crsi-followups/contracts/cf-ledger.md`. Affected: `bin/improvement-ledger.js`, `tests/improvement-ledger.test.sh`, `CHANGELOG.md`, `.claude/bin/improvement-ledger.js` via `--update`. Pins: only `tests/improvement-ledger.test.sh` and `tests/validate.sh` name the script. Criteria script: `criteria/cf-ledger-ilp.sh` (mutation-isolation check; prints `(ilp-1) (ilp-2) (ilp-3) (ilp-4)` at HEAD, `(ilp-1)` once isolated).

### cf-session (F3), lane full (measured: `reason=sensitive`)
Contract: `crsi-followups/contracts/cf-session.md`. Affected: `hooks/scripts/session-start.sh`, `tests/improvement-ledger.test.sh`, `CHANGELOG.md`, `.claude/hooks/scripts/session-start.sh` via `--update --force-render`. Pins: `criteria/cf-session-pins.sh` runs every test naming session-start (state-access-constraints, scope-libs, harness-config-drift in both modes, session-start-microworld-status, review-gating-off, session-start-version-direction, cli-hook-propagation, self-report-tally); `criteria/cf-session-parity.sh b5a28b50` proves stdout is byte-identical with no ledger dir. `session-start-microworld-status` copies the hook alone and `bash -n`s it, so no `source` may be added.

### cf-plancap (F4), lane to be measured
Contract: next batch. Affected: `tests/plan-size-cap.test.sh`, `CHANGELOG.md`. Criteria: the self-tests plus the repo run exit 0; the new self-test fails if the undated branch is removed. Blocked until `docs/plans/swarm-parallel/contracts/sp-proof.md` (3219 bytes, first added 2026-11-19) is at most 3072 bytes, or Open Question 2 picks another route.

### cf-precheck (F5), lane full (gate script)
Contract: next batch. Affected: `bin/review-precheck.sh`, `tests/review-precheck.test.sh`, `CHANGELOG.md`, `.claude/bin/review-precheck.sh` via `--update`. Criteria: the new case (mutation: restore the tab split → it fails), every listed reader green, and every committed crsi-memory and crsi-followups contract still parses with numeric exits.

### cf-overwrite (F6), lane full (`bin/cli.js`)
Contract: next batch. Affected: `bin/cli.js`, the test that pins the note (chosen when the contract is written, likely `tests/cli-backfill.test.js`), `CHANGELOG.md`. Criteria: an `--overwrite --yes` run over an install with the optimizer prints the note naming `.claude/agents/improvement-optimizer.md`, with `HOME=$(mktemp -d)`.

### cf-ports (F7)
No contract until Open Question 1 is answered.

### Docs tasks (no contracts; spec-master or scribe, owner-approved)
- (a) `docs/plans/2026-11-19-crsi-memory.md` line 3: "Status: draft for owner approval" becomes "Status: approved 2026-11-19; all units landed (see CHANGELOG `[Unreleased]`)".
- (b) Same plan, D5: "|Δ| under 10%" becomes "|Δ| under 10% of the baseline value (relative), as `rescore` computes it".
Not done in this batch; the glossary items stay with the scribe (`CONTEXT.md`, `docs/adr/`, `docs/harness-glossary.md` untouched here).

### Waves (later, not now)
cf-reviewer, cf-plancap, cf-precheck and cf-overwrite edit disjoint code files and could share one wave; cf-ledger then cf-session must stay in that order (shared test file and helper). Every unit also edits `CHANGELOG.md` (one bullet each, mergeable at a join) and the `--update` mirror (disjoint files, but `.claude/persona-config.json` may be rewritten by each `--update`).

## Open Questions

1. **cf-ports (F7): what should the adapter reviewer ports say about the ledger?** Options: (a) nothing; adapter installs have no improvement ledger, so the ports stay as they are and F7 closes with no contract (recommended default: the port text is already consistent with what adapters ship); (b) one sentence in each port's review-gating-off bullet saying the advisory outcome record is Claude-only; (c) ship the ledger to adapters (`bin/` helpers plus the port call), which is a new plan, not a follow-up.
2. **cf-plancap (F4) vs `sp-proof.md` (3219 bytes).** With the undated folders checked, the repo run fails on `docs/plans/swarm-parallel/contracts/sp-proof.md`. Options: (a) cf-plancap waits until the swarm-parallel spec-master trims it to 3072 bytes or less, before that contract is dispatched (recommended default); (b) cf-plancap lists it in a named, dated exception inside the test; (c) date undated contracts by their last commit instead, which does not help here.
3. **Plan D9 wording.** The il-advpass reviewer noted D9 still shows `--classes <csv>` as required for a PASS. Options: (a) fold it into docs task (b) as "PASS omits --classes" (recommended default); (b) leave D9 as the historical text.

## Scribe update hint

No new domain term. "Advisory outcome record" and "digest" stay as the scribe defines them. If Open Question 1 picks (b), "advisory outcome record" gains a Claude-only qualifier.

## Dispatch section

- cf-reviewer: `docs/plans/crsi-followups/contracts/cf-reviewer.md`
- cf-ledger: `docs/plans/crsi-followups/contracts/cf-ledger.md`
- cf-session: `docs/plans/crsi-followups/contracts/cf-session.md`
- cf-plancap, cf-precheck, cf-overwrite: next batch
