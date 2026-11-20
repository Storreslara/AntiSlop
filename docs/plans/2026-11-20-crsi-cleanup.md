# crsi-cleanup: close the recorded crsi-followups notes (a), (b), (c)

Date: 2026-11-20. Status: owner-requested; scope fixed by the coordinator's dispatch from the reviewer notes in `.claude/reviewed/cf-session.pass`, `cf-precheck.pass`, `cf-overwrite.pass` and the scribe's 2026-11-20 entry in `.claude/wiki/changelog.md`. Items (d) and (e) stay deferred.
Canonical location: this file. Contracts and criteria scripts live under `docs/plans/crsi-cleanup/`.
Predecessor: `docs/plans/2026-11-20-crsi-followups.md` (all six units landed; final c0fe7b5c).

## Goal

Close three small follow-ups with no behaviour change, except the one the owner named (c: the note also fires when the prior selection uses legacy tokens):
- G1 (a). `(cfs-2)` checks the hook's exit status on both runs, and `(cfs-4)` prints `SKIP`, not `OK`, when skipped as root (cc-session AC1-AC3).
- G2 (b). The `run_one` comment says a tab can now reach the spec, and three fixtures pin today's output for a US byte in a command and for a criterion missing both `exit:` and `stdout:` (cc-precheck AC1-AC4).
- G3 (c). The cf-overwrite note resolves legacy tokens before it compares, `researcher` is pinned, and the misplaced comment moves back (cc-overwrite AC1-AC3).

## Decisions

1. **Three units, not one.** Lane rules alone would allow one full-lane unit (the heaviest file sets the lane). Two other limits force the split. First, one contract cannot hold three surfaces' criteria in 3072 bytes: the three contracts total 8,343 bytes, and merging them would save only the shared headings, well under 1 KB. Second, (a) is test-only and measures `small`, so on its own it skips the reviewer; folding it into (b) or (c) would only add review cost. Ids: `cc-session` (a), `cc-precheck` (b), `cc-overwrite` (c). New cases: `(cpd-1)`-`(cpd-3)`, `(cfo-3)`, `(cfo-4)`. `(cfs-2)` and `(cfs-4)` keep their names.
2. **Order.** cc-session → cc-precheck → cc-overwrite. Build is sequential. The units share no file except `CHANGELOG.md` (one `[Unreleased]` bullet each, no version bump), so any order works and they could share a wave later.
3. **cc-session count rule.** A non-root run prints five `OK (cfs-n)` lines and no `SKIP`. A root run prints four OK lines and one `SKIP (cfs-4) running as root, directory mode is not enforced`. The criteria count OK lines and assume the non-root build user (uid 1000), as cf-session did. The hook is not changed.
4. **cc-precheck pins today's behaviour.** Probed 2026-11-20 in a temp repo: a command holding `\037` prints `criterion 1: fail exit=0 want=b` (the byte splits the fields, so it fails closed). Neither `exit:` nor `stdout:` prints `criterion 2: fail exit=0 want=none`. The same criterion marked long prints `criterion 3: deferred long`. No code line changes (AC3 counts non-comment diff lines against 878bc48b). Lane: `unit-size.sh` prints `small`, but the owner wants a reviewer on this gate script, so dispatch with `--at-least full` (measured `lane: full files=3 reason=at-least`). Mirror: `cmp` first, then `--update --force-render`.
5. **cc-overwrite reuses the migration.** The note loop compares against `migrateLegacyPersonaTokens(prior)` without `logNote`, through the existing `LEGACY_PERSONA_MAP`. Probed: today `--overwrite --personas=reviewer` over `["planner","repo-historian","reviewer"]` prints no note. `researcher` already works (probed) and gains its pin `(cfo-4)`. `bin/cli.js` has no `.claude/` copy, so there is no mirror criterion.
6. **Differential, as the cf-overwrite reviewer ran it.** `criteria/cc-cli-diff.sh <rev>` runs 9 install scenarios (fresh `--yes`, `--overwrite --yes`, opt-in drop, plain `--overwrite`, legacy with `--personas=` and plain, `researcher` drop, `--update`, adding `scribe`) on `<rev>` and on the working tree. Both sides run in the same path with a fresh `HOME`. It compares exit codes, md5s of the installed tree, and stdout without `Note:` lines.

Assumptions: the build user is not root; `878bc48b` is the pre-unit state of `bin/review-precheck.sh`. The differential compares against the unit's parent, `527e8ae6`, not the last `bin/cli.js` commit (`c0fe7b5c`): 20 other files changed in between, so an older revision makes every scenario differ (amended 2026-11-20 before review; found by the cc-overwrite writer).

## Units

Each targeted criterion carries a `mutation:` line. Contract sizes were checked by hand and by `tests/plan-size-cap.test.sh`, which now checks undated folders.

### cc-session (a), lane small (measured `files=2 reason=contract`)
Contract: `docs/plans/crsi-cleanup/contracts/cc-session.md` (2,461 bytes). Affected: `tests/improvement-ledger.test.sh`, `CHANGELOG.md`. Only `tests/validate.sh` runs the suite. `criteria/cc-session-rc.sh run1|run2` runs the suite against a scratch hook that exits 3 on the prompting run or on the already-seen run. At HEAD it prints `(cfs-1) (cfs-3) (cfs-4) (cfs-5)` for run1 and nothing for run2; after the fix it should print the run1 list plus `(cfs-2)`, and `(cfs-2)` for run2.

### cc-precheck (b), lane small as measured; dispatch `--at-least full`
Contract: `docs/plans/crsi-cleanup/contracts/cc-precheck.md` (2,973 bytes). Affected: `bin/review-precheck.sh` (comment only), `tests/review-precheck.test.sh`, `CHANGELOG.md`, `.claude/bin/review-precheck.sh`, `.claude/persona-config.json`. `criteria/cc-precheck-tab.sh` reverts a scratch copy to the old tab split and prints the failing `(cpd-n)`. At HEAD it prints nothing, because the cases do not exist yet. The same mutation fails exactly `(cpc-1) (cpc-2)`, so the copy is complete. Pins: `crsi-followups/criteria/cf-precheck-pins.sh`.

### cc-overwrite (c), lane full (measured `reason=sensitive`)
Contract: `docs/plans/crsi-cleanup/contracts/cc-overwrite.md` (2,909 bytes). Affected: `bin/cli.js`, `tests/cli-backfill.test.js`, `CHANGELOG.md`. Pins: `crsi-followups/criteria/cf-cli-pins.sh` (23 suites, escalation-retired in all three modes). The differential was checked read-only in a git-archive copy:
- `diff: ok` against itself, and against c0fe7b5c~1, where only the notes differ (that copy held the rest of the tree at HEAD, which is why it missed the trap above)
- `differs` against 14e3098e~1 (old reviewer body)
- `diff: ok` with the intended fix applied, and the suite stays green
- `differs` on scenarios 3, 5 and 7 when the note is followed by a file delete

## Read-only runs before the build

Run at 66b4fc1e:
- cc-session: 1 prints nothing; 2 prints `(cfs-1) (cfs-3) (cfs-4) (cfs-5)`; 3 prints `1` then `0`; 4 prints `52` then `0`.
- cc-precheck: 1 prints nothing; 2 prints `2`; 3 prints `0`; 4 prints `0`; 5 prints `pins: ok`; the `cmp` in 6 passes.
- cc-overwrite: 1 prints `2`; 2 prints `diff: ok`; 3 prints `0` then `1`; 4 passed in the batch-2 run.
- Read only: the `--update` and validate.sh criteria.

Every criterion parses with the precheck's own `crit_items`; long runs are marked only on validate.sh.

## Not included

- (d) cf-plancap rename and shallow-clone dating, and (e) re-checking the swarm-parallel and crsi-memory mirror criteria: deferred by the owner.
- The cf-overwrite note's string-typed `personaSelection` substring match: the schema rules it out, and the same holds for the existing read at `bin/cli.js:2460` (reviewer note, not a new risk).
- BWK/macOS awk splitting `\037`: no such awk here to test with; the reviewer read its source and expects it to split the same way.

## Open Questions

None.

## Scribe update hint

No new domain term. If the scribe records the close-out, note that (a)-(c) of the 2026-11-20 open follow-ups are planned here, and (d) and (e) stay open.

## Dispatch section

- cc-session: `docs/plans/crsi-cleanup/contracts/cc-session.md`
- cc-precheck: `docs/plans/crsi-cleanup/contracts/cc-precheck.md` (`unit-size.sh --at-least full`)
- cc-overwrite: `docs/plans/crsi-cleanup/contracts/cc-overwrite.md`
