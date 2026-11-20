# crsi-followups appendix

Plan: `docs/plans/2026-11-20-crsi-followups.md`. Six units with contracts; F7 has no unit (owner, 2026-11-20), so the scorecard, Clarifications, constitution check, Self-check, marker-notes sweep and PRD mapping live here.

## Clarifications
1. Functional scope & success criteria: Partial (Clear after 2026-11-20 answers)
2. Domain entities / data model: Clear
3. User interaction flow: Clear
4. Non-functional attributes (perf, security, scale): Clear
5. External dependencies & integrations: Partial (Clear after 2026-11-20 answers)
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

- 2026-11-20 Functional scope & success criteria: Q (round 2) F7 adapter ports? → A: leave unchanged, no contract (owner); the earlier "ports still carry the old wording" claim came from an unverified review note and was wrong
- 2026-11-20 External dependencies & integrations: Q (round 2) sp-proof.md over the cap? → A: moot; the 3219 bytes was a mid-edit read, 3068 at f3ab451d; re-measured: all seven swarm contracts at most 3070 (owner, verified by `wc -c`)
- 2026-11-20 Functional scope & success criteria: Q (round 2) D9 wording? → A: folded into docs task (b), done as task (c) (owner)
- 2026-11-20 Technical constraints & tradeoffs: Q (round 2) F6 note or delete? → A: note, leave the file (owner confirmed)
- 2026-11-20 Technical constraints & tradeoffs: Q Is plain `--update` a valid mirror regeneration? → A: no; it misses same-version body edits (cf-reviewer build). All pending contracts use `--update --force-render` and `cmp` source against copy first (coordinator)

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

- CHK16: Does the plan rest on any unverified premise from a review note? — FAIL (conflicting) — revised in place. The il-advpass PASS note said the adapter ports "still carry the old wording"; `git grep improvement-ledger -- adapters` is empty, so they never carried the call. F7 dropped by owner decision.
- CHK17: Can any mirror criterion pass without regenerating or comparing anything? — FAIL (ambiguous) — revised in place 2026-11-20 before dispatch. Plain `node bin/cli.js --update` takes the version-match fast path and misses same-version body edits (seen in the cf-reviewer build; also recorded in unit 127's PASS note, never propagated). cf-ledger, cf-session and cf-precheck now run `cmp -s <src> <.claude copy>` first, then `--update --force-render`, then `git diff --quiet`; `cmp` passes at HEAD for all three files (byte copies). cf-reviewer was already dispatched and is not amended (its writer used `--force-render`). The swarm-parallel and crsi-memory contracts used the plain form; flagged in Decision 10 for a later audit.
- CHK18: Does every test a criterion calls get its required arguments? — PASS. Swept `tests/validate.sh` for arg-taking calls: escalation-retired (`prose`, `code-hdg`, `code-bin`), harness-config-drift (`--session-start`), refutation-label (`2`). `cf-cli-pins.sh` and `il-advpass-pins.sh` pass all three escalation modes; `cf-session-pins.sh` runs harness-config-drift with and without its flag; no criterion calls refutation-label.
- CHK19: Do the batch-2 criteria parse and give their baselines read-only? — PASS (parsed with `crit_items`: cf-plancap 5, cf-precheck 5, cf-overwrite 4; all exit `0`, long only on validate.sh). Run at 14e3098e: cf-plancap 2 prints `5`, 3 prints `rc=0`, 1 and 4 print `0` (unbuilt); cf-precheck 2 prints `3` (unbuilt), 3 prints `pins: ok`, 1 counts `0` (unbuilt); cf-overwrite 2 prints `0` then `1` (unbuilt), 3 exits 0 with empty stdout (95 s). Old-code outputs for `(cpc-1)` and `(cpc-2)` confirmed on a fixture: `criterion 1: judge stdout exit=0` and `criterion 2: fail exit=0 want=empty`. Read only: `--update` and validate.sh criteria, new-case counts.
- CHK20: Do measured lanes match the owner's review intent? — FAIL (conflicting) — revised in place: cf-precheck measures `small`, but owner item 5 wants the reviewer on this gate script; the plan says dispatch with `--at-least full` (measured `lane: full ... reason=at-least`).
- CHK21: Are all six contracts at most 3072 bytes? — PASS (cf-reviewer 2728, cf-ledger 3059, cf-session 3071, cf-plancap 2537, cf-precheck 3040, cf-overwrite 2876; by hand, since this folder is undated until cf-plancap lands)

Replay source: `docs/audits/unit-outcomes/2026-10-06.jsonl`, 63 units with class vacuous or host and a final commit. Intersections with this batch's files: `agents/reviewer.md` (7 units, e.g. gh307), `hooks/scripts/session-start.sh` (5, e.g. gh413), `CHANGELOG.md` (22); none with `bin/improvement-ledger.js` or `tests/improvement-ledger.test.sh` (created after the export). One representative unit is cited per criterion.

Prior FAIL records on the files this batch edits: `il-advpass.fail` (1 block, a criterion that exited 1 on a final `grep -c`; applied as CHK4) and `il-ledger.fail` (2 blocks, a contract amended after its baseline; applied as Decision 10). Neither unit is re-scoped here.

Advisory ubiquitous-language pass (prose mode, CONTEXT.md read by grep index): lens 1 none (`advisory` keeps the scribe's two senses: the advisory verdict and the advisory outcome record); lens 2 none; lens 3 none (`header` is used only as digest's own output part).

## Marker-notes sweep
`bash bin/marker-audit.sh . --notes --surface=<path>` (best-effort; `.claude/reviewed/` is untracked per-clone state):
- `agents/reviewer.md`: six `untagged` notes from units 124, 137, 231, 255 and 257, all on unrelated reviewer prose (STATUS line, microworld bundle wording, CONTEXT.md scope guard, skill envelope, whole-tree diff). Disposition: out of scope; none touches the review-gating-off bullet.
- `bin/improvement-ledger.js`: three `NOTE[spec]` lines (il-advisory x2, il-ledger). Disposition: all closed by il-advpass, il-harden and the D1 amendment; none applies to cf-ledger.
- `hooks/scripts/session-start.sh`: the sweep had not finished when this batch was committed; the il-rescore-prompt PASS notes it would list were read directly and are the source of cf-session.
- `hooks/scripts/session-start.sh` (finished later): four `untagged` notes (gh421 unmeasured zero in the self-report line; mw-step2 x2, mw-step3, on validate and marker preconditions). Out of scope; Job 6 and 7 text is unchanged by cf-session.
- `tests/plan-size-cap.test.sh`: l2-h4 `NOTE[spec]` (the 3072-byte cap has no dispatch-time signal, only this test, only dated folders). Disposition: cf-plancap closes the "only dated folders" half.
- `bin/review-precheck.sh`: five `NOTE[spec]` (l2-revprose, rfp-u2, rfp-u3, st-u2, tg-u2) on blast-radius wording, old `run_one` false fails (fixed in cos-u2), relative `--contract` paths, and fix-contract numbering. None is the empty-field split; out of scope.
- `bin/cli.js`: unit 127 notes the plain `--update` fast path (now CHK17); unit 144 on Cursor plugin.json. Out of scope for cf-overwrite.
- `adapters/`: not swept; F7 has no unit.

## PRD mapping (publish deferred)
Goal → Problem Statement; Decisions → Solution; units → User Stories; Constitution check → Implementation Decisions; acceptance criteria → Testing Decisions; Open Questions → Out of Scope; Clarifications and Self-check → Further Notes. Publication to the tracker is optional and deferred with the owner, as for crsi-memory; contracts' Retrieval lines point at the plan path.
