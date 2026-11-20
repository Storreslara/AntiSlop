# crsi-followups appendix

Plan: `docs/plans/2026-11-20-crsi-followups.md`. Seven units (six with contracts, one pending Open Question 1), so the scorecard, Clarifications, constitution check, Self-check, marker-notes sweep and PRD mapping live here.

## Clarifications
1. Functional scope & success criteria: Partial
2. Domain entities / data model: Clear
3. User interaction flow: Clear
4. Non-functional attributes (perf, security, scale): Clear
5. External dependencies & integrations: Partial
6. Edge cases / failure handling: Partial
7. Technical constraints & tradeoffs: Partial
8. Terminology consistency: Clear
9. Completion / acceptance signals: Clear

- 2026-11-20 Functional scope & success criteria: Q What should the adapter reviewer ports (F7) say, given they never gained the ledger call? → A: open; returned as Open Question 1 (default: no change, no contract)
- 2026-11-20 Functional scope & success criteria: Q Does the owner's D5 "relative" docs task also cover D9's stale `--classes` wording? → A: open; returned as Open Question 3 (default: fold it in)
- 2026-11-20 External dependencies & integrations: Q F4 will check `docs/plans/swarm-parallel/contracts/`, owned by another spec-master, and `sp-proof.md` is 3219 bytes; who resolves it? → A: open; returned as Open Question 2 (default: the swarm-parallel owner trims it before cf-plancap is dispatched)
- 2026-11-20 Edge cases / failure handling: Q `advisory --classes --tier haiku`: should a flag-looking value be an error, and should a trailing `--classes` change too? → A (self-resolved): a value starting with `--` exits 2 `<flag> needs a value`; trailing `--classes` keeps the il-advpass writer's "omitted" reading; `flags()` is unchanged to keep the unit small (Decision 4)
- 2026-11-20 Edge cases / failure handling: Q decide `--reason` with a newline: reject or normalise? → A (self-resolved): reject with exit 2 at the one write path; normalising would silently change what the owner typed (Decision 4)
- 2026-11-20 Edge cases / failure handling: Q What is digest's "header" when `--max-bytes` is too small? → A (self-resolved): the totals line plus, when any attempt would be cut, the `truncated:` line, each with its newline; below it, exit 2 with empty stdout (Decision 4)
- 2026-11-20 Technical constraints & tradeoffs: Q F3 whitespace: strip on both sides, or stop stripping the read side? → A (self-resolved): strip both sides with the same `tr`, in a Job-8-only variable, so every other job's use of `adapted_version` is byte-identical (Decision 5)
- 2026-11-20 Technical constraints & tradeoffs: Q F3: fix line 134 (and the same-shaped line 125)? → A (self-resolved): yes, all four sites; `cf-session-pins.sh` and `cf-session-parity.sh` stay green because stderr is not compared and stdout is unchanged
- 2026-11-20 Technical constraints & tradeoffs: Q F6: remove the leftover persona file, or say it is left? → A (self-resolved): say it is left (Decision 8); `--overwrite` deletes no agent file today except migrated legacy tokens
- 2026-11-20 Technical constraints & tradeoffs: Q The ruling log folds "B test hygiene" into the session-start unit, but the dispatch puts the `(ilp-n)` isolation and the helper rename in F2. Which wins? → A (self-resolved): the dispatch (newer, more specific); the failure-path tests are in F3, and the rename lands first in F2 so F3 uses the new name

## Constitution check (.claude/constitution.md v1.2.0)
- P1 "Verify, don't assume": satisfied. Every pre-build criterion was run read-only (CHK3); the F7 premise was checked and found false (Decision 9).
- P2 "Prefer deterministic scripts over LLM re-derivation": satisfied. Three committed criteria scripts (`cf-ledger-ilp.sh`, `cf-session-pins.sh`, `cf-session-parity.sh`) replace judgment calls.
- P3 "Version-stamp discipline": satisfied. `[Unreleased]` bullets only, no bump.
- P5 "`tests/validate.sh` is the merge gate": satisfied. Each contract's last criterion runs it (long, after last commit).

## Self-check
- CHK1: Do the Units order and Decision 2 agree that cf-session follows cf-ledger, and does cf-session's regression count include cf-ledger's cases? — PASS (cf-session AC2 counts `cfl-[1-5]`, 47)
- CHK2: Is every new case prefix (`cfl`, `cfs`) unmatched by every existing scoped count (`il-`, `ilh-`, `ilp-`, `ila-`)? — PASS (each count names its prefix followed by `-`)
- CHK3: Does every criterion parse under `review-precheck.sh`'s `crit_items` with a numeric exit, and were the runnable ones run read-only? — PASS. Parsed with the precheck's own `crit_items` (scratch copy): cf-reviewer 5, cf-ledger 6, cf-session 7 criteria, all exit `0`, long flag only on the validate.sh lines. Run at b5a28b50: cf-reviewer 1 prints `0`,`1`,`0` (unbuilt) and 2 exits 0 (69 s); cf-reviewer 3 exits 1 (unbuilt, empty diff); cf-ledger 2 prints `42`, 3 prints `(ilp-1) (ilp-2) (ilp-3) (ilp-4)` (unbuilt), 4 prints `4`,`0` (unbuilt); cf-session 3 prints `4`,`1` (unbuilt), 4 exits 0 with empty stdout (5 s), 5 prints `parity: ok`. Read only: every `--update` and validate.sh criterion, and the new-case counts.
- CHK4: Does any criterion end in a `grep -c` that may print `0` without `; true`? — PASS (cf-reviewer 1, cf-ledger 4 and cf-session 3 end `; true`)
- CHK5: Does `cf-session-parity.sh` fail under its own mutation (another context part changed)? — PASS. Against four older revisions of `session-start.sh` whose `off` banner differs it prints `differs: fixture off, ...` and exits 1 (measured 2026-11-20); every fixture's output is non-empty.
- CHK6: Does `cf-ledger-ilp.sh` print only failures the mutation causes? — PASS. Unmutated scratch copy: no FAIL line at all.
- CHK7: Does any unit add a `source` or `require` to a file a test copies alone? — PASS. `session-start-microworld-status` copies `session-start.sh` alone and only `bash -n`s it; cf-session AC3 pins the `source` count at `1`.
- CHK8: Does any contract exceed 3072 bytes, or the plan exceed 25600 bytes or 400 lines? — PASS (2728, 3064, 3064; plan size checked at commit). `plan-size-cap` does not see this undated folder until cf-plancap lands, so sizes were checked by hand.
- CHK9: Does any new contract or plan text spell a `c41_pattern` phrase, a banned escalation-retired phrase, or a unit-ID character class? — PASS (grepped at commit)
- CHK10: Does criterion cf-reviewer AC1 still fail under its own `mutation:` line, given gh307's recorded class vacuous? — PASS (omitting the sentence prints `0` first, not `1`)
- CHK11: Does criterion cf-reviewer AC3 still fail under its own `mutation:` line, given gh307's recorded class vacuous? — PASS (a second changed line prints `2 insertion`)
- CHK12: Does criterion cf-session AC3 still fail under its own `mutation:` line, given gh413's recorded class vacuous, host? — FAIL (missing) — revised in place (mutation line added: one old-order redirection prints `1` then `1`)
- CHK13: Is F7 decided anywhere in the plan without the owner? — PASS (Decision 9 states the checked facts only; Open Question 1 holds the choice)
- CHK14: Is cf-plancap dispatchable while `sp-proof.md` is over the cap? — FAIL (conflicting) — converted to Open Question 2
- CHK15: Does the plan's lane for cf-ledger match the measured lane? — FAIL (conflicting) — revised in place (measured `small`, reason `contract`; the plan now says so)

Replay source: `docs/audits/unit-outcomes/2026-10-06.jsonl`, 63 units with class vacuous or host and a final commit. Intersections with this batch's files: `agents/reviewer.md` (7 units, e.g. gh307), `hooks/scripts/session-start.sh` (5, e.g. gh413), `CHANGELOG.md` (22); none with `bin/improvement-ledger.js` or `tests/improvement-ledger.test.sh` (created after the export). One representative unit is cited per criterion.

Prior FAIL records on the files this batch edits: `il-advpass.fail` (1 block, a criterion that exited 1 on a final `grep -c`; applied as CHK4) and `il-ledger.fail` (2 blocks, a contract amended after its baseline; applied as Decision 10). Neither unit is re-scoped here.

Advisory ubiquitous-language pass (prose mode, CONTEXT.md read by grep index): lens 1 none (`advisory` keeps the scribe's two senses: the advisory verdict and the advisory outcome record); lens 2 none; lens 3 none (`header` is used only as digest's own output part).

## Marker-notes sweep
`bash bin/marker-audit.sh . --notes --surface=<path>` (best-effort; `.claude/reviewed/` is untracked per-clone state):
- `agents/reviewer.md`: six `untagged` notes from units 124, 137, 231, 255 and 257, all on unrelated reviewer prose (STATUS line, microworld bundle wording, CONTEXT.md scope guard, skill envelope, whole-tree diff). Disposition: out of scope; none touches the review-gating-off bullet.
- `bin/improvement-ledger.js`: three `NOTE[spec]` lines (il-advisory x2, il-ledger). Disposition: all closed by il-advpass, il-harden and the D1 amendment; none applies to cf-ledger.
- `hooks/scripts/session-start.sh`: the sweep had not finished when this batch was committed; the il-rescore-prompt PASS notes it would list were read directly and are the source of cf-session.
- `bin/review-precheck.sh`, `bin/cli.js`, `tests/plan-size-cap.test.sh`, `adapters/`: next batch.

## PRD mapping (publish deferred)
Goal → Problem Statement; Decisions → Solution; units → User Stories; Constitution check → Implementation Decisions; acceptance criteria → Testing Decisions; Open Questions → Out of Scope; Clarifications and Self-check → Further Notes. Publication to the tracker is optional and deferred with the owner, as for crsi-memory; contracts' Retrieval lines point at the plan path.
