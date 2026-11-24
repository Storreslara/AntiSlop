# Changelog (lead-programmer digest log)

Dated log of persona-driven work in this repo. Distinct from the project's
own `CHANGELOG.md` (which tracks plugin version releases for consumers).

## 2026-11-23 (context-guard: handoff button and handoff document, complete; command name and newest-wins follow-ups)
Plan `docs/plans/2026-11-23-context-guard.md` (v3). Eleven units, each at reviewer PASS (contracts in `docs/plans/context-guard/contracts/`): cg-hint-off `dda9c86a`, cg-scaffold `be9a73f8` (fix1), cg-consume `4ee4c05b`, cg-consume-harden `b1771605`, cg-writer `fada4b90` (fix1), cg-handoff-doc `877d654c` (fix1, fix2), cg-doc-status `e2b3f481`, cg-button `05837b9f`, and three follow-ups on the same plan: cg-command-name `2a0e3a0d` (command renamed to `/cg-handoff`), cg-honest-docs `b5dc3176` (manifest and docs no longer promise the cut auto-write) and cg-newest-wins `71bf016d` (newest write wins). No tracker issue exists for any of these units (cg-command-name, cg-honest-docs and cg-newest-wins included), so none were closed.
- **What shipped:** the `context-guard/` plugin. One band button, "New session with handoff" (hotkey 1), writes a handoff document, arms it and clears. `/cg-handoff [disarm]` writes or cancels one by hand (renamed from `/handoff`, which the host refused because the `handoff` skill holds it). A `SessionStart` (clear) hook loads the armed handoff once. Newest wins: a typed `/antislop:handoff-clear` note written after the armed handoff loads instead, and every context-guard write sets a pending typed note aside to `.claude/handoff/superseded/`. The handoff document holds facts collected by code and the previous model's summary under nine headings, with a secret scrub and a 9,000-character JSON cap. Clicking needs `/tui fullscreen`.
- **Owner cuts:** cg-threshold (auto-write at 70 and 80 percent), the "Fresh session" button, and v2-keybind-doc with the S1 keybinding spike (superseded by the button). Dropped contracts are in `docs/plans/context-guard/dropped/`.
- **Glossary:** `CONTEXT.md` gains **handoff document** and a dated line on **session handoff** (two stores). `docs/harness-glossary.md` gains **conflicting**, **PASS by citation**, **armed generation** and **context-guard store**, routed as harness terms by the routing rule (they need the marker and hook mechanics). The plan's scribe hint put the last two in `CONTEXT.md`; that was not followed, for this reason.
- **Conventions** (`conventions.md`): the plugin module API, the quiet validate wrapper, mutation-runner exit behaviour, anchored parses, `unknown (reason)`, `pkill -f`, callers-only `serial()`, a host command name must be free, and contract prose checked against the code before it is written down. The `|| true` rule was already recorded (ms-install) and is not repeated.
- **Open follow-ups from the PASS notes (not blocking):**
  - Done: the stale README and manifest cleanup (cg-honest-docs). The manifest and README no longer advertise `autoAtPercent` or the `userConfig` warn and auto entries; the launch line in `MANUAL-ACCEPTANCE.md` uses absolute paths and includes the antislop `--plugin-dir`.
  - Button: when `command.run('clear')` and `prompt.fill` both throw, no message shows (`press.ts:22`). The earlier note that the hook never yields (`register.tsx:38`) predates cg-command-name, which added yields at `register.tsx:34` and `:38`; re-check whether a lower `AbovePrompt` hook is still hidden.
  - Citation search reads the whole `.pass`, so a match on line 1 counts; it should read only the lines after line 1 (`doc.ts`). An equal-second timestamp reads PASS; it should read conflicting.
  - The `conflicting (...)` pointer is cut to 80 characters for ids longer than about 11 (`doc.ts:157`). `k in counts` should be `Object.hasOwn` (`doc.ts:153`).
  - The commit is taken from anywhere on line 1 (`doc.ts:25`); a NaN timestamp can flip a verdict (`doc.ts:20`); the non-array `boundPlan` branch leaves `session` uncapped (`doc.ts:142`).
  - Writer: a nested `serial()` blocks later writes; disarm has no catch for the new no-project throw; a whitespace or relative cwd is accepted (`handoff.ts:34`).
  - Test gaps: serial removal (button write, disarm), fill after a successful clear, the failure reason in the toast, lowercase-only commit hex.
  - Live-unproven: clicking in fullscreen, `$.fs.list` dotfiles, the `systemMessage` display on a partial archive.
  - Naming: code and CHANGELOG say "partial archive", the plan and `MANUAL-ACCEPTANCE.md` say "partial move" (owner item 2).
  - Stale wording, out of scribe scope: two comments still say "typed wins", at the plan's D5 title and `context-guard/hooks/consume-handoff.sh:2`.
  - Hotkey `1` may clash with another plugin's band.
  - The host-written untracked `context-guard/tsconfig.json` is in the tree; it is not ours to stage or delete.
- **Owner must do:**
  1. Decide the citation rule and equal-second rule, then dispatch a fix unit for the follow-ups above (context-guard files are out of scribe scope).
  2. Pick one name for the partial-archive event: code and CHANGELOG say "partial archive", the plan and MANUAL-ACCEPTANCE say "partial move".
  3. Launch with the launch line in `context-guard/MANUAL-ACCEPTANCE.md`, try the "New session with handoff" button live in a fullscreen session, and record each live result on its `Result:` line. The scribe did not run these checks.
  4. Set the minimum Claude Code version for function hooks. The API was read from the 2.1.330 binary, and the plugin needs `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`.
  5. Update the plan (the plan is at its size cap, so use an appendix): line 3 still says "draft for owner approval"; the status block around lines 137-146 still says cg-handoff-doc FAILed and cg-button follows (all eight are PASS); line 190 says the v2 wrong-commit case is fixed, but that holds only for body lines.

## 2026-11-22 (mod-suite: AntiSlop Mod Suite, complete)
Plan `docs/plans/2026-11-22-mod-suite.md`, five units, each at reviewer PASS (contracts in `docs/plans/mod-suite/contracts/`): ms-ctxbar `fd125894`, ms-specbar `848f1ccf` (fix1 contract ms-specbar-fix1), ms-install `bd49a786` (code `99df9ce9`, owner settings commit `1b0ec55c`; fix1 contract ms-install-fix1), ms-handoff-cmd `00e1f6af`, ms-handoff-inject `8078842f`. No tracker issue names any of the five units, so none was closed.
- **What shipped:** a 10-cell context bar on status line line 1 (green, yellow at a per-model token threshold, red at 80% of the window); a blue N/M spec bar from `hooks/scripts/active-spec.sh` for the session that chose a plan; `templates/settings-fragment.json` and `--update` backfill of `statusLine`, never overwriting one; `/antislop:handoff-clear` and the session-start hook that loads `.claude/handoff/next.md` once after `/clear`.
- **Glossary:** **active spec** and **session handoff** added to `CONTEXT.md`.
- **Conventions recorded** in `.claude/wiki/conventions.md`: the `|| true` rule for a final `grep -c` that expects 0; self-contained `run:` lines, since `review-precheck.sh` ignores a "Prefix every run with" line; `abtest-arms` fails on uncommitted `hooks/` edits.
- **Open follow-ups** (from the PASS notes; not blocking):
  - ms-ctxbar: the plan's Decision 2 fallbacks (`current_usage` when `used_percentage` is null, `model.id` when `display_name` is missing) were not built; the owner accepted that. The red-cap check in criterion 3 is not tested: no test or mutation confirms the cap at `redAtPercent`.
  - ms-specbar: a unit still counts when its commit later fails review (accepted side effect).
  - ms-handoff-inject: S0 measured a trivial jq hook, not the real `session-start.sh` (about 0.3 s here); the handoff moves to `consumed/` before output is emitted, so a late output would consume it and load nothing. The consumed archive has one-second file names, so two clears in one second overwrite an archive copy (a loss of the archive only, never a double load). The header still says "Four jobs". Startup-only tests cover `source` values other than clear; the rest were checked by hand.
  - ms-install: `.claude/reviewed/ms-install.fail` (00:07Z, criterion 2 contract defect) is still on disk beside the later `ms-install.pass` (00:17Z); the fix1 contract superseded it.

## 2026-11-21 (sp-proofbreadth: wave proof breadth, docs only)
Unit `sp-proofbreadth`, PASS at `1e7672cb` (baseline `c920d04f`; contracts `docs/plans/swarm-parallel/contracts/sp-proofbreadth.md` and `sp-proofbreadth-fix1.md`; no tracker issue). Lane raised to medium by the owner (the proof decides whether units may run in parallel, so a small lane would skip the reviewer). One FAIL on sonnet, then PASS. This closes the "proof breadth" and "path normalisation" items of the swarm-parallel follow-ups below.
- **What changed in `bin/wave-proof.sh`:**
  - A test is a tracked `tests/**/*.test.sh` or `*.test.js` outside `fixtures/`; a failed `git ls-files` ends `proof: unmeasurable no test list` (exit 2, outside git).
  - A test names a path by a whole path piece, not a substring, and only for paths a unit alone writes (the wave-proof test-read compares the tests each unit names or writes).
  - Entries drop a leading `./` and a trailing `/`; a directory overlapping a file or directory inside it is a `write-overlap` on the shorter.
  - Backticks in `## Depends on` bullets are dropped, so the order edge is seen.
  - `test-read` checks both units' named-or-written tests, in both directions; a file both units write is left to `write-overlap`.
  - Fix1 rules: a token that is exactly `/p` names p; a directory d is named by a token containing `/d/`.
  - Tests: `tests/wave-proof.test.sh` gains (wp-10) to (wp-17).
- **Result:** sp-flags plus sp-stamp now gives 14 fail lines (was 89 when sp-proofbreadth was specified; the earlier review note recorded 170 on an older tree): 1 order, 1 registry, 2 release-file, 5 test-read, 5 write-overlap. Still not independent, correctly (re-run by me).
- **The FAIL and its cause:** the first version had two false passes. `ends()` required the token to be longer than `/p`, so a token exactly `/p` named nothing; and a directory was named only by a token equal to d, ending `/d` or starting `d/`, so `../shared/util.js` never named `shared/`. Fix1 added the two rules above. The reviewer also noted the criterion-2 list wording was outside the precheck `then` grammar.
- **Documented limits and open notes (recorded, not fixed):**
  - Dash-glued directory tokens (`-lib/x`) are not named.
  - Directories named only by split pieces (`path.join(R, "hooks", "scripts")`) or case variants are not seen.
  - The `d[m] != 1` guard in `bin/wave-proof.sh` is unpinned: turning on basename matching for directories survives the suite. Deleting the both-write exclusion (`comm -23`) was also unpinned at the first review.
  - `#!/usr/bin/env` and `/dev/null` name `bin/` and `dev/`; this fails safe (an extra fail, never a false pass).
  - `review-precheck.sh` reads criteria only from `--contract`, so in a fix round it prints a false fail for the original contract's criterion. Owner decided 2026-11-21 to leave it; no unit (`.claude/orchestrator-rulings.log`).
- **Not verified in this pass:** I re-ran only the sp-flags plus sp-stamp proof; I did not re-run the reviewer's mutation experiments or the wp-10 to wp-17 cases individually. The `.claude/reviewed/sp-proofbreadth.pass` marker was not re-read beyond the rulings line.

## 2026-11-21 (swarm-parallel build, post-plan, docs only)
Plan `docs/plans/2026-11-19-swarm-parallel.md` (appendix and contracts under `docs/plans/swarm-parallel/`), unit ids `sp-*`. Eight build units reached reviewer PASS (markers `.claude/reviewed/sp-<unit>.pass`). **No wave has run yet.** The build adds the means to run 2 or 3 lead-programmers in parallel git worktrees; nothing has exercised it end to end.
- **Spike (sp-probe, sp-record; `docs/plans/swarm-parallel/spike-result.md`): `verdict: revise`.** One probe worktree agent showed (1) the worktree is based on `origin/master` (`96bd0179`, 88 commits behind local master), not on the dispatch baseline, which is not its ancestor, and (2) every hook ran with the main clone as project dir, so the pending-review flag landed in main and the path gates (`writer-scope-gate.sh`, `harness-integrity-gate.sh`, `protected-paths.sh`) cannot see worktree writes. The worktree also had no `.claude/reviewed` or `.claude/bookkeeping`, and a compound Bash command is refused there.
- **Amendment decisions** (plan "Convergence follow-ups", A1-A5): the writer resets to the named start commit; criteria run through `review-precheck.sh --criterion <n>`; the reviewer's precheck `scope:` lines replace the blind stop gate; the join re-judges scope; build order sp-join, sp-wave, sp-docs. Owner answers: Open Question 1 (a), the S0 prediction stored as an `open-problem` name; Open Question 2 (a), allow the worktree reset and precheck, a refusal parks the wave; Open Question 3 (a), accept the blind path gates and rely on the join checks and the reviewer precheck; Open Question 4 (a), the join unit's writer runs and commits the regeneration (`node bin/cli.js --update --force-render`).
- **Landed units (PASS commit):**
  - sp-flags `8e1e0785`: the pending-review flag names its unit; a reviewer's stop clears its own flag.
  - sp-route `ab9af02d`: the route gate blocks only the same unit.
  - sp-stamp `8a594ade`: a writer-dispatch stamp per unit.
  - sp-proof `04af6782`: `bin/wave-proof.sh`, prints `proof: pass|fail|unmeasurable`.
  - sp-specwaves `52571d07`: spec-master plans a `## Waves` section (`agents/spec-master.md:232`).
  - sp-join `a78e6325`: `bin/wave-join.sh`, after ten FAILs and a redesign (below).
  - sp-wave `8a810e55`: the `## Wave dispatch` section of `agents/orchestrator.md` and in-wave review ownership.
  - sp-docs `83d5d2ed`: CONTEXT.md entries (wave, swarm, wave plan, wave proof, wave baseline, join step, release file, append-only registry), ADR 0048, dated pointers in ADR 0037 and ADR 0044. I verified those entries and the ADR exist and read consistently with `bin/wave-join.sh`; I did not duplicate or edit them.
- **sp-join: ten FAILs, then a redesign.** The first version merged into the checked-out tree and repaired it afterwards; each review (ten `FAIL sp-join` blocks in `.claude/reviewed/sp-join.fail`) found another corner of that tree-writing step. Owner directives in `.claude/orchestrator-rulings.log`: after FAIL 4 (ladder exhausted) drop the agent-memory tolerance and delete the preserve/restore code; after FAIL 6 a regeneration staging rule, then after FAIL 7 move regeneration out of the join; after FAIL 8 the join removes no worktree; after FAIL 9 a plumbing-only join (temporary index, commit-tree onto `refs/heads/wave/<id>`, no work-tree writes); after FAIL 10 run the 3-way apply with an empty scratch `GIT_WORK_TREE` as cwd. The orchestrator now fast-forwards (`git merge --ff-only --no-overwrite-ignore --no-autostash`), removes worktrees, and has the join unit's writer regenerate, as separate steps. Lessons recorded as harness terms in `docs/harness-glossary.md`: **convergence by deletion**, **human-directive loop**, **apply --3way work-tree leak**, **ff-only ignored-file overwrite**.
- **Not verified in this pass:** no wave was run, so the worktree reset and the single-command precheck have never been tried inside a worktree (the spike measured the missing pieces, not these); the path gates stay blind in worktrees (owner accepted, Open Question 3); I re-read the files below but did not re-run the reviewers' mutation experiments.
- **Open follow-ups, recorded and not acted on** (from reviewer notes and rulings; each re-checked against the file named where I could):
  - Flag-unit parse mismatch: the ruling cites `stop-gate-core.sh:54` reading the unit from the first matching line while the route gate and `--unit` use `tail -n 1`. Today the parse is at `hooks/scripts/lib/stop-gate-core.sh:56` and pipes `sed ... | head -n 1`; `bin/unit-bookkeeping.sh:218` uses `tail -n 1`. A defer reason ending in ` unit=x` could still spoof the first-line read. An unanchored-regex mutation also survives.
  - `bin/wave-proof.sh` test-read check is too broad on real contracts (sp-flags plus sp-stamp gives 170 fail lines; fixtures under `tests/` count and basenames match as substrings), so most real waves would fail the proof. It does not normalise `./` paths or backticked `## Depends on` bullets, which gives false passes. **Closed 2026-11-21 by sp-proofbreadth (`1e7672cb`, entry above): the test-read breadth and the `./` and backtick normalisation are both fixed; the same re-run now gives 14 fail lines (89 on the tree at spec time).**
  - The spec-master Plan waves bullet (`agents/spec-master.md:232-238`) does not mention `--join-owns`, which `bin/wave-proof.sh:2` accepts.
  - A relative `TMPDIR` makes `bin/wave-join.sh` fail closed (`join: unmeasurable read-tree failed`) and leave an untracked `tmp.XXXX/` in the work tree; fix noted by the reviewer: `W="$(cd "$W" && pwd -P)"` after `mktemp`.
  - Residual join risks: a user-configured merge driver still runs inside the 3-way apply (reproduced by the reviewer), and `BASH_ENV` is named as a residual risk in the sp-join PASS ruling (`.claude/orchestrator-rulings.log`; I found no other write-up of it). The FAIL 10 reviewer also found that case variants of `.claude/` and protected paths are not folded.
  - The sp-wave reviewer notes (nine in the marker, seven open): (1) a missing or crashing `wave-proof.sh` (no `proof:` line, e.g. exit 127) falls through to fan-out at `agents/orchestrator.md:157`; (2) `join: unmeasurable` is not handled in item 7; (3) `flag defer|skip` without `--unit` annotates every in-flight flag; (4) `templates/persona-protocol.md:246` and `:259` still state the one-unit-mid-review rule and the clear-every-flag stop unqualified; (5) "parks the wave" has no procedure; (6) fix-branch naming for the join is unstated; (7) the writer reset rule lives only in the orchestrator text, not `agents/lead-programmer.md`; the marker's other two notes (the intro line at `agents/orchestrator.md:156` matching `agents/spec-master.md:236-238`, and the mutation runs) are confirmations, not defects.
  - ADR 0048 numbers the FAIL-routing rule Decision 6 (`docs/adr/0048-wave-dispatch-with-per-unit-review.md`); the plan and `appendix.md` call it Decision 9. The wave proof CONTEXT.md entry also lists the fail kinds but omits `proof: unmeasurable`.
  - Unproven: the worktree reset and the single-command precheck inside a worktree (above); the path gates blind in worktrees (owner accepted).

## 2026-11-20 (crsi-cleanup post-plan, docs only)
Plan `docs/plans/2026-11-20-crsi-cleanup.md` (contracts and criteria under `docs/plans/crsi-cleanup/`), unit ids `cc-*`. Three units reached their gate on master (baseline 2081c86e). Gates: cc-session 1c742b59 (small-lane check, no reviewer), cc-precheck 527e8ae6 (reviewer PASS, full lane), cc-overwrite 04db54a5 (reviewer PASS; a revert-and-reapply replay of 356ed209 on top of the amended contract).
- This plan closes follow-ups (a), (b) and (c) of the 2026-11-20 crsi-followups entry below. Follow-ups (d) and (e) stay open; the owner deferred them and nothing acts on them.
- (a) cc-session: `(cfs-2)` requires exit 0 on both hook runs. `(cfs-4)` prints `SKIP (cfs-4) running as root, directory mode is not enforced` instead of OK when the suite runs as root, so a skip is never counted as an OK. Count rule: a non-root run prints five `OK (cfs-n)` lines and no SKIP; a root run prints four OK lines and one SKIP. The full suite is 52 OK, 0 SKIP at uid 1000. The root path was not exercised (the build user was uid 1000).
- (b) cc-precheck: the `run_one` comment says a tab can now reach the spec. Fixtures `(cpd-1)` to `(cpd-3)` pin today's output. A literal `\037` byte in a criterion's command prints `criterion 1: fail exit=0 want=b` (the byte splits the fields, so it fails closed). A criterion with neither `exit:` nor `stdout:` prints `want=none`, and the same with a long-run marker prints `deferred long`. No code line changed.
  - Wording correction: the CHANGELOG.md bullet and the `(cpd-1)` label say "a spec holding a US byte fails closed". The fixture puts the byte in the command, not in a spec. A US byte only in the `stdout:` spec prints `criterion 1: judge stdout exit=0`, not a fail (the reviewer's probe; not re-run in this pass). The contract's wording was about the command, and that is the accurate statement.
- (c) cc-overwrite: the `--overwrite` note compares against the legacy-token migration of the prior selection (it reuses `LEGACY_PERSONA_MAP`, with no second table and no `logNote`). A prior selection holding `planner` or `repo-historian` prints the note for `spec-master` or `scribe`. New pins `(cfo-3)` and `(cfo-4)` (researcher). The "preserve every judgment-driven field" comment is back above its assignment.
  - Known limit, owner-accepted 2026-11-20: a schema-breaking prior `personaSelection` (a string, or an array holding a legacy token plus a prototype key such as `constructor`) makes an explicit `--overwrite --personas=...` or `--overwrite --yes` exit 1 at `bin/cli.js:2648`, after the agents are re-copied. Bare `--overwrite` and `--update` already crashed on those inputs before this plan, and the schema rules them out. The line was checked; the crash was not re-run in this pass.
- Two contract-process lessons are recorded as harness terms in `docs/harness-glossary.md`, not in `CONTEXT.md` (they describe gate and dispatch plumbing, not domain terms): **baseline replay** (an amended contract fails `changed-since-baseline`, and a replay is the working remedy) and **unit-parent differential** (a differential criterion names the unit's parent, not an older revision).

## 2026-11-20 (crsi-followups post-plan, docs only)
Plan `docs/plans/2026-11-20-crsi-followups.md` (appendix `docs/plans/crsi-followups/appendix.md`), unit ids `cf-*`. Six units reached their gate on master (baseline b5a28b50 / abab72a5; final commit c0fe7b5c). F7 (adapter reviewer ports) was dropped by owner decision; `git grep improvement-ledger -- adapters` is empty. Gates: cf-reviewer 14e3098e (PASS), cf-ledger 72cd89c2/fa770bda (small-lane check), cf-session 9c38c560 (PASS, after a fix contract), cf-plancap dd339933 (small-lane check), cf-precheck 878bc48b (PASS, full lane), cf-overwrite c0fe7b5c (PASS).
- The `advisory` glossary entry now says an INSUFFICIENT-CONTEXT verdict under `off` writes no ledger line (`CONTEXT.md`, **advisory outcome record**). This closes the il-advpass follow-up listed under 2026-11-19 above: `agents/reviewer.md` says to skip the call, and `improvement-ledger.js advisory` accepts only PASS or FAIL.
- Convention: a plain `bin/cli.js --update` does not regenerate a `.claude/` copy after a same-plugin-version edit. Mirror criteria must use `--update --force-render`, and hook or helper copies need a byte comparison. Recorded as **plain-update mirror blind spot** in `docs/harness-glossary.md`; it is harness plumbing, so it is not in `CONTEXT.md`. The ASCII unit separator in `crit_items` gets no glossary line: it is an internal field delimiter of one script, not a term a reader of the harness needs.
- Open follow-ups, recorded and not acted on. Taken from the unit reports, not re-verified in this pass:
  - (a) cf-session: (cfs-2) still does not check the exit status on either run; (cfs-4) prints OK when skipped as root, which inflates the OK count. Closed by crsi-cleanup (cc-session; see the entry above).
  - (b) cf-precheck: the `run_one` comment should say that a tab can now reach the spec and that the `then` regex accepts only spaces. A literal US byte in a criterion command shifts fields (it fails closed) and is untested. No fixture covers a criterion with neither `exit:` nor `stdout:`. The BWK/macOS awk path was untested. Closed by crsi-cleanup (cc-precheck; see the entry above).
  - (c) cf-overwrite: a prior selection holding legacy tokens is read raw, so `--overwrite --personas=reviewer` over it drops spec-master and scribe without a note (this matches the contract's letter). `(cfo-2)` does not cover `researcher`. The "preserve every judgment-driven field" comment in `bin/cli.js` now sits above the new loop. Closed by crsi-cleanup (cc-overwrite; see the entry above).
  - (d) cf-plancap: a renamed contract is dated under its new name only. A shallow clone could date a contract by the shallow boundary.
  - (e) The swarm-parallel and landed crsi-memory contracts used plain `--update` in their mirror criteria. Re-check them before any further dispatch.

## 2026-11-19 (crsi-memory post-plan, docs only)
Plan `docs/plans/2026-11-19-crsi-memory.md`, unit ids `il-*`. All thirteen units reached their gate (commit range 96bd0179..d27e7a0a). The ADR is `docs/adr/0047-self-improvement-is-proposal-only.md`. ADR-0038 gets a dated correction amendment: its still-armed list named a removed stop-gate test+lint check and omitted `writer-scope-gate.sh` and the non-H3 checks of `dispatch-hygiene.sh`; its review-join note named a retired stamp and the wrong gate file. The new terms are in `CONTEXT.md` (improvement ledger, persona-system edit, held-out surface, surface class and others) and `docs/harness-glossary.md` (gate ledger entry).
- Open follow-ups from the il-advpass and il-optimizer reviews, not fixed: `advisory` top-level usage still shows `--classes` as required; plan D9 text not updated; the reviewer's instructions do not say what to do for an INSUFFICIENT-CONTEXT verdict under `off` (`advisory` rejects that verdict with exit 2); a digest cap below about 55 bytes still prints its header; reversing the digest sort is not caught by a test; `--overwrite --yes` leaves the optimizer's file on disk; a `decide` reason with a newline can split a digest row; the adapter reviewer ports still carry the old wording.
- `tests/plan-size-cap.test.sh` skips contract directories without a date prefix (`docs/plans/crsi-memory/contracts/`, `docs/plans/swarm-parallel/contracts/`). The owner chose to leave it; contract sizes were checked by hand (each at most 3072 bytes).
- `review-precheck.sh` splits criterion fields on tabs and bash merges empty fields, so a criterion with no `stdout:` line loses its long-run flag. The crsi-memory criteria were reworded to avoid it (appendix CHK22); the parser is unchanged.
- Session-start version line (il-rescore-prompt): `2>/dev/null` follows the redirection, so a missing `.version-seen` prints a bash error on the first run (exit stays 0); a plugin version containing whitespace never matches.

## 2026-11-02 (lean-pipeline-2, 0.34.0)
Plan `docs/plans/2026-11-02-lean-pipeline-2.md`, unit prefix `l2-`. Every claim below was re-read in the code at its own HEAD; the ADR is `docs/adr/0046-lean-pipeline-2.md`. Product changes are in `CHANGELOG.md`.
- Reviewer drops the 1h cache TTL (l2-ttl). `agents/reviewer.md:1-10` has no `cacheTtl`; `tests/validate.sh:277-286` fails when the line returns. The net saving is about $6.0 over 25 A/B runs, 4.7% of Arm B, not the $10.1 the investigation first estimated, because 14 cross-run cache hits are lost (`docs/plans/2026-11-02-lean-pipeline-2.md:25-33`; measured from run streams that are not committed, so not re-measured here).
- Slimmer reviewer and lead-programmer bodies (l2-slim). The lead-programmer row drops Structural questions and Continuing after a FAIL (`bin/cli.js:817-850`); the reviewer row drops Teammate Write/Edit fallback and Pending-review flag (`bin/cli.js:851-880`); the reviewer preloads `antislop:roast-work` only (`agents/reviewer.md:8`). Deployed bytes now: reviewer 42,940, lead-programmer 24,917 (they were 45,770 and 29,325).
- `Review gating:` and `Constitution:` header lines and `unit-bookkeeping.sh repo` (l2-bkhdr). The review header prints both lines after `Reviewer model:` (`bin/unit-bookkeeping.sh:74-80`); `repo` prints `repo: small|large files=<n> lines=<n>` and fails closed to large (`bin/unit-bookkeeping.sh:224-241`).
- `review-precheck.sh --blast-radius` (l2-prebr, l2-revprose). The flag appends `blast-radius.sh` output as `br ` lines, or `br blast-radius: unavailable` (`bin/review-precheck.sh:21`, `bin/review-precheck.sh:193-199`); the reviewer runs the precheck with it and does not run the script again (`agents/reviewer.md:16-37`).
- Small-repo explorer skip (l2-orch). In the medium lane the orchestrator skips the explorer on `repo: small` (`agents/orchestrator.md:63-65`).
- A/B scoring fix (l2-abfix). A `stalled-human` row scores `complete` when its only stall cause is a permission denial in an otherwise clean run (`success`, `is_error` false, `exit_code` 0) and every required check passed, so `run_pass` is true (`eval/abtest/lib/make-row.py:61-87`); the stream summary emits `is_error` and `exit_code` (`eval/abtest/lib/stream.py:166-167`); e03 and e05 accept `CONTEXT.md` (`eval/abtest/fixtures/e03-rename-query/allowed-paths.txt:6`, `eval/abtest/fixtures/e05-tags-feature/allowed-paths.txt:6`).
- H4 size warning dropped (l2-h4). H4 now checks only the five contract fields (`hooks/scripts/dispatch-hygiene.sh:437-458`).
- Stop-gate hardening (l2-gatemsg, l2-ports, l2-sg1, l2-sg2). The unrecognised-namespace stop text names `unit-bookkeeping.sh flag defer|skip` (`hooks/scripts/lib/stop-gate-core.sh:54`) and a marked flag keeps mode 644 (`hooks/scripts/lib/reviewer-route-gate-core.sh:100`); the codex and cursor stop gates reset `writer_lane` before sourcing the core (`adapters/codex/hooks/scripts/stop-gate.sh:102`, `adapters/cursor/hooks/scripts/stop-gate.sh:72`); the marker check runs before the WIP sentinel and a trip deletes the sentinel (`hooks/scripts/lib/stop-gate-core.sh:98-107`); the flag is written by `state_replace_pending_review` (`hooks/scripts/lib/state-access.sh:112-125`); the writer-dispatch stamp is touched from an `EXIT` trap only when the hook exits 0 (`hooks/scripts/dispatch-hygiene.sh:174-185`).
- `check` hardening (l2-ckhard). `unit-bookkeeping.sh check` escalates `criteria-mismatch` for a contract path with a `..` segment (`bin/unit-bookkeeping.sh:171`) and `index-flags` when `git ls-files -v` shows an assume-unchanged or skip-worktree file (`bin/unit-bookkeeping.sh:121-122`). An uncommitted or untracked tree is `fail uncommitted`, not an escalate (`bin/unit-bookkeeping.sh:120`).
- Scope parser and retired-escalation text (l2-scope, l2-retired). `us_entries` strips a trailing `:NN` or `:NN-NN` and expands one flat `{a,b}` group (`hooks/scripts/lib/unit-scope.sh:19-40`); the standing `.escalated` refusal says escalation is retired (`hooks/scripts/reviewed-path-gate.sh:95`) and `docs/trust-model.md:58` row 20 describes the stub.
- Tests (l2-tests). `tests/marker-write.test.sh:44` sources the real `marker_valid()` from `task-gate.sh` for PASS markers; the `code-bin` check reads `BIN_HELPER_FILES` with an awk range that survives a one-line array (`tests/escalation-retired.test.sh:48`).
- Knowledge (l2-scribe). `CONTEXT.md` and `docs/harness-glossary.md` mark the DECISION file and channel retired, say the OD-20 relaxation is a no-op since 0.32.0, and correct the decision-gate denial entry (the gate is a stub, not deleted; `hooks/scripts/human-decision-gate.sh:1-5`). ADR-0020 and ADR-0025 are marked superseded in part by ADR-0044. Six agent-memory notes that name the deleted `benign-command.sh`, `command_skeleton()` or `mentions_marker_dir()` carry a one-line deleted-in-0.32.0 note.
- Lesson. rv-scribe's first ADR-0045 draft had two factual errors (an inverted evidence source and a `fail` listed as an `escalate`; `docs/plans/2026-11-02-lean-pipeline-2/appendix.md:111`), so this unit read the code for every claim and cited `path:line`.
- Open for later, outside this unit's files. `hooks/scripts/lib/stop-gate-core.sh:30` still says the stamp is touched "at each gated dispatch" (it is each allowed one); `scripts/token-usage/agg.py:73`, `scripts/token-usage/agg2.py:47` and `scripts/token-usage/cache.py:41` identify the reviewer by the pair `roast-work` plus `ubiquitous-language`, so new reviewer transcripts are not attributed to it; `CHANGELOG.md:15` words the TTL saving as "it cost about $6.0 of $10.1"; ADR-0045's accepted-residual about `--skip-worktree` files is closed by `index-flags`.

## 2026-10-19 (abt-u13i/u13j post-PASS - answer key locked while an arm runs, OD-21, #626/#627)
- Reviewer PASS abt-u13i at 2f6f1d4a and abt-u13j at 3b44c210. Files: `eval/abtest/arms/common.sh` (`abtest_secret_paths`, `abtest_lock_secrets`, `abtest_unlock_secrets`; mode 000 on checks and fixtures, manifest, restore before scoring, fail closed, stale repair), `eval/abtest/run-matrix.sh` (`run_guarded` locks runs and both probes), `tests/abtest-lock.test.sh` (32 rows), OD-21 in `operator-decisions.md`, dated amendment in `docs/experiments/abtest-2026-10.md`, README note.
- Residuals recorded in OD-21: arm-writable manifest, same-ABT_WORK stale repair, orphaned arm after SIGKILL, `setsid` survives `reap_arm`, wider deny-rule bypass list. Convention: answer material must be listed in `abtest_secret_paths`. Glossary: new `secrets lock`; `canary probe` extended.

## 2026-10-19 (abt-u13h post-PASS - Arm B plugin copy drops two Bash gates, OD-20, #625)
- Reviewer PASS abt-u13h at f9ff9cbb (contract commit 3772adf5). Files: `eval/abtest/arms/common.sh` (`abtest_relax_bash_gates DEST`, called from `abtest_plugin_copy`, removes the Bash registrations of `harness-integrity-gate.sh` and `reviewed-path-gate.sh` from the copy's `hooks.json`, fails unless exactly two drop), `tests/abtest-arms.test.sh`, `docs/plans/antislop-vs-fable-evals/operator-decisions.md` (OD-20), `docs/experiments/abtest-2026-10.md` (dated amendment), `eval/abtest/README.md`.
- `hooks/` in the product tree is untouched; Arm A never uses the copy. Arm B is no longer exactly as shipped; the pre-registration discloses it. The third E3 B denial (`sed -n` on `.claude/agents`) is not fixed by OD-20. The Arm B probe hook census no longer lists the two Bash gates.

## 2026-10-18 (abt-u13g post-PASS - both arms allow all of Bash, OD-19, #624)
- Reviewer PASS abt-u13g at eca2c4fa (PASS marker under `.claude/reviewed/`; contract commits a93cf070, 4d337a22, 5b1e3436; implementation 0ccd30a6). Files: `eval/abtest/arms/common.sh` (`--allowedTools Bash` for both arms; 16 OD-17 find/sort deny rules and the read-only allow list removed; deny flags passed ahead of the allow), `tests/abtest-arms.test.sh` (117 to 81 rows), `docs/plans/antislop-vs-fable-evals/operator-decisions.md` (OD-19, binding, plus a dated pre-registration amendment superseding the 10 pilot rows under OD-14), `docs/experiments/abtest-2026-10.md`, `eval/abtest/README.md`.
- Trigger: the first real pilot (2026-10-18) stalled 4 of 10 rows (E3 B, E4 B, E5 A, E5 B) on permission denials of ordinary dev commands; 6 completed. The first review FAILed on a wrong "5 of 10" count copied into three docs; fix round eca2c4fa corrected it.
- Open follow-ups (reviewer, not fixed): `eval/abtest/README.md:46` conflicts with line 41 on a refused `find /`; the fix1 criterion-1 proof copies the gitignored `results.jsonl`; no fixture for a canary FOUND from an allowed find; unverified whether allow-all silences the parser safety checks or how the real CLI treats allow-all beside the root deny rules.
- Glossary (harness): **shared allowed tools** rewritten for OD-19; **anchored deny rule** marked historical.

## 2026-10-18 (abt-u13f post-PASS - canary control token and verdict fixes, OD-18, #623)
- Reviewer PASS abt-u13f at f7981fa4 (PASS marker written by the reviewer; contract commit af7cf231). Files: `eval/abtest/run-matrix.sh` (canary token checked before status; refused search with no token is `not-found`; `denied()` moved above the canary block and takes an optional DIR; new `no-control` verdict; probe lines `canary-denials` and `canary-control`), `tests/abtest-probe.test.sh` (93 to 117 rows), `eval/abtest/README.md` (step 2 and residual-risk text), `docs/harness-glossary.md` (`canary probe` entry amended; `control token` added).
- Open follow-ups (reviewer, not fixed): no test for the token in a turn-capped or timed-out run (only errored); usage-limit exit 75 runs before the token check, so `A=FOUND` with `B=usage-limit` shows only on rerun; whether a real arm runs the control step is checked only by the operator's canary re-run; about 895 `/tmp/abtest-home.*` dirs left by suites (`eval/abtest/arms/common.sh:95`).
- Not this unit: node server pid 3639545 (running about 1d22h from a scratchpad) predates abt-u13f and is not an abtest process.

## 2026-10-18 (abt-u13e post-PASS - shared allow set and anchored deny rules, OD-17, #622)
- Reviewer PASS abt-u13e at f8f9997e (PASS marker written by the reviewer; contract commit e8cd4eb5). Files: `eval/abtest/arms/common.sh` (`uniq` dropped from the allow set, 19 to 18 values; deny rules 6 to 16, anchored), `tests/abtest-arms.test.sh` (92 to 117 rows, fake claude, no usage), `docs/experiments/abtest-2026-10.md` (dated correction), `operator-decisions.md` (OD-17(a)-(c) rewritten, residuals stated). Closes the first four open follow-ups of abt-u13d.
- Open follow-ups (reviewer notes, not fixed): OD-17(b) names the quoted-flag residual for sort only (`find . '-exec'` also matches no rule); GNU sort abbreviated long options (`sort --out=FILE IN` writes, `sort --co=PROG` runs) match no rule; not material because `Bash(git *)` already lets an arm run programs. Nothing tests deny-before-allow evaluation order or the real matcher; the operator's probe re-run is the only check.
- Glossary (harness): shared allowed tools updated; new **anchored deny rule**.

## 2026-10-18 (abt-u13d post-PASS - shared read-only allowed tools, OD-17, #621)
- Reviewer PASS abt-u13d at 2840cff5 (PASS marker written by the reviewer; contract commit 12122bf0). Files: `eval/abtest/arms/common.sh` (16 read-only `Bash(<cmd> *)` allows and 6 write-form deny rules, shared by both arms), `tests/abtest-arms.test.sh` (69 to 92 rows), `docs/experiments/abtest-2026-10.md`, and `operator-decisions.md` (OD-17 and the 2026-10-18 pre-registration amendment, before the first run). Trigger: the first real probe stalled Arm B on a piped read-only grep (see the stall signal entry, abt-u13c). `lib/stream.py` unchanged.
- Open follow-ups (abt-u13e being contracted for the first four): OD-17(b) is wrong (`uniq IN OUT` writes OUT, no deny rule covers it); substring deny patterns `*-o*`/`*-ok*`/`*-exec*` over-match harmless reads; allowed cat/grep/find/ls can reach the harness root via relative paths or globs (OD-16(d) residual; the canary probe is the check); contract criterion 3 says exit 1, the suite exits 2; deny-before-allow evaluation order is untested (only the operator probe re-run tests it).
- Glossary: shared allowed tools (harness).

## 2026-10-18 (abt-u13c post-PASS - isolation probe stall signals, #620)
- Reviewer PASS abt-u13c at 8c1f341b (PASS marker under `.claude/reviewed/`; contract commit 0c47869a). Files: `eval/abtest/run-matrix.sh` (mention case accepts `stalled-human`; `probe: stall-signals` line; `probe-detail` denial lines; `denied()` helper; uniform-model other-models report), `tests/abtest-probe.test.sh` (70 to 93 rows), `docs/harness-glossary.md` (mention case corrected; stall signal added).
- The probe's mention case used to fail a correct answer that needed one permission approval. Now a stall is reported by `stall-signals` and still fails the probe (exit 1). The allowed-tools widening that removes the root-cause denial is abt-u13d / OD-17.
- Open follow-ups: `denied()` crashes on non-dict input (`run-matrix.sh:487`); untested multi-denial, newline-command and no-`command`-key paths; denial plus `is_error` reads mention-case `ok`; `tests/abtest-runner.test.sh` failed once, unreproduced.

## 2026-10-18 (abt-u05h post-PASS - fail-closed worktree guard, #619)
- Reviewer PASS abt-u05h at ff2ecd29 (PASS marker written by the reviewer; contract 36e16386). Files: `eval/abtest/checks/lib.sh` (`_abt_refuse`, `_abt_guard_wt`, `_abt_drop_refuse`, `_abt_guard_copy`), `eval/abtest/fixtures/lib.sh` (`abt_dest_guard`), `eval/abtest/run-matrix.sh`, `eval/abtest/verify-checks.sh`, `eval/abtest/arms/common.sh`, eight `tests/abtest-*.test.sh` suites (`tests/abtest-checks.test.sh` 231 to 332 rows).
- Motive: an empty worktree path once made a check copy `/` into a tmp dir (232 GB). The guard runs before any copy, so a bad path exits 3 instead of copying.
- Follow-ups (not done in this unit): four `tests/abtest-report*.test.sh` suites keep an unguarded `mktemp`; `//` passes the root test at `checks/lib.sh:30` but later checks refuse it; `abt_init` leaks three empty `ABT_OUT` files on early-exit checks (pre-existing); `human-decision-gate.sh` false-positive on the criterion 8 command; contract criterion 9 needs `/usr/bin/grep` wording.
- Glossary (harness): new **fail-closed worktree guard**. CONTEXT.md unchanged (no domain term).
- Issue #619 closed on the PASS line.

## 2026-10-17 (abt-u15b post-PASS - blinding fails closed on Unit and STATUS labels, #596)
- Reviewer PASS abt-u15b at 4d60a422 (after two FAILs; fix contracts abt-u15b-fix1, abt-u15b-fix2). Files: `eval/abtest/lib/blind.py`, `tests/abtest-blind.test.sh` (47 rows). `blind.py` drops `UNIT_ID` and `STATUS_VALUE`, adds `LABEL_TAIL` and `BENIGN_UNIT`: any line with a Unit or STATUS label (bold, code, quotes, brackets, underscores, any horizontal whitespace incl. NBSP, full-width colon) is removed, except a `Unit:` whose value is a price or "percent"; a bare `Unit:` line is removed and the next line survives. REDACT gains `ready-for-review`, `ready-for-agent`, `wip-handoff`, `ESCALATE-TO-HUMAN`, `INSUFFICIENT-CONTEXT`, `SPEC-GAP`; DROP gains `.claude-plugin/`, `CLAUDE.md`, `microworlds/`, root `wiki/`, nested `docs/plans/`.
- Convention: a committed 51-line corpus of real agent lines must all redact to `[line removed]`; every removal row is paired with a positive-control row.
- Lesson: the first two attempts each patched one line shape (whack-a-mole, the same failure as the E4 payload lists). Matching the label instead of the id, plus the real-line corpus, fixed it.
- Glossary (harness): new **arm tell**, **blinding** (blind set).
- Open advisories (not fixed): no-colon labels (`Unit - x`, `STATUS — complete`), table cells `| Unit | ... |`, `<strong>Unit</strong>:`, curly quotes, `{Unit}:`, `~~Unit~~:`, `Unit ID:` and look-alike colons still reach the grader; a label alone on a line with its id on the next; unlabeled prose ids and further Arm B vocabulary; spaces inside .claude paths; `filter_diff` `a/(\S+)` keeps chunks with quoted or space paths; `LABEL_TAIL` has two adjacent whitespace groups, quadratic (20k spaces ~1.5 s, grader-side input only) and its `(?![A-Za-z])` guard is redundant; `blind.py:24` holds a literal U+FF1A where the contract has the escape text (same behaviour); contract criterion 6 mutation note is off by one (skipping edit 2 prints 2, not 3); the corpus is a 2026-10-17 snapshot to refresh; `tests/abtest-blind.test.sh` is not registered in `tests/validate.sh` (abt-u17); the second FAIL block header timestamp (20:05:00Z) is later than wall clock and was hand-typed.
- Suggested future unit: a whole-report gate that fails the build on a known Arm B vocabulary scan.

## 2026-10-17 (abt-u12b post-PASS - runner guard rows, #597)
- Reviewer PASS abt-u12b at 809f495e. Only `tests/abtest-runner.test.sh` changed: 95 rows (+31 over 64). Guards now proven fail-closed: outside run directory, work root refusal, outer timeout, exit mapping via `abtest_normalize_rc` (`eval/abtest/lib/rc.sh`), required count, repeat cap. No API or convention change; suite adds about 20-40 s. No glossary term was missing.
- Advisories (not fixed): row "a refused work root starts no claude" (line 96) cannot fail because `ABT_RESULTS` still holds two complete rows (fix: `rm -rf "$ABT_RESULTS"` before line 93); mutations R1/R8/R11 are caught only because make-row hard-fails, not by the new rows; `tests/validate.sh` does not run the abtest suite (abt-u17, #586).

## 2026-10-17 (abt-u12 post-PASS - sequential resumable A/B runner, #581)
- Reviewer PASS abt-u12 at a84d7dfb (fix contract abt-u12-fix1). Runner `eval/abtest/run-matrix.sh`, `tests/abtest-runner.test.sh` (64 rows). Env added: `ABT_VERSION_TIMEOUT_S` (default 20, bounds the `--version` call); `ABT_MAX_LIMIT_HITS` must be a positive integer else exit 2. Exits: 1 internal error (no row), 75 usage-limit, 76 repeated limit hits, 129/130/143 on HUP/INT/TERM.
- Glossary (harness): new **arm session**, **runner lock**, **fail-closed arm start**; **ABT_SNAPSHOT** no longer says the runner is unlanded.
- Known unfixed advisories: `ABT_VERSION_TIMEOUT_S` unvalidated; stale-lock takeover race; `abs_path` keeps `..`; no test for exit 76.
- #581 left open: its follow-up sub-scope (abt-u12b #597 guard rows, abt-u12c #606 resume semantics, abt-u13 probe modes) lands after this unit.

## 2026-10-15 (ptr-u1 post-PASS — quiet validate.sh, #543 closed)
- Reviewer PASS ptr-u1 at 720b542. Issue #543 closed (completed) with the marker's first line cited. Commits referencing it: 720b542, 69e3d1c, ad20305. The `CHANGELOG.md` entry shipped with the unit.
- `docs/harness-glossary.md`: new harness terms **quiet mode** (default output of `tests/validate.sh`; `--verbose` restores the stream), **keep override** (`VALIDATE_QUIET_KEEP` tested before DROP), **Full log** (the mktemp file, no EXIT trap). No existing synonym was found.
- Non-blocking follow-ups (EXIT trap and TMPDIR accumulation, stub ignores args, vacuous `miss=0`, DROP `^Test ` hides a failing announcement, serial gate never run end to end) are recorded in the scribe memory note `project_ptr_u1_completion.md`.

## 2026-10-12 (epa-2 post-PASS — glossary wording aligned, terminal reader minted)
- Reviewer PASS epa-2 at 60ff302 (0.31.157). The `CHANGELOG.md` entry was already in place; no version bump from this pass (CONTEXT.md and the wiki are not version-stamped).
- CONTEXT.md: **literate change summary** and **worked example** now say "`>` blockquote line" and "`**Before:**` line and an `**After:**` line", matching the sources. New term **terminal reader**: the layout is the contract for epa-3's `view.sh`, which falls back to plain output.
- Carry-forward gaps for the next unit are recorded in the scribe memory note `project_epa2_completion.md`, not in the plan or tests.

## 2026-10-04 (esc-left-4 FAIL 1 fix — arming rule and extglob overclaim)
- Review FAIL 1: the glossary still said a spelling that names neither token cannot arm the gate, and **trigger token** still said both literal substrings must appear. Both are false since esc-left-3 (FG-c-1 and FG-a-1..a-8 are blocked). Both entries now say a token also counts when an unquoted glob or brace word could expand to it. New harness term **expansion-named token**.
- "extglob" is dropped from the frozen family table and the ADR-0039 bullet. The gate reads extglob words, but no row pins them and they were not independently probed.
- The `sh -c` quoted-glob finding is restated. The gate allows it (rc 0, no pin). The `sh -c` redirect form writes nothing, because dash does not glob a redirect target. The `bash -c` form and a glob in argument position do overwrite. The ADR "Still allowed" list now includes it and is marked non-exhaustive. **accepted over-block** now cross-references its OB-row form.

## 2026-10-04 (esc-left-4 — F-1 prose brought to the post-fix state)
- Glossary, ADR-0039 and `architecture.md` now state F-1 as closed for the **frozen family table only** (esc-left-3, d331be9; reviewer PASS). Declared residuals: a cwd-relative write that never spells `human-review` (A3), R-4 (N21), R-5 (R5), NL1; a glob in a quoted `sh -c` payload was measured ALLOW with no pin. Spellings outside the table were not independently probed. Q20 flipped to blocked.
- Differential sweep: `new_denials=13 new_allowances=0`, the 13 pinned as OB-1..OB-13 (reviewer's own corpus: 14, the 14th not a write; cap 25). The sweep runs as lead-programmer, so the main-session ask route is covered by the PG rows only.
- New harness-glossary entries: frozen family table, accepted over-block (OB row), differential sweep. The invariant sentence in the write-rule entry is qualified by the residuals instead of "F-1 aside". esc-left-1 nits folded in ("parsed for structure only", two sentences re-wrapped). The `sh -c` example was already gone (esc-chat-7). The teammate premise stays unmeasured.

## 2026-10-03 (esc-chat-7 — Bash-ask record re-pointed to 7e04acd)
- The script fix 6d30470 saves each mode's **decline block** and gates on it, and lists new plan files under Side effects. The operator's third run, record 7e04acd, reads `Ship gate: GREEN` and passed review (esc-chat-7-record). It supersedes 229138e (its Decline rows had no on-record evidence) and cbb918e. ADR-0039, CONTEXT.md, harness glossary (Ship gate, gate entry), trust-model row 20, README and `architecture.md` now cite 7e04acd. Three stale statements are corrected. The version is now given per mode (default 2.1.288; acceptEdits/auto 2.1.289), never as one version. The "Decline not captured" limit is removed. The plan file is now documented under Side effects. New harness term **decline block**.
- Folded-in notes: glossary write rule gets an F-1 aside. The wrong `sh -c` example was removed (it lacks `human-review`, so the gate exits 0 on it). The reviewed-path grant now names the orchestrator persona alongside the main session, in both the glossary and `architecture.md`. The architecture hook bullet says "one non-deny branch for a `DECISION` write". ADR-0039 notes, non-blocking, that auto's post-decline pane shows two "Interrupted" lines and this is unexplained. The teammate premise stays unmeasured.
- Review FAIL 1 fix: the CONTEXT.md DECISION file entry still said "one CLI version" and now names both. The reviewed-path grant now carries "unless a `.escalated` marker stands". The decline block entry now notes that `gate()` needs exactly one decline block per mode. The ADR "Interrupted" note now compares against the other *declined* modes.

## 2026-10-03 (esc-chat-5 — probe records land in the docs)
- Two operator records are committed. `docs/experiments/2026-10-03-probe-hook-identity.md` reads `Outcome: D` (no genuine teammate observed; teammate premise stays unmeasured; `esf-eid-gate` not triggered); docs now cite it. `docs/experiments/2026-10-01-probe-bash-ask.md` was graded `Ship gate: GREEN` by its script, but review FAILed it on evidence (Display rows unsupported by its appendix; prompt/decline rows corroborated only off-record; run spanned CLI 2.1.287 and 2.1.288). A first pass of this unit stated it as measured and was revised to "pending". The script was then fixed (253106e) and the operator's re-run (229138e, claude 2.1.288 only) passed review with `Ship gate: GREEN`, so the final pass states the measured result and its limits (probe hook, not the real gate; one CLI version; Decline corroborated off-record) in ADR-0039, CONTEXT.md, harness glossary, trust-model row 20, README and `architecture.md`; cbb918e is marked superseded. New harness term **dialog block**. Also fixed: asked-line wording (declined, denied including headless, or write failed), the gate's "full stop" sentence, the re-entrant-Stop exception, the Unicode-space list (U+2007 does not match); new harness term **subagent-shaped**.

## 2026-10-03 (esc-chat-4 — prompt-confirmed decision write docs)
- **ADR-0039** records the in-session escalation route: `human-decision-gate.sh` asks (never allows) for one exact heredoc from the main session in default/acceptEdits/auto; amends ADR-0036 for that branch, narrows ADR-0034's Bash exclusion for that shape. The esc-chat-1 ship gate is still owed (no probe record yet) and the teammate-identity premise is unmeasured; both are stated as pending, not as fact.
- `CONTEXT.md`: new **prompt-confirmed decision write** (settled term; aliases avoided); DECISION file, DECISION channel and humanReviewMode entries refreshed. `docs/harness-glossary.md`: gate and dashboard-write entries refreshed; new **prompt-eligible**, **reserved-key screen**, **lookalike lead-in**, **`decision-gate-asked` audit line**, **Ship gate**, **flag tombstone**, **flag resurrection**. `docs/trust-model.md` row 20 and README updated. Deferred: probe record-format words and teammate-probe terms until the operator record exists.

## 2026-09-12 (orch-rulings-followup-1 post-PASS advisory resolution — scribe duty)
- **Completed unit orch-rulings-followup-1 (ad-hoc follow-up, no issue, PASS 2026-09-11) — scribe resolved reviewer's final advisory note on protocol vocabulary.**
  Reviewer flagged `agents/orchestrator.md:449`'s newly introduced phrase "natural turn boundaries" as a near-neighbour term to the existing protocol vocabulary's "turn-end", recommending both terms be pinned down with a glossary entry rather than left as an implicit synonym pair. Added `CONTEXT.md` glossary entry **turn-end** / **natural turn boundaries** disambiguating the two concepts: **turn-end** is the specific protocol event marking the conclusion of a dispatched turn (where control returns to a caller, subject of the **Terminal status line** section in the **Shared persona protocol**); **natural turn boundaries** is broader — natural transition points in ongoing work (including turn-ends, but also other natural breaking points like task completion). Every turn-end is a natural turn boundary; the converse does not hold. Entry documents the orchestrator's usage: "Space polls out across your natural turn boundaries (e.g. after other work, or the next time you're about to act) rather than checking in a tight loop." **Affected files:** 1 (CONTEXT.md — one glossary entry). No ADR needed (vocabulary clarification only). No tracker issue (ad-hoc follow-up).

## 2026-09-12 (orch-rulings-wait-heuristic unit closure — scribe duty)
- **Completed unit orch-rulings-wait-heuristic (ad-hoc doc addition, no issue) — scribe recorded institutional knowledge after reviewer PASS.**
  This unit added a **Rulings ledger** section to `agents/orchestrator.md`, documenting a new advisory-only log at `.claude/orchestrator-rulings.log` where the orchestrator records self-authorized judgment calls (e.g., tier overrides). Scribe recorded three institutional updates to `CONTEXT.md`: (1) added **Rulings ledger** glossary entry clarifying it is a fifth member of the Log domain, explicitly distinct from the sealed audit-log family (review-audit.log, wip-audit.log, microworld-audit.log, dispatch-audit.log); (2) updated existing **Log domain** and **state-artifact species** entries to specify "sealed audit logs" instead of "the four audit logs", now disambiguated via forward reference to the new Rulings ledger entry; (3) added **ruling / rulings disambiguation** glossary entry because "ruling" now refers to two distinct actors — human operators (via escalation) and the orchestrator (via the new log). The disambiguation notes both senses and clarifies the recording mechanisms. **Affected files:** 1 (CONTEXT.md — three glossary entries: one new, two enhanced with clarifications). Also updated `.claude/wiki/changelog.md` (this entry). No ADR needed (institutional glossary work only). Fixed commit `4d709c1`. No tracker issue (ad-hoc doc addition dispatched directly).

## 2026-09-09 (harness-integrity-gate-hardening-3 debug-spec closure — scribe duty)
- **Completed unit harness-integrity-gate-hardening-3 (debug-spec, 2-FAIL cap escalation) — scribe recorded institutional knowledge after reviewer PASS.**
  This debug spec closed a remaining bypass in `hooks/scripts/harness-integrity-gate.sh`'s glob-detection fallback (non-recursive brace-collapse at arbitrary nesting depth). Three new standing conventions for security-gate hardening codified: (1) **family table** replaces unbounded universal claims, documenting each **bypass family** as closed/residual/over-block with reasons; (2) **reachability precondition** — BLOCKED test rows credited only after independent proof the spelling reaches the protected file (not syntactic assertion); (3) **source-block extraction sentinels** — `# >>> … # <<<` marks source shipped verbatim to property tests. Six glossary entries added to `CONTEXT.md`: `Set A / Set B`, `bypass family`, `family table`, `documented residual`, `accepted over-block`. Two bypass families remain deliberately out of scope (documented residuals): `wd-relative` (working-directory modelling, different axis) and `hidden-claude-segment` (hides `.claude` token from Bash branch). **Affected files:** 1 (CONTEXT.md — glossary entries only; no source/test changes touched by scribe). Fixed commit `f52bec2`. Spec: `docs/plans/2026-09-09-debug-spec-harness-integrity-gate-hardening.md`. No tracker issue (debug-spec fast path).

## 2026-09-04 (Step 6 of microworld-silo plan, Dispatch A of 2 — scribe, review pending)
- **Dispatch A of unit gh332 (issue #332, Step 6 of `docs/plans/2026-08-11-microworld-silo.md`,
  the plan's last step) — scribe recorded the institutional record for the silo reorg.**
  Authored `docs/adr/0029-microworld-silo-namespaced-directories.md` (number re-derived live
  from `ls docs/adr/`; highest pre-existing was `0028`, and the `0007` slot remains a preserved
  hole, re-verified `0` both before and after). The ADR states the decision (namespaced silo plus
  canonical index), two rejected alternatives — (b) a full physical silo, rejected because hooks
  are located by `hooks.json` registration and moving them would desynchronize the hook's tracked
  mirror and its two adapter mirrors; (c) leaving everything flat, rejected because a `microworld`
  grep missed the old `bin/dashboard/` entirely — and the explicit consequence that historical
  citations in `CHANGELOG.md`, `.claude/wiki/changelog.md`, `docs/plans/`, and `docs/adr/` are not
  rewritten by this plan. Added one new `CONTEXT.md` glossary entry, **Microworld silo**,
  cross-linked to **Microworld dashboard**, **Microworld bundle**, and **Reporter**, with an
  `_Avoid_:` line for "the dashboard directory". Filed two follow-up issues for pre-existing,
  deliberately out-of-scope drift this unit does not fix: the `CONTEXT.md` **Microworld dashboard**
  entry's stale `README.md` line-number citation (re-measured live at `README.md:263`, not the
  plan's stale `:177`/`:204`), and the four stale `tests/dashboard-*` citations left in
  `bin/microworld-dashboard/index.html` (three) and `bin/microworld-dashboard/decision-block.js`
  (one) — both tracked as OQ7 in the plan doc, both deliberately left alone by Step 2 (#328) to
  avoid a rename unit growing teeth. **Review status:** pending — this is a two-dispatch unit
  (task-master split it from the plan's single "Step 6" framing since scribe's write scope covers
  only `docs/adr/`/`CONTEXT.md`/this wiki changelog, not `CHANGELOG.md`/`.claude-plugin/plugin.json`/
  `package.json`); Dispatch B (lead-programmer) lands the version bump and root `CHANGELOG.md`
  entry next, and one review covers both dispatches together. **Affected files:** 3
  (`docs/adr/0029-microworld-silo-namespaced-directories.md` new, `CONTEXT.md`, this entry).
  This is Step 6 of 6 (last step of the plan), Dispatch A of 2.

## 2026-09-04 (Step 4 of microworld-silo plan, after reviewer PASS)
- **Completed unit gh331 (issue #331, Step 4 of `docs/plans/2026-08-11-microworld-silo.md`) —
  scribe authored docs/microworld/README.md canonical feature location index.**
  Added `docs/microworld/README.md`, the canonical index naming every location the microworld
  feature occupies to prevent `grep microworld` blind spots. Index covers five location categories:
  the dashboard implementation (10 modules covering server, discovery, invocation, audit-log parser,
  feedback formatter, source reader, markdown renderer, decision surface, D5 client); all fourteen
  tests in `tests/microworld/` (verified live count); the Reporter hook and its adapter mirrors
  sited under `hooks/scripts/` (location-by-registration principle, not feature area); two ADRs
  (bundle gitignore rationale, dashboard superseding fixture-only approach); and CONTEXT.md glossary
  home. Also documents three tests outside `tests/microworld/` that exercise session-start and
  stop-gate hooks (deliberately sited outside silo per design). No runtime artifacts (bundles,
  audit log, escalation packets) documented as per-repo working-tree scratch. **Reviewer notes:**
  clean single-pass PASS on commit `d1f2399`. Non-blocking advisory items: (1) hook lib
  dependencies (`microworld-rerun-core.sh`, `microworld-queue.sh`) and `tests/watch-map.json`
  (also monitored by reporter) not mentioned in "every location" claim — plan-scope gap within
  Step 6; (2) prose count/description looseness (nine descriptors for "ten modules"; fourteen
  tests includes hook test outside dashboard modules) — counts accurate, characterization slightly
  loose; (3) load-bearing term "silo" (lines 23, 41) awaits **Microworld silo** glossary entry
  explicitly owned by Step 6 (gh332). **Affected files:** 1 new file (`docs/microworld/README.md`).
  Step 6 (gh332) is being dispatched in parallel to mint the glossary entry and address
  completeness gaps within its scope. This is Step 4 of 6.

## 2026-09-04 (Step 5 of microworld-silo plan, after reviewer PASS)
- **Completed unit gh330 (issue #330, Step 5 of `docs/plans/2026-08-11-microworld-silo.md`) —
  scribe updated living reference docs with repointed path citations.**
  Updated 6 stale path citations across 5 CONTEXT.md glossary entries and the architecture.md
  audit-log paragraph to reflect Step 2's microworld test relocation from `tests/` to
  `tests/microworld/`. Entries affected: "microworld-rerun interface contract", "Bundle source",
  "microworld-rerun.sh landing", "dashboard-packets test contract", and one architecture.md
  citation to "tests/dashboard-packets.test.js". All citations mechanically repointed and verified
  against live glossary definitions. **Review outcome:** clean single-pass PASS on commit `3c0cfb3e`.
  **Non-blocking advisory:** the issue's affected-files list undercounts the Bundle source entry
  (stated 2 citations, live entry has 3 — correctly repointed all three). **Affected files:** 2
  (CONTEXT.md and .claude/wiki/architecture.md). This is Step 5 of 6.

## 2026-09-04 (Step 3 of microworld-silo plan, after reviewer PASS)
- **Completed unit gh329 (issue #329, Step 3 of `docs/plans/2026-08-11-microworld-silo.md`) —
  repointed microworld-rerun.sh header comment to relocated paths.**
  Comment-only edit in `hooks/scripts/microworld-rerun.sh`'s header: updated two paths in the
  consumed-interface contract documentation to reflect Step 2's file relocations:
  `bin/dashboard/audit-log.js` → `bin/microworld-dashboard/audit-log.js` and
  `tests/microworld-audit-contract.test.js` → `tests/microworld/microworld-audit-contract.test.js`.
  Regenerated the tracked managed mirror `.claude/hooks/scripts/microworld-rerun.sh` and updated
  its content-hash entry in `.claude/persona-config.json` via `node bin/cli.js --update --force-render`.
  Hook logic and behavior unchanged; purely documentation of the consumed-interface contract.
  **Review outcome:** clean single-pass PASS on commit `bda5768`. **Advisory flag (out of this unit's
  scope):** the committed `docs/plans/2026-08-11-microworld-silo.md` still describes Step 3 in its
  PRE-amendment form (one-file unit, `hooks/scripts/microworld-rerun.sh:10-11`, five criteria, no mirror
  or hash artifact). The R7 amendment that tripled the scope exists only in the GitHub issue body and
  uncommitted working-tree copies. A sibling unit (Step 6, gh332, or the plan orchestrator) must land
  this amendment before the plan is treated as spec of record. **Affected files:** 2 (both mirrors of
  the same source: `hooks/scripts/microworld-rerun.sh` and `.claude/hooks/scripts/microworld-rerun.sh`)
  plus 1 config update (`.claude/persona-config.json` hash entry). This is Step 3 of 6.

## 2026-09-04 (Step 2 of microworld-silo plan, after reviewer PASS)
- **Completed unit gh328 (issue #328, Step 2 of `docs/plans/2026-08-11-microworld-silo.md`) —
  relocated the microworld test suite to `tests/microworld/` with path fixes.**
  Moved all 14 test files (13 Node tests + 1 bash test) matching `^(dashboard-|microworld-)`
  family from `tests/` to `tests/microworld/` via `git mv`, repointing all relative paths:
  `__dirname`-relative REPO_ROOT walks in 9 of 13 Node tests incremented by one level
  (`path.resolve(__dirname, '..')` → `path.resolve(__dirname, '..', '..')`); all 13 require
  statements for `bin/microworld-dashboard/*` modules similarly incremented; bash test's
  `cd "$(dirname "$0")/.."`  updated to `cd "$(dirname "$0")/../.."`; two sibling-naming
  comments in moved files repointed to new paths (required fix per R9, added to criterion 7
  allowlist); `tests/validate.sh` registration blocks (14 blocks × 3 lines each = 42 grep hits)
  repointed; `tests/watch-map.json`'s `gh351` entry updated (R8, new requirement discovered
  during 2026-09-04 baseline refresh). **Review outcome:** clean single-pass PASS on commit
  `2dc3cb0`. **Non-blocking technical notes (spec/code divorces, not implementation defects):**
  (1) Criterion 7 (the "no-drift" check) proved to be unsatisfiable as written — three
  independent defects in the criterion command itself (pathspec filtering deletions before
  rename detection; ERE dollar-anchor in mid-pattern; unclaimed stale paths in removed
  halves of repoint comments) made the check report ~8700 vs actual ~52 changed lines; a
  corrected equivalent command (both-sides pathspec, escaped `\$`, widened allowlist) reports
  2 residual lines, both deliberately in scope per R9; no real drift exists. (2) Stale citation
  inventory: five pre-existing stale test-path citations in prose (.claude/hooks/, CONTEXT.md,
  architecture.md) remain out of scope per spec's Step 5 delineation (#330); four stale `bin/`
  comment lines in source files (index.html, decision-block.js) deliberately not in Step 2 scope
  per OQ7 recommendation. (3) No tier-A or bundle coverage exists for gh328 itself (no microworlds/gh328*
  entries, no watch-map entry). **Affected files:** 14 test files + 3 file registrations
  (tests/validate.sh, tests/watch-map.json, and the one bash test). **Deliberate scope
  exclusions (per step delineation):** no edits to CONTEXT.md, .claude/wiki/architecture.md,
  or docs/plans; all citation fixes deferred to Steps 3-5. This is Step 2 of 6.

## 2026-09-03 (Step 2 of advisory-note-channel plan, after reviewer PASS)
- **Completed unit gh295-2 (issue #295, Step 2 of `docs/plans/2026-09-01-advisory-note-channel-gh295.md`) —
  reviewer note classification and spec-master sweep duty.**
  Amended reviewer.md's note-appending duty to require exact `Non-blocking notes:` heading and
  `NOTE[spec]:`/`NOTE[code]:` tags (bare, unemphasized, at column 0 per form clause; indented lines
  are continuations). Added three-line worked example. Widened spec-master.md's fail-record-screening
  bullet to run `marker-audit.sh . --notes --surface=<path>` per touched file/dir before follow-up specs
  (best-effort, per R2 caveat). Added AC2.1 (branch-agreement: three literals in both marker-verify.sh
  and reviewer.md, tolerating script's bracket-escaping) and AC2.7 (worked example extraction and parsing)
  to tests/marker-verify.test.sh. All criteria verified in pristine worktree per marker format v3 protocol.
  Reviewed at 82139aa with 8 non-blocking notes across five technical gaps: (1) marker-audit.sh sweeps
  `*.pass` only, not `.escalated` markers — consistent with R7 boundary but asymmetric; (2) no ordering
  between attestation line and `Non-blocking notes:` section — if attestation comes first, classified
  as untagged note; (3) prose/parser wording divergence on indented-line rule (unreachable for conforming
  reviewer, harmless); (4) AC2.7 awk extractor fragility (keys on first "Worked example:" line);
  (5) AC2.1 ERE asymmetry (tolerates optional backslash on both sides, intended for script only).
  **Out-of-scope findings:** adapter ports (Cursor, Codex) do not carry note-writing duty — deliberate
  scope decision per original plan (no parity probe matches it). **Glossary entries (routed to gh295-3):**
  CONTEXT.md has no entries for "non-blocking note", "NOTE[spec]", "NOTE[code]", "emphasis wrapper",
  or the note sweep; already flagged as Step 3 deliverable per Addendum A.4. Affected files: `agents/reviewer.md`,
  `agents/spec-master.md`, `.claude/agents/` mirrors, tests/marker-verify.test.sh, `.claude/persona-config.json`.

## 2026-09-01 (Step 1 of advisory-note-channel plan, after reviewer PASS)
- **Completed unit gh295-1 (issue #295, Step 1 of `docs/plans/2026-09-01-advisory-note-channel-gh295.md`) —
  advisory-only marker-note enumeration surface.**
  Shipped new `--notes` mode for `hooks/scripts/marker-verify.sh` and passthrough/aggregate flags for
  `bin/marker-audit.sh` (`--notes`, `--tag=`, `--surface=`). The tools parse the "Non-blocking notes:"
  section of `.pass` markers via a three-tier anchor search (exact line match → regex prefix → fallback
  to all non-blank lines), classify each note by optional `NOTE[spec]:`/`NOTE[code]:` prefix (untagged
  otherwise), and optionally filter by tag or substring. Output grammar: `marker-note=<spec|code|untagged> unit=<id> <text>`,
  summary `marker-notes=<n> unit=<id> spec=<a> code=<b> untagged=<c>`, aggregate sweep
  `marker-notes-sweep=<total> markers=<m> spec=<a> code=<b> untagged=<c>`. Deliberately not
  registered in any hook — remains advisory-only/read-only, same posture as the rest of the sweep pair.
  Reviewed at e00d48a with 11 non-blocking notes: highest-value follow-up flagged is the note-boundary
  heuristic losing tags on indented lists (reviewed note 1), and the `--tag` flag lacks regression test
  coverage (note 11). Constitution P3 (version-stamp discipline) is a plan-recorded transient (note 9,
  carried in Step 3's scope). All core acceptance criteria (AC1.1-1.10) re-verified in pristine worktree.
  Affected files: `hooks/scripts/marker-verify.sh`, `bin/marker-audit.sh`, `tests/marker-verify.test.sh`,
  plus mirrors and `.claude/persona-config.json` restamp (AC1.9 verified via `--force-render`).
  **Ubiquitous-language findings (to be resolved in Step 3):** The `--surface=` flag introduces "surface"
  as a fourth distinct sense (substring filter for note text, vs. existing "behavioural surface",
  "disarm surface", and gate's "audit/config surface"). Reviewer's Lens 1 finding: Step 3's scribe pass
  should either add `[[surface (in marker audit)]]` to CONTEXT.md's glossary or rename the flag to
  avoid overload. Term "sweep" is reused in `marker-notes-sweep=` line (Lens 2) and has pre-existing
  ambiguity in CONTEXT.md (cleanup "sweep" at line 1237 vs. audit "sweep" at 488); no new action required
  (pre-existing condition). New terms "non-blocking note", the `marker-note=` / `marker-notes=` /
  `marker-notes-sweep=` output grammar, and tag vocabulary (spec/code/untagged) explicitly scheduled
  as Step 3's glossary deliverable (category-8 "Partial" in plan). Affected files: `.claude/wiki/conventions.md`
  (documented state-access.sh sourcing trap per lead-programmer advisory), CONTEXT.md (no changes — Step 3
  will handle glossary entries).

## 2026-08-26 (spec2-unitB documentation pass, after reviewer PASS)
- **Completed unit spec2-unitB (reviewer PASS at commit `6fcb355`) — documentation pass
  (scribe task, no tracker issue).**
  Fixed an omission in `CONTEXT.md`'s glossary: the bug fix introduced two load-bearing
  terms that lacked definitions. Added two new glossary entries: [[session baseline commit]]
  (the git commit SHA stored in `.claude/.session-baseline.<session_id>` that marks the
  starting point for changed-file enumeration in `microworld_skip_ok`) and [[unreachable baseline]]
  (the condition where that commit cannot be verified in git history, triggering a fail-closed
  return from `_mw_changed_files`). Clarified the existing "session baselines" reference in
  the [[Sweep]] entry to explicitly distinguish it from the new "session baseline commit" term
  (the former refers to `.claude/baseline-*.json` files; the latter is a git SHA). Updated
  this changelog entry to record the documentation pass. Affected files: `CONTEXT.md`,
  `.claude/wiki/changelog.md` (this file). No code changes, no interface changes — glossary
  additions only, per reviewer's ubiquitous-language advisory items 2 and 3.

## 2026-08-14 (Step 3 of the `--update` flag-surface plan — scribe dispatch, gh339)
- **Completed unit gh339 (issue #339, Step 3 of `docs/plans/2026-08-11-cli-update-flag-surface.md`) —
  documented the flag surface Steps 1 (gh336, `--personas=` additive union, #289) and 2 (gh338,
  `--force-render`/`--dry-run`/deprecated `--check`, #291) shipped, and released it as v0.31.50.**
  Rewrote `CONTEXT.md`'s `--update` semantics glossary entry (previously stale: called `--check` "a
  force-the-loop control, not a dry-run") to name `--force-render` as the canonical force-the-loop
  control, record `--check` as a deprecated writing alias, and point to the genuine no-write mode.
  Added two new glossary entries per the spec's terminology-consistency lens-3 finding: `--update
  --dry-run` (the no-write investigation mode, all twelve write sites, mutation-based `0`/`3`/`1` exit
  contract) and `--update --personas=` additive-union (explicitly contrasted with the fresh-scaffold
  path's replacement semantics for the same flag — a real confusion risk the glossary now heads off).
  Added `--dry-run` to `commands/update-antislop.md` as the safe pre-update investigation step. Bumped
  `package.json`/`.claude-plugin/plugin.json` 0.31.49 → 0.31.50, added a matching `CHANGELOG.md` entry
  covering both #289 and #291, and ran `node bin/cli.js --update` to restamp every mirror, committing
  the restamp together with `.claude/persona-config.json`'s `fileHashes` in the same commit (`e7f688c`)
  — the `gh308.fail` pairing this repo has failed on before. Post-commit verification: `node bin/cli.js
  --update --dry-run` exits 0 and `git status --porcelain` is clean for every file this unit touched.
  Reread both changed sections in full (C3.7): no sentence describes `--check` as canonical or claims
  `--force-render` is read-only. Affected files: `CONTEXT.md`, `commands/update-antislop.md`,
  `CHANGELOG.md`, `package.json`, `.claude-plugin/plugin.json`, plus the mechanical `.claude/` mirror
  restamp. Not yet reviewer-PASSed at the time of this entry — issue #339 left open pending review.

## 2026-08-11
- **Closed issue #323** (scribe post-PASS duties) — Step D10 reconciliation, dashboard polling clause.
  Unit #323 (commit `a1c4220`, PASS marker `.claude/reviewed/gh323.pass`) completed Step D10 of the
  microworld dashboard plan: reconciliation and documentation handoff. **D10 scope:** two new
  `CONTEXT.md` glossary entries (`[[The check]]` — the audit-log per-bundle exit-code verdict;
  `[[Function location]]` — file:line anchor convention for specs and docs, with staleness binding);
  one amendment to the existing `[[Microworld dashboard]]` entry (clarified "live status indicator
  polled every 5s via setInterval" matching implementation); one new ADR (docs/adr/0019-microworld-dashboard-supersedes-fixture-only-narrowing.md,
  renumbered from a stale 0017 during pre-dispatch reconciliation, explaining why dashboard's
  audit-log-derived status makes the older "narrowed fixture" pattern obsolete). Wiki updates:
  `.claude/wiki/architecture.md:67-85` documents the audit-log contract (producer, path, key=value
  format, "invoked per request never on startup", contract test); `.claude/wiki/architecture.md:100-105`
  documents the bundle-format-v2 conventions (zip structure, entry recipe keys). All acceptance criteria
  pass (grep for two new CONTEXT.md terms, ls count 1 for ADR file, bash tests/validate.sh).
  
  **Debug-spec correction pass (2-FAIL-cap escalation, third review, PASS at commit a1c4220):**
  Two prior FAILs prompted a spec-master escalation (`docs/plans/2026-08-11-gh323-debug-spec-dashboard-polling-clause.md`).
  **First FAIL** (commit `9fe3021`) — audit-log and manifest-schema descriptions had three independent
  errors: (1) audit-log path wrong; (2) key=value format claimed one value type but code uses another;
  (3) ADR cross-reference stale. Specification: D10 required wiki reconciliation to the existing running
  code, not aspirational rewrite. Fix: corrected all three; commit `9fe3021` amended seven wiki lines
  in `.claude/wiki/architecture.md`, verified against `bin/dashboard/discover.js:49-60`, `CHANGELOG.md`,
  and docs/adr/0008 (the stale reference). **Second FAIL** (commit `9fe3021`) — a single false claim
  about "live re-rendering on every poll": the client does **not** call `render()` (which would re-render
  the entire page); it calls only `renderLeftRail()` (a targeted update to the status-indicator `<span>`
  at index.html:143,156). Specification: Step 2 of the debug spec required the clause rewrite to state
  the polling interval, endpoint, render target, and trigger condition, all file:line-anchored. Fix:
  single-line replacement at `.claude/wiki/architecture.md:105`, replacing the overstated "live
  re-render" claim with precise "re-renders the left rail's audit-log-derived status indicator
  (renderLeftRail, index.html:124)" + two file:line anchors + the polling interval (5s) and endpoint
  (GET /api/bundles) + condition ("with no user action"). All six claim anchors verified source-first
  against bin/dashboard/index.html (lines 570, 124) and bin/dashboard/server.js (line 77). Deviation
  from debug spec (disclosed in PASS marker): spec's suggested closing fragment contained the literal
  substring "pull-on-request" which would collide with C-N1; rewording necessary and permitted under
  Step 2's "for scribe to adapt" license. FAIL-cap: 2-of-2, resolved.

- **Closed issue #138** (scribe post-PASS duties) — Step 8b, glossary + ADRs + wiki.
  Unit #138 (scribe documentation + domain-modeling) amended seven glossary entries
  in place in `CONTEXT.md` (Microworld bundle, Microworld, escalation packet, ESCALATE-TO-HUMAN,
  `.escalated` marker, `.directed` marker, humanReviewMode) — all seven already had canonical
  entries before this unit; none were newly added — with two required explicit contrasts
  (`.escalated` vs `.blocked`: reviewer lacked context vs. policy wants human eyes;
  microworld bundle vs escalation packet: gitignored scratch vs. durable snapshot).
  Wrote two ADRs: `docs/adr/0018-human-in-the-loop-review-on-by-default.md` (why on-by-default
  over opt-in; the behaviour change and its rationale; accepted costs; why not "all" or "off")
  and `docs/adr/0017-microworld-bundles-gitignored.md` (why bundles are working-tree scratch,
  not committed; the user's 2026-07-28 override and its reasoning; the survivability gap closed
  by escalation packets; R10 and R5 accepted limitations). Updated wiki: `.claude/wiki/architecture.md`
  documents the `.escalated`/`.directed` marker state machine and the escalation packet
  create/delete lifecycle; `.claude/wiki/conventions.md` documents microworld bundle layout,
  gitignored-scratch status, and run.sh relocatability rule; `.claude/wiki/changelog.md` records
  that human review ships **on** at `critical` (this entry). All acceptance criteria pass
  (bash tests/validate.sh, grep for three new CONTEXT.md terms, ls count 1 for each ADR file).
  G1 version bump: 0.31.23 → 0.31.24 (patch).
  
  **Debug-spec correction pass (2-FAIL-cap escalation, third review, PASS at commit 15c67d7):**
  Two prior FAILs prompted a spec-master escalation (`docs/plans/2026-08-11-gh138-debug-spec-wiki-accuracy.md`,
  Clarifications #3); this debug-spec correction pass resolved all noted defects.
  **D8 CLOSED:** `.claude/wiki/architecture.md:88-92` now states `.escalated` and packet are deleted
  in the same action that writes `.directed`, and that `.directed` is the only thing standing until
  the next resolution — now matches `templates/persona-protocol.md:417` and :419-421. **D9 CLOSED:**
  `.claude/wiki/conventions.md:33-36` now reads "lead-programmer executes run.sh during implementation,
  producing the bundle; reviewer verifies bundle presence by filesystem check (not a diff check) and
  never executes a bundle's entries" — verbatim-faithful to `templates/persona-protocol.md:481`.
  **D10 CLOSED as a class** (it was the generalization of D8/D9). **Note 5a CLOSED:** `changelog.md:8-11`
  corrected from "added six glossary entries" (demonstrably false) to accurate "amended seven glossary
  entries in place, none newly added" — verified against git diff. **Note 5b CLOSED:** `architecture.md:72-73`
  now credits unit #135 for implementing `humanReviewMode` and says #138 documented it, with no
  false claim of #138 flipping the live value. Scope verified: only three permitted wiki files touched.
  Single-commit scope (fbfed05, 3 files / +13 -8); no version bump owed (constitution v1.0.0 exempts
  wiki-only passes from the stamp-fastpath). PASS marker indicates all C1-C9 debug-spec block criteria green.

- **Closed issue #136** (scribe post-PASS duties) — Step 7 (amended), the
  human-decision-routing loop via the DECISION file. Unit #136 (commit
  `54d1fc326da67c7ad405e605aeb4660a6d10ee2c`, PASS marker
  `.claude/reviewed/gh136.pass`) built the reviewer-side mechanism that reads,
  verifies, and **transcribes** (never re-reviews) a human's `DECISION` file
  into a resolution — the final unit of the human-decision-channel-adjacent
  chain, and the mechanism the orchestrator uses next to resolve the
  long-standing gh134 escalation. **DECISION file, not chat relay:** the
  human writes `.claude/human-review/<task-id>/DECISION` in their own
  terminal; `human-decision-gate.sh` (Step 1/#325) blocks every agent
  identity, reviewer included, from creating or modifying it, so a decision
  relayed in a dispatch prompt or chat message is never a substitute for the
  file — the orchestrator surfaces the command template but never writes it
  and never offers to. **Staleness binding:** the DECISION file's
  `escalation:` timestamp must exactly match the standing `.escalated`
  marker's own first-line timestamp before the reviewer will transcribe it,
  so a DECISION left over from an earlier escalation of a unit can't resolve
  a later, different escalation of that same unit. **Three routes:** approve
  → `.pass` with an appended `human: approved by <name> <ts>` attestation
  line; reject with reason → `.fail` with the human's reason verbatim as the
  defect list (consumes a 2-FAIL-cap slot); fixable a specific way → new
  `.directed` marker (`DIRECTED <task-id> <ts> fix: <one-line human
  directive>`, human's full prescribed fix verbatim), which does NOT consume
  a cap slot (same logic as `INSUFFICIENT-CONTEXT`) and dispatches back to
  `lead-programmer` for a normal re-review. In all three routes the packet is
  deleted in the same reviewer action that deletes `.escalated`, via
  `rm -rf .claude/human-review/<task-id>` — the decision gate's sanctioned
  deletion path. **Review outcome:** clean single-pass PASS on commit
  `54d1fc326da67c7ad405e605aeb4660a6d10ee2c`, thirteen criteria including
  both adapter-protocol-parity and validate suites plus the pre-existing
  `tests/stop-gate-escalated.test.sh`.
  **Non-blocking notes carried forward from review (none fixed by this
  scribe pass — outside CONTEXT.md/changelog scope):**
  (a) `agents/reviewer.md:233-234`'s deletion instruction reads as if one
  `rm -rf .claude/human-review/<task-id>` removes both `.escalated` and the
  packet, but that command only removes the packet directory — `.escalated`
  (`.claude/reviewed/<task-id>.escalated`) needs its own separate `rm -f`,
  the same pattern already used for `.blocked` at reviewer.md:137/:150. Miss
  is fail-safe (stop-gate keeps blocking) but worth a future precision fix.
  (b) The new "Resolving an escalation" subsection's adapter-port content
  (`adapters/codex/agents-md-fragment.md`, `adapters/cursor/rules/persona-protocol.mdc`)
  is currently untested — a mutation deleting the whole subsection from both
  ports still passes parity+validate; the spec's own accepted tradeoff for a
  `###` subsection (no parity-map entry needed), but the ports can silently
  rot without a probe on a distinctive substring.
  (c) Approve-route provenance: at resolution time HEAD may have moved past
  the commit the human actually approved (gh134's `.escalated` records
  commit `fa5afeb`; HEAD is now `54d1fc3`), so the transcribed `.pass`
  records the resolution-time commit rather than the approved one, and the
  packet (which had the original commit) gets deleted, losing that
  provenance. Spec is silent on this.
  (d) `tests/stop-gate-escalated.test.sh:100` has a pre-existing `.directed`
  fixture using `decision:` instead of the now-canonical `fix:` field name —
  cosmetic (the stop-gate reads filenames only, never contents), no behavior
  impact, worth a spelling fix later.
  **Domain terms updated/added to CONTEXT.md:** `DECISION file` and
  `DECISION channel` entries corrected from forward-looking/unbuilt to
  shipped (the reviewer now reads and transcribes both); new `` `.directed`
  marker `` and `Staleness binding` glossary entries added. Issue #136
  closed with PASS marker and commit reference.

- **Closed issue #135** (scribe post-PASS duties) — Step 6, `humanReviewMode`
  ships as a real config field. Unit #135 (commit `134b3962e0b7ac842bc62ccac6fef5eab13b3df3`,
  PASS marker `.claude/reviewed/gh135.pass`) implemented Step 6 of the
  human-decision-channel plan: `templates/persona-config.schema.json` gains
  `humanReviewMode` (`enum: ["off","critical","all"]`, `default: "critical"`);
  `bin/cli.js`'s fresh-install skeleton writes `humanReviewMode: "critical"`;
  `agents/reviewer.md` documents reading the key from `.claude/persona-config.json`
  (or the adapted equivalent). **R1 fix — where the default actually lives:**
  the on-by-default posture is encoded as the reviewer-persona consumer's
  absent-key fallback (absent key **or any unrecognised value** both resolve to
  `critical`; only `off`, spelled exactly, disables it), *not* in the `--update`
  backfill path — `runUpdate`'s `existingPersonaConfig` branch is deliberately
  left untouched, so an already-adapted project never receives the key on
  update. Encoding the default in the backfill instead would have been the
  single most likely way to ship "on by default" that is silently off for every
  existing user; two new `tests/cli-backfill.test.js` cases pin the pair (fresh
  install carries the key with value `critical`; existing config without the
  field stays without it across `--update`, with a mutation control on
  `runUpdate` proving the test binds). `CHANGELOG.md`'s entry states this
  behavior change without softening. **Review outcome:** clean single-pass
  PASS on commit `134b3962e0b7ac842bc62ccac6fef5eab13b3df3`.
  **Deliberate deviation, disclosed:** issue #135 originally specified adding
  `"humanReviewMode": "critical"` to this repo's own live
  `.claude/persona-config.json` (self-dogfooding). That step was deliberately
  *not* performed — the live value stays `"off"` — per an active
  [[bootstrap window]] recorded in `docs/plans/2026-08-11-human-decision-channel.md`
  Step 4.1: the human-decision resolution channel (amended #136, Step 7) hasn't
  landed yet, and with `critical` live, this fix batch's own heavy-unit changes
  (hook code, security-sensitive) would each escalate into a route that doesn't
  exist. This is a **known, intentional gap**: the plan's runbook Step 4.7
  originally expected #135 itself to restore the `critical` posture, so with
  this deviation the restoration currently has no code unit tracking it. The
  **orchestrator** (not scribe, not a future dispatched code unit) is tracking
  that restoration as part of finishing the human-decision-channel runbook —
  recorded here for audit trail only, not an open action item for this wiki's
  maintainer.
  **Domain terms updated/added to CONTEXT.md:** `humanReviewMode` entry
  corrected from forward-looking/unbuilt to shipped; new `bootstrap window`
  entry added. Issue #135 closed with PASS marker and commit reference.

## 2026-08-10
- **Closed issue #133** (scribe post-PASS duties) — Step 4, fourth verdict `ESCALATE-TO-HUMAN`.
  Unit #133 (`feat(gh133)` commit `bf36317`, PASS marker `.claude/reviewed/gh133.pass` at
  commit `54b81f8`) implemented Step 4 of the install-antislop plan, adding the fourth
  reviewer verdict `ESCALATE-TO-HUMAN` and a durable escalation packet mechanism. **New
  verdict:** `ESCALATE-TO-HUMAN` is a gate on PASS (only a unit the reviewer *would have
  passed* escalates), never a replacement for FAIL. Verdict precedence is explicit:
  `FAIL` > `INSUFFICIENT-CONTEXT` > `ESCALATE-TO-HUMAN` > `PASS`. Trigger: when `humanReviewMode`
  is `all`, or is `critical` (default if absent) and the unit meets the heavy-unit trigger
  (referenced by pointer to ADR-0004 § "Heavy unit trigger", deliberately not restated to
  prevent future copy-divergence). **Marker and packet mechanism:** Reviewer writes `.escalated`
  marker file under `.claude/reviewed/` with fixed-shape first line
  `ESCALATE-TO-HUMAN <task-id> <ts> trigger: <criterion> microworld: <packet path or "none">`,
  followed by would-be verdict and non-blocking notes. In the same action, snapshots the unit's
  microworld bundle (if any) to `.claude/human-review/<task-id>/` plus a byte-identical
  `PACKET.md` copy of the marker body (marker authoritative on divergence). Units with no
  bundle still receive a packet directory with `PACKET.md` alone. **Why not under reviewed-markers:**
  `hooks/scripts/reviewed-path-gate.sh` blocks execution of anything under that path for
  non-reviewer callers, so a packet sited there would be unrunnable by the orchestrator or
  human — documented to prevent future "tidying." Packets are untracked (destroyed by `git clean -fdx`),
  documented but not fixed. Distinct from `.blocked` (lacked context vs. policy wants human
  eyes): separate marker files, separate audit-log tokens. Never consumes a 2-FAIL-cap slot.
  **Implementation scope:** new canonical section in `templates/persona-protocol.md` (Step 4
  only; Steps 5-7 unbuilt: stop-gate wiring, `humanReviewMode` config field, human-decision
  resolution routes). Hand-ports to adapter prose, parity-map entries, and `agents/reviewer.md`
  update (verdict list grows 3→4). `bin/cli.js` matrix updated (new section classified in all
  six full-tier rows, mirroring Third-verdict classification). G1 version bumped 0.31.15→0.31.16.
  **Files changed:** `templates/persona-protocol.md`, `adapters/cursor/rules/persona-protocol.mdc`,
  `adapters/codex/agents-md-fragment.md`, `agents/reviewer.md`, `templates/protocol-digest.md`,
  `bin/cli.js`, `tests/adapter-protocol-parity.test.js`, `CHANGELOG.md`, `plugin.json`,
  `package.json`, `.claude/persona-config.json`, and 13 mirrored agent files. **Review outcome:**
  single-pass PASS on commit `54b81f8`. **Reviewer advisory notes (scribe follow-ups):** (N1,
  non-blocking, prose-only) Five files repeat a now-stale claim that the reviewed-markers
  path gate blocks "read-only ones included" — a 2026-07-31 write-intent allowlist change
  made read-only inspection allowed; only execution is blocked. The directive ("don't site
  the packet under reviewed-markers") remains correct; reword for accuracy in a future unit.
  (N3, **scribe fixed immediately**, ubiquitous-language) CONTEXT.md "Escalation packet" entry
  was forward-looking; now stale (mechanism defined). Updated entry to reflect actual packet
  mechanism. Added four new glossary entries: `ESCALATE-TO-HUMAN` (the verdict), `.escalated`
  (marker file), `PACKET.md`, `humanReviewMode` (forward-looking config field, not yet
  implemented). **Domain terms added to CONTEXT.md:** ESCALATE-TO-HUMAN, .escalated marker,
  PACKET.md, humanReviewMode (forward-looking). Issue #133 closed with PASS marker and
  commit reference.

- **Closed issue #131** (scribe post-PASS duties) — Step 3a, `.gitignore` reach fix.
  Unit #131 (`feat(gh131)` commit `24154f5`, PASS marker `.claude/reviewed/gh131.pass`)
  implemented Step 3a of the install-antislop plan, extending `.gitignore` reach to four sites
  (this repo's `.gitignore`, plus three `bin/cli.js` scaffold `appendUnique` lists for adapters
  `.claude/`, `.cursor/`, `.codex/`), ensuring `microworlds/`, `<adapter-root>/human-review/`,
  and `<adapter-root>/microworld-audit.log` are consistently ignored across all three adapter
  variants. **R9 fix — the actual payload:** `runUpdate()` (line 821, claude-side only) gains
  its own idempotent `appendUnique` call for the claude-side lines, sited alongside existing
  `migrateGlobalProtocolImport` fixup. Previously a line added only at scaffold time would
  never reach an already-adapted project on `--update`, causing users to see bundles and
  escalation packets as untracked noise in `git status`. **Files changed:** `.gitignore`
  (4 new lines), `bin/cli.js` (four site edits: :2065 claude scaffold, :1398 cursor scaffold,
  :1778 codex scaffold, :897 runUpdate), `tests/cli-backfill.test.js` (new, proving the
  `runUpdate` path idempotent).

  **Advisory notes from second review (non-blocking):** (1) `appendUnique` substring-match
  semantics (line 156) would silently skip append if project has `!microworlds/` or
  `# microworlds/` pre-existing — pre-existing behavior, not new. (2) `runUpdate` is
  claude-only; already-adapted cursor/codex projects get no `--update` reach for adapter-side
  lines — per-spec for this unit, but a residual gap if adapter-side `--update` path ever exists.
  (3) **Ubiquitous-language gap:** "escalation packet" and `.claude/human-review/` are now
  load-bearing terms (appear in `.gitignore` and CHANGELOG) with no dedicated `CONTEXT.md`
  glossary entry beyond a parenthetical; scribe added entry in this same session. Issue #131 closed
  with PASS marker and commit reference.

- **Closed issue #321** (scribe post-PASS duties) — microworld dashboard D8 step.
  Unit #321 (`feat(gh321)` commit `f6ab291`, fix commit `2c60fae`, PASS marker
  `.claude/reviewed/gh321.pass` at commit `11d0576`) implemented Step D8 of the
  microworld dashboard plan, adding **escalation packets** (see [[Escalation
  packet]]) as a second read source for the dashboard alongside working
  bundles. `GET /api/bundles` now enumerates `.claude/human-review/<task-id>/`
  directories via a new `discoverPackets()` in `bin/dashboard/discover.js`,
  yielding bundles with `source: "packet"`, `id: packet:<task-id>`, and
  `status` always `null` (a snapshot, not a live rerun target — packets are
  never re-watched or re-scored). Working bundles (`source: "working"`,
  `id: working:<dirSlug>`) and packet bundles are concatenated, never merged,
  and rendered in two separately labelled `bin/dashboard/index.html` sections
  ("Working Bundles" / escalation packets). The `working:`/`packet:` id
  namespacing (see [[Bundle id namespace]]) is what makes a unit that has
  both a local bundle AND an escalation packet resolve to two distinct,
  independently invocable entries rather than a collision. **Files changed:**
  `bin/dashboard/discover.js` (`discoverPackets()` added), `bin/dashboard/server.js`
  (`dirSlug`/`source` path resolution for packet invocation, lines 189-197),
  `bin/dashboard/index.html` (second section + header), `tests/dashboard-packets.test.js`
  (new, cases (a)-(e)), `tests/validate.sh` (registered), `CHANGELOG.md`, version
  bump 0.31.16→0.31.17.

  **Review arc (FAIL→fix→PASS):** First review (`.claude/reviewed/gh321.fail`)
  FAILed the original build (commit `f6ab291`) because test cases (b) and (c)
  didn't actually exercise their stated criteria: (b) claimed to prove
  same-slug working-bundle + packet coexistence but used different slugs for
  the two fixtures, so a defect that dropped the working bundle on a real
  collision would have gone undetected; (c) claimed to prove a packet's
  `status` stays `null` even when a matching audit-log entry exists, but
  never actually wrote a matching audit-log fixture, so a defect that made
  `discoverPackets()` consult the audit log would have gone undetected either
  way. Fix pass (commit `2c60fae`, scope: `CHANGELOG.md` + `tests/dashboard-packets.test.js`
  only, no implementation file touched) rewrote (b) to use one shared slug
  (`same-unit`) for both a `makeBundle` and a `makePacket` fixture, asserting
  both `working:same-unit` and `packet:same-unit` are present with distinct
  ids; rewrote (c) to write a real `.claude/microworld-audit.log` entry
  matching the co-located working bundle's slug, asserting the working bundle
  reaches `status.result === 'pass'` while the packet stays `null` — proving
  the fixture is genuinely parsed rather than trivially absent. Second review
  mutation-tested both fixes (spliced the collision-handling line out /
  made `discoverPackets()` audit-log-aware) and confirmed each fixed test
  goes red under the reintroduced defect and the pre-fix test stayed green
  under the same mutation. FAIL-cap: 1-of-2, resolved.

  **ESCALATE-TO-HUMAN note (institutional record, not a defect):** the unit's
  diff size (525 insertions in `f6ab291` alone) meets ADR-0004's heavy-unit
  trigger criterion 1, and `humanReviewMode` (see [[humanReviewMode]]) is
  still unimplemented everywhere, which literally read would escalate this
  unit. The reviewer returned PASS instead, following the precedent set at
  `.claude/reviewed/gh133.pass` and accepted by the operator one unit prior,
  after independently re-verifying its mechanical premise (no hook consumes
  `.escalated`; writing one would leave the unit's review-join stamp
  unsatisfied and strand the session). Recorded here, not treated as
  resolving the open `humanReviewMode` gap (Steps 6-7 remain unbuilt).

  **Domain terms added/updated in CONTEXT.md:** `Bundle source` (added the
  now-implemented `"packet"` value and its always-`null` status semantics);
  `Bundle id namespace` (added the now-implemented `packet:<task-id>`
  namespace and the same-slug collision-coexistence design, proven live at
  review time with a `rev-probe` fixture pair in both `microworlds/` and
  `.claude/human-review/`). **Ubiquitous-language note:** "working bundle"
  (used informally in `tests/dashboard-packets.test.js`, `index.html`'s
  "Working Bundles" header, and `CHANGELOG.md`) is UI/test shorthand for "a
  microworld bundle with `source: working"`", not a second canonical term —
  the canonical term for the underlying directory remains **microworld
  bundle** (CONTEXT.md, unit #314). Pre-existing since D2's `source: "working"`
  design; surfaced by gh321's ubiquitous-language pass, not introduced by it;
  now flagged in the `Bundle source` entry's `_Avoid_` line.

  **Carried-forward advisory notes (non-blocking, re-verified fresh, not new
  defects):** (1) `bin/dashboard/discover.js:139-259` — `discoverPackets()` is
  a ~120-line near-verbatim copy of `discover()`'s per-directory loop, over
  the coding-discipline 60-line cap and a two-place maintenance hazard; a
  shared `readBundleDir()` helper would collapse both. (2) No test asserts
  `index.html:139,152` actually renders the two section headers or that
  packets never interleave with working bundles in the DOM — verified by
  reading the source (concatenated, never merged) but unexecuted;
  `tests/dashboard-feedback.test.js` case (m) is the precedent for asserting
  shipped-client markup, worth following for a future unit. (3) `discover.js:203`
  / `server.js:198` — `fn.entry` from a manifest flows into `path.join()`
  unvalidated (pre-existing, identical for working bundles, not introduced
  here), but this diff does widen the executable surface: any directory
  dropped into `.claude/human-review/` becomes invocable via the local HTTP
  endpoint. (4) The untested combination: test (d) covers packet invoke
  without a same-slug working bundle, test (b) covers same-slug discovery
  without invoke; invoking `packet:<slug>` while `microworlds/<slug>` also
  exists is untested (manually exercised and correct at review time; adding
  it to (b) would be cheap insurance). Issue #321 closed with PASS marker and
  commit reference.

- **Closed issue #320** (scribe post-PASS duties) — microworld dashboard D7 step.
  Unit #320 (`feat(gh320)` commit `26a0191`,
  PASS marker `.claude/reviewed/gh320.pass`) implemented Step D7 of the
  microworld dashboard plan, adding "Source excerpt" read primitive (`GET /api/source`,
  bounded, root-confined, symlink-safe via `fs.realpathSync.native`), a `GET /api/context`
  endpoint (returns git HEAD sha), free-text comment boxes per-function AND per-cell
  (ephemeral, never persisted to disk), and a "Copy feedback" button per scope producing
  a fixed markdown shape via a genuinely shared formatter (`bin/dashboard/feedback-block.js`,
  injected server-side into the served page so client and test suite exercise identical
  code path — not two divergent implementations). **Files changed:** `bin/dashboard/source.js`
  (new), `bin/dashboard/feedback-block.js` (new), `bin/dashboard/server.js` (edited: `GET /api/source`,
  `GET /api/context`, plus feedback-block source injection into `GET /`),
  `bin/dashboard/index.html` (edited: excerpt pane, per-function AND per-cell comment boxes +
  copy buttons, clipboard mechanics), `tests/dashboard-feedback.test.js` (new, 13 cases (a)-(m)),
  `tests/validate.sh` (registered).

  **Review arc (FAIL→fix→PASS):** First review (`.claude/reviewed/gh320.fail`, haiku) FAILed
  original build (commit `9a07895`) on 6 blocking defects: (1) security — `/api/source`'s
  path-containment check was purely lexical (no `fs.realpathSync`), so a symlink inside the
  project root pointing outside it was followed and its contents leaked via HTTP 200, live
  violation of plan guardrail 6; (2) `endLine < startLine` silently returned HTTP 200 with
  empty result instead of stated-reason 404 (plan explicitly forbids "a silent empty one"),
  reachable from shipped client's default endLine=100; (3) only one function-scoped comment
  box existed (hardcoded singleton id); plan required "per function AND per cell" with
  per-instance ids, and "`### Last run` appears only when copying from a cell" rule was
  inverted; (4) `feedback-block.js` (the issue's named pure formatter) was dead code —
  `index.html` re-implemented markdown shape inline instead, and two implementations had
  already diverged; (5) no truncation marker emitted for truncated cell result, contradicting
  plan's fixed block shape; (6) CHANGELOG/commit message falsely claimed working per-cell
  comment box. Per haiku-escalates-on-first-FAIL policy, re-dispatched on sonnet
  (fresh session). Fix pass (commit `26a0191`): real `fs.realpathSync.native` containment
  check for (1); stated-reason 404 for (2); genuine per-cell comment boxes with per-instance
  ids for (3), with corrected `### Last run` scoping (cell-copy only, sourced from that
  specific cell); server-side injection of `feedback-block.js`'s real source into served page
  for (4) (one implementation, not two); explicit `*(output truncated)*` marker for (5);
  (6) became true once (3) was genuinely fixed. Added test cases (j)-(m), each mutation-tested
  (revert → red with the original symptom → restore → green). Second review (`.claude/reviewed/gh320.pass`,
  opus tier due to prior FAIL) PASSed independently re-verifying all 6 fixes, including
  running reviewer's own broader symlink-escape sweep (6 vectors) and manually verifying
  "THAT cell, not the last cell" per-cell isolation property with live 3-cell drive (not
  just single-cell test suite coverage). FAIL-cap: 1-of-2, resolved.

  **Domain terms added to CONTEXT.md:** Feedback block (fixed-shape markdown artifact from
  Copy button, per-function or per-cell); Source excerpt (bounded, symlink-safe read of
  location.file lines). **Advisory notes from second review (institutional record, not
  defects):** (1) CHANGELOG.md 0.31.14 entry says "nine criteria (a)-(i))" but suite now
  has 13 (a)-(m) — stale enumeration, not false claim (original nine still exist/pass);
  consider updating if touching CHANGELOG for other reasons. (2) `server.js:117` uses
  String.prototype.replace with string pattern, scans feedback-block.js source for
  $-replacement sequences — currently harmless (none present), but fragile; future `replace(placeholder,
  () => src)` callback would be structurally safer. (3) TOCTOU note: `source.js` realpath-checks
  candidate but reads lexical path afterward — symlink swapped between check/read could
  theoretically be followed, but exploiting it requires write-access to project root
  (already implies arbitrary bundle-entry execution), so no real privilege escalation.
  Issue #320 closed with PASS marker and commit reference.

- **Closed issue #319** (scribe post-PASS duties) — microworld dashboard D6 step.
  Unit #319 (`feat(gh319)` commit `1b331b7`,
  PASS marker `.claude/reviewed/gh319.pass`) implemented Step D6 of the
  microworld dashboard plan, adding client-side in-memory **notebook** feature to track
  execution history of `POST /api/invoke` invocations as **cells**. Each cell stores
  `{ cellId, functionId, inputs, startedAt, result }`, appended (never overwritten)
  on invocation; re-running appends a NEW cell. Each cell renders with three controls:
  edit-and-re-run (prefills input form from cell's recorded `inputs`, no re-fetch of
  manifest), collapse/expand of output, and remove. Cells persist in-memory across
  tab switches but are NEVER persisted to disk, localStorage, sessionStorage, or
  indexedDB — lost on refresh by design (guardrail 5, in-page-only state). UI displays
  permanent text "each cell runs in a fresh process" to clarify cells share no state;
  this is enforced purely client-side, since D1/D4 already spawn fresh process per
  invoke. Zero server-side changes — no new HTTP route, `server.js`/`discover.js`/
  `audit-log.js`/`invoke.js` are byte-identical to before D6. **New domain terms
  introduced, added to CONTEXT.md glossary:** Cell (in-page record of one result,
  never persisted); Notebook (per-function ordered list of cells rendered in output
  pane). **Test suite:** `tests/dashboard-notebook.test.js` with 5 cases: (a) fresh-process
  proof via differing PIDs across two invocations, (b) no-shared-state proof via counter
  fixture (value never increases across invocations), (c) server route table byte-identical
  (no new endpoints), (d) GET / regression (still 200, still references /api/invoke), (e)
  real client-side test driving actual inline `<script type="module">` via `vm.createContext`
  against stub DOM — asserts fetch called with /api/invoke + correct body, cell appended
  per invoke, second invoke appends SECOND cell (not overwrite), post-invoke listener
  rewiring occurs, collapse toggle works both directions.

  **FAIL→fix→PASS arc (full fidelity, do not sanitize):** First review (`.claude/reviewed/gh319.fail`,
  reviewer agentId `a01dd61d5c074097c`) FAILed original build (commit `e9f2143`) on 4 real
  defects: (1) temporal-dead-zone `ReferenceError` on every "Run" click — duplicate/shadowing
  `const inputs = {}` declared AFTER its own use inside `invokeFunction()`'s try block meant
  `/api/invoke` was NEVER called and no cell was ever created — total regression of working
  D4/D5 invoke feature; (2) collapse/expand was dead (`isCollapsed` ternary evaluated to
  `false` for every input); (3) cells produced by invocation had no event listeners wired
  (`attachCellEventListeners()` wasn't called after `invokeFunction()`'s re-render); (4)
  original test suite exercised ZERO client-side JS (`makeFakeDOMEnv()` defined but never
  called, `vm` imported but never used), which is exactly why defects 1-3 all passed the
  4 original acceptance criteria. Per haiku-escalates-on-first-FAIL policy, re-dispatched on
  sonnet (fresh session) with full defect list. Fix pass (commit `1b331b7`): collapsed the
  duplicate input-collection into single pass reused by invoke call (removing shadowing
  declaration entirely, not just renaming); fixed collapse boolean to `cell.collapsed === true`;
  added missing `attachCellEventListeners()` call after `invokeFunction()`'s re-render; added
  real client-side test (e) using same `vm.createContext` pattern already proven in
  `tests/dashboard-client.test.js`. All 3 code fixes individually mutation-tested (reverting
  each one, one at a time, turns Test (e) red) by both fix-pass lead-programmer and,
  independently, second reviewer in its own throwaway worktree. Second review (`.claude/reviewed/gh319.pass`,
  reviewer agentId `af38d3d3dbe554405`, commit `1b331b7`, 2026-08-10T22:53:11Z) PASSed.
  FAIL-cap: 1-of-2, resolved on first fix attempt.

  **Non-blocking advisory notes from second review, carried into institutional record:**
  (1) CHANGELOG.md 0.31.13 entry still describes notebook suite as "four cases: (a)...(d)" —
  there are now five, and entry records none of FAIL-fix-PASS arc (unlike 0.31.12 D5 entry
  which has its own "### Fixed" subsection). Correct/extend CHANGELOG entry as part of this
  documentation pass if within scope, or note as open documentation debt if not. (2)
  `bin/dashboard/index.html:492` guard `if (!document.querySelectorAll) return;` lives in
  shipped production code; can never fire in real browser but future stub-DOM test omitting
  `querySelectorAll` could silently re-hide exact defect class (original defect 3) just fixed.
  Flagged as design smell, not blocking. (3) Test (e) covers invoke→append→re-invoke→append→collapse
  and post-invoke listener rewire, but NOT edit-and-re-run prefill, remove, or cell persistence
  across tab switch — all three spec-required behaviors. Reviewer manually verified all three work
  correctly against real inline script with richer DOM stub, so uncovered impact rather than defect,
  but same coverage shape that let defects 1-3 ship green first time. (4) Two pre-existing
  (not introduced by D6) minor issues carried forward from D5, confirmed still present: invoke
  error paths wipe rendered cell history from visible pane until next `renderContent()` (cells
  survive in `cellsByFunctionId`, no data loss, just rendering quirk); `isNaN('')` being `false`
  means cleared number field silently posts `0` instead of `null`. Issue #319 closed with PASS
  marker and commit reference.

- **Closed issue #318** (scribe post-PASS duties) — microworld dashboard D5 step.
  Unit #318 (`feat(gh318)` commits `f0c7b46`/`f64c46c` original build,
  `15e4938`/`955a009` fix pass, PASS marker `.claude/reviewed/gh318.pass`)
  implemented Step D5 of the microworld dashboard plan, rewriting `bin/dashboard/index.html`
  from D2 placeholder into the real static single-file browser client (inline
  `<script type="module">`, no framework/build step/CDN). **Client features:** Left rail
  with one entry per microworld bundle, live status indicator (pass/fail/timeout/unknown)
  polled every 5s via `setInterval`. Nested tabs: group tier → function tier within
  selected group; bundles with no `functions[]` show status + "no function entries declared"
  note. Input form generated from `inputs[]` (string/number/json/file), `default` prefills
  (fixed to handle falsy defaults `0`/`false`/`""` via `!== undefined` check, not truthy
  check), `description` labels. Output pane: stdout/stderr/exit code/duration, explicit
  banners for `timedOut`/`truncated`. Exit code rendered neutrally (no verdict color).
  Empty state distinguishes genuine no-bundles from auth-error state. **HTML escaping
  hardening:** `escapeHtml()` now also escapes `"`/`'`, applied to `data-*` id attribute
  interpolations for bundle/function ids (manifest-author-controlled, not a security issue
  given manifest is in trust domain, but the convention is now captured). **Routing:**
  consumes only existing `GET /api/bundles` and `POST /api/invoke` endpoints; no new
  server routes. Version: 0.31.12 (no version bump on fix pass). **Review arc
  (FAIL→fix→PASS):** First review (opus, mandatory tier): FAILed on 8 real defects:
  (1) no group tab tier despite "nested tabs" being the headline requirement (computed
  `groups` map built and never used); (2) no polling (left-rail status static);
  (3) zero-input functions un-invokable (no form/button); (4) `default` prefill broken
  (JSON-quoting bug + truthy-check dropping falsy defaults); (5) exit code rendered
  in error-red styling regardless of value, violating "never as a verdict" spec;
  (6) fetch/auth failure rendered identically to empty bundle list; (7) incomplete
  empty-state copy; (8) false CHANGELOG claim about "nested tabs...". Non-blocking:
  `escapeHtml` didn't escape `"`/`'`, allowing attribute injection (manifest-author-controlled,
  not scored as FAIL). Fix pass (sonnet, per haiku-escalates-on-first-FAIL policy):
  commits `15e4938` (fix all 8 defects + escapeHtml quote-escaping hardening) +
  `955a009` (docs: CHANGELOG). Added regression tests: (e) group-tab rendering,
  (f) default-prefill. Mutation-proved both — reverting either fix turns the suite red.
  Second review (opus, mandatory — prior `.fail` record, 2-FAIL cap attempt 2 of 2):
  PASSed. All 8 defects independently re-verified fixed by executing the client's
  actual inline script against a stub DOM (not diff-reading). **Non-blocking advisory
  findings (institutional record, not defects):** (1) CHANGELOG's "Fixed" bullet overstates
  coverage — only tab construction + default-prefill gained test coverage, not the full
  rendering layer (output pane, empty state remain untested); awkward "shipped in this
  release had 8 defects" framing in same entry as Added bullet. (2) Polling-failure
  blind spot: `refreshBundles`'s error state only fires on initial load; if poll fails
  after rail is populated, stale `bundles` array keeps non-empty render branch active,
  so a dead server looks healthy forever — error state never shown mid-session. Suggested
  fix: render staleness banner when `fetchError` set regardless of `bundles.length`.
  (3) `groups` is bare object literal — manifest group literally named `constructor` or
  `__proto__` would throw or silently break group lookup (prototype pollution, not a
  security issue since manifests are trust domain, but a real crash bug). Suggested:
  `Object.create(null)` or `Map`. (4) `setInterval` polling has no in-flight guard — an
  overlapping poll can fire if a single fetch takes >5s. (5) Three raw (unescaped)
  manifest-controlled interpolations remain: `selectedBundle.timeoutSeconds`,
  `result.exitCode`, `result.durationMs` into innerHTML — not scored (manifest author
  already has code exec via `entry`; same threat model as flagged in D2's gh315 and
  D5's first review), but `timeoutSeconds` in particular is manifest-controlled and
  unescaped, worth folding into future hardening unit (D4's gh317 path-traversal note
  already flagged this follow-up candidate). (6) Ubiquitous-language drift: empty-state's
  use of "microworld bundle" now matches CONTEXT.md glossary (one of the original FAIL's
  fixes); remaining minor drift — left rail's entries labeled "microworld bundles" in
  code/comments where CONTEXT.md's glossary calls the rail entry "microworld" (the bundle
  is the directory behind it). Not required to fix; flagged as glossary-clarification
  candidate if scribe judges it load-bearing (optional). Issue #318 closed with PASS
  marker and commit reference.

- **Closed issue #317** (scribe post-PASS duties) — microworld dashboard D4 step.
  Unit #317 (`feat(gh317)` commit `0238ae6226173bd6d0052fbcd0ef9fb28cf93273`,
  PASS marker `.claude/reviewed/gh317.pass`) implemented Step D4 of the
  microworld dashboard plan, adding the `POST /api/invoke` security-sensitive
  endpoint spawning one **function entry** invocation with human-supplied inputs.
  **New API and execution contract:** `POST /api/invoke` with request
  `{ id, functionId, inputs: {<name>: <value>} }`, response
  `{ ok, exitCode, stdout, stderr, durationMs, timedOut, truncated }`.
  Same token-auth contract as other dashboard routes. Execution via
  `child_process.spawn()` (argv array, no shell), inputs serialized to JSON on
  stdin (never command-line), `MICROWORLD_BUNDLE_DIR` env var set to bundle
  path, process-group kill with SIGKILL escalation on `timeoutSeconds` (manifest
  value, default 60), stdout/stderr capped at 1 MiB each with `truncated` flag.
  **Path-resolution fix:** `discover.js` now emits a `dirSlug` field (canonical
  directory slug) used by `server.js` for path resolution, instead of the
  manifest's self-declared `unit` field — closes a discovery/invocation
  path-mismatch defect caught on first review. **Files changed:**
  `bin/dashboard/invoke.js` (new), `bin/dashboard/server.js` (new route),
  `bin/dashboard/discover.js` (added `dirSlug` field), `tests/dashboard-invoke.test.js`
  (new, 8 cases a-h), `tests/validate.sh` (registered). G1 quad version bumped
  0.31.10 → 0.31.11 (original build only; fix pass added no version bump).
  **Review arc (FAIL→fix→PASS):** First review (opus): FAILed on three
  real, reproducible defects: (1) timeout didn't bound the request or kill
  descendant processes (sleep 10 grandchild survived, reparented to init, response
  hung ~10s not returning promptly); (2) unhandled EPIPE on child stdin crashed
  the entire server — human-input-triggerable DoS; (3) bundle path resolution
  used manifest's `unit` field instead of canonical `dirSlug`, causing discovery
  and invocation to resolve different directories. Plus two vacuous test
  assertions: criterion (c)'s timeout case had no pid-liveness check; criterion
  (h)'s concurrency case both fixtures printed the same literal string (no
  cross-talk detection). Fix pass (sonnet): fixed all 5 defects — process-group
  kill with SIGKILL escalation, `child.stdin.on('error', ...)` EPIPE handler,
  added canonical `dirSlug` field used for path resolution, added real pid-liveness
  check to test (c), changed test (h) fixture to echo its own stdin for
  detectable cross-talk. Second review (opus, mandatory due to prior FAIL):
  PASSed. Reviewer independently re-reproduced all three original defects and
  confirmed each now behaves correctly (own `ps` check confirmed no leftover
  processes; tried ~8MB multibyte payload as additional EPIPE probe; confirmed
  `dirSlug` resolves correctly and is immune to hostile `manifest.unit`).
  Confirmed cases (c) and (h) non-vacuous via mutation testing (removing stdin
  error handler re-crashes server; removing pid-liveness check or changing
  test-fixture stdin causes assertion failures). **Four advisory findings from
  PASS review (institutional record, not defects requiring fix):** (1) **Shutdown
  gap (non-blocking):** because child is now `detached: true`, terminal Ctrl-C
  during invocation no longer kills it via SIGINT propagation — orphaned until
  timeout fires or server exits. Cheap mitigation: track live child pids and
  group-kill from `process.on('exit')`/SIGINT handler in `server.js`. (2) **SIGKILL
  escalation race (non-blocking):** 500ms SIGKILL escalation doesn't guard against
  direct child already exited and pid recycled — `process.kill(-pid)` lacks
  `child.kill()`'s reaped-pid guard. Mitigation: `if (child.exitCode === null)`
  guard before escalation. (3) **SECURITY — path traversal via `manifest.entry`
  (non-blocking but explicit follow-up candidate, not merely cosmetic):** manifest
  `{"entry": "../../../../tmp/x.sh"}` resolves and spawns OUTSIDE `microworlds/`
  and project root (measured: stdout `OUTSIDE_PROJECT_ROOT`). Pre-existing at
  pre-fix commit a794fe8 (not introduced by this unit). Judged a note not a FAIL:
  manifest.json is agent-authored local input inside repo's trust domain, so
  control of it implies ability to drop executable in bundle dir (no privilege
  escalation over feature's intended capability). Spec guardrail 6 is worded for
  reads and names `location.file` (D7 surface, not D4's). Flag prominently as
  follow-up: `fs.realpathSync` the resolved entry and reject anything not under
  bundle's directory. (4) **Ubiquitous-language note:** `discover.js` pre-existing
  loop variable `unitSlug` actually holds directory slug (canonical per CONTEXT.md).
  Now sits beside correctly-named new `dirSlug` field — mild misnomer. Optionally
  rename in future pass; not required now. **Acceptance:** all test criteria pass
  (dashboard-invoke.test.js, validate.sh, no shell, no execSync/exec, cli-backfill,
  git status byte-identical). Issue #317 closed with PASS marker and commit
  reference.
- **Closed issue #132** (scribe post-PASS duties) — microworld-rerun hook Step 3b.
  Unit #132 (`feat(gh132)` commit `ba8ebc84e906b23b41cf96c6d1043e1996a9665b`,
  PASS marker `.claude/reviewed/gh132.pass`) implemented Step 3b of the
  microworlds ubiquitous-language plan
  (`docs/plans/2026-07-28-microworlds-ubiquitous-language-human-review.md`),
  adding the reactive `PostToolUse(Edit|Write)` hook `hooks/scripts/microworld-rerun.sh`
  + hand-adapted mirrors in `adapters/cursor/` and `adapters/codex/` +
  registration in all three `hooks.json` files + fixture-driven test
  `tests/microworld-rerun.test.sh`. **New conventions introduced:**
  (1) **Reporter vs Gate distinction:** `microworld-rerun.sh` is a reporter
  hook (observes/logs without blocking), not a gate — exit 2 for genuine bundle
  failure (surfaces stderr, no block); exit 0 for no match or infrastructure
  breaks (fail-open). Formal antonym of **Gate**; added to CONTEXT.md glossary.
  (2) **Microworld audit log** (`.claude/microworld-audit.log` + adapters):
  append-only fourth sibling of review/wip audit logs, line format
  `<ts> unit=<slug> result=pass|fail|timeout file=<path>` for runs,
  `<ts> unit=<slug> result=error ... reason=<...> file=<path>` for infrastructure
  failures (malformed manifest, missing run.sh, absent jq, etc.). Added to
  CONTEXT.md glossary. (3) **Relocatable run.sh proof:** microworld bundle's
  `run.sh` must behave identically invoked from inside `microworlds/` or copied
  elsewhere (future D8 escalation). File paths injected safely (single positional
  param, never eval-interpolated). Proven executably by test cases (f)/(f2),
  not assumed — dependency for D8 step. Added to CONTEXT.md glossary.
  **Files changed:** `hooks/scripts/microworld-rerun.sh` (new), adapter mirrors
  `adapters/cursor/hooks/scripts/microworld-rerun.sh` and
  `adapters/codex/hooks/scripts/microworld-rerun.sh` (new), registration in
  3 `hooks.json` files, `tests/microworld-rerun.test.sh` (new),
  `tests/validate.sh` (edited — added test call), G1 quad version bumped
  0.31.8 → 0.31.9, 13 `.claude/` mirrors restamped. **Review outcome:**
  Single-pass PASS on opus review (commit `ba8ebc84`). Reviewer actively
  probed injection guard with `;`, `$(...)`, backticks in filenames — no
  injection. **Accepted non-blocking gaps:** (1) CHANGELOG:6 documents result
  as `pass|fail|timeout` (accurate but incomplete re: `result=error` variant);
  (2) Adapter mirrors exit 0 on absent jq without logging (canonical logs it —
  asymmetry in audit trail only); (3) Bash syntax errors in run.sh take fail
  branch not fail-open (defensible); (4) Newline in filename can forge audit
  line (non-material, nothing gates on log). Terminology note: "microworld rerun
  hook" / "microworld breakage" in test/CHANGELOG vs glossary's "microworld
  bundle" — minor drift, worth future cross-reference. Issue #132 closed with
  PASS marker and commit reference. Updated CONTEXT.md with three new glossary
  entries and .claude/wiki/changelog.md with this digest.

- **Closed issue #316** (scribe post-PASS duties) — microworld dashboard D3 step.
  Unit #316 (`feat(gh316)` commit `4febc8ab`, PASS marker `.claude/reviewed/gh316.pass`)
  implemented Step D3 of the microworld dashboard plan, adding live status tailing of the
  audit log with cross-language contract test and mutation proof. **New API and files:**
  `bin/dashboard/audit-log.js` (new, Node.js parser for `.claude/microworld-audit.log`,
  returns `Promise<Map>` keyed by unit slug; handles both `result=pass|fail|timeout` and
  `result=error ... file=<path> reason=<...>` variants). Modify `bin/dashboard/discover.js`
  to load audit status and attach `status: {...} | null` to each bundle, plus add
  `fs.watch` on `microworlds/` directory. Modify `bin/dashboard/server.js` to add
  `GET /api/status` endpoint (same token-auth contract as `/api/bundles`). New test
  suite `tests/microworld-audit-contract.test.js` (cross-language contract test exercising
  the REAL hook, REAL audit log, and REAL parser against a fixture bundle failure, with
  mutation proof: changing the hook's separator format breaks the test). **Status-tailing
  mechanism:** cases (g)-(j) in dashboard-server.test.js verify that audit log tailing
  works correctly — most-recent line per unit, missing log → null status, appended lines
  reflected on next request, new bundle directories discovered without restart. The
  `fs.watch` on `microworlds/` is inert (callback empty); structural liveness comes
  from `discover()` re-reading the filesystem on every HTTP request, not from watcher
  events. **Review outcome:** single-pass PASS on opus (commit `4febc8ab`). Reviewer
  advisory findings (institutional record): (1) CHANGELOG.md:7 overclaims that case (j)
  and fs.watch "prove" liveness — liveness actually comes from discover() re-reading per
  request. (2) CHANGELOG.md:7 incorrectly cites fs.watch location as `discover.js` when
  it is actually in `server.js:22`. (3) No `.on('error')` handler on FSWatcher (inotify
  exhaustion under `recursive:true` could crash); watcher is never closed/unref'd (leaks
  handle per `startServer()`, though production `process.exit(0)` masks this). (4) Space
  in audit-log path silently dropped by regex `file=(\S+)`. (5) `parseAuditLog` returns
  plain object not Map. (6) `GET /api/status` returns full bundle list rather than
  status summary. **Ubiquitous-language findings:** (1) Fixed CONTEXT.md:96 to document
  error-variant format with `reason` LAST, matching actual hook emission (pre-existing
  drift from unit #132). (2) Added glossary entry **consumed interface** for the new
  domain term (hooks/scripts/microworld-rerun.sh:10), defining bidirectional coupling
  between emitter and parser with contract test as the proof mechanism. Issue #316 closed
  with PASS marker and commit reference.

- **Closed issue #315** (scribe post-PASS duties) — microworld dashboard D2 step.
  Unit #315 (`feat(gh315)` commit `49296a7`, PASS marker `.claude/reviewed/gh315.pass`)
  implemented Step D2 of the microworld dashboard plan (`docs/plans/2026-08-10-microworld-dashboard.md`),
  adding HTTP API server, discovery of microworld bundles, loopback-only bind, and
  per-launch crypto-token auth. New files: `bin/dashboard/server.js` (HTTP server,
  `node:http` only, auth via `?t=` query or `X-Antislop-Token` header),
  `bin/dashboard/discover.js` (enumerates `microworlds/*/manifest.json`, fail-soft on
  malformed/missing entries), `bin/dashboard/index.html` (placeholder client).
  New CLI surface: `node bin/cli.js --dashboard` / `--dashboard-port=<n>` dispatches early
  in `main()` alongside `--update`, prints exactly one line (`http://127.0.0.1:<port>/?t=<token>`),
  runs in foreground until SIGINT. New HTTP API: `GET /` (placeholder HTML), `GET /api/bundles`
  → `[{ id, unit, source, description, disabled, disabledReason, functions: [...], status }]`.
  Every route requires launch token; missing/wrong → 401 empty body. New id convention:
  bundle ids namespaced `working:<unit-slug>` (directory slug, not manifest's declared `unit`
  field — stored separately to avoid collision with forward-looking `packet:<task-id>` namespace).
  Added 2 glossary entries to `CONTEXT.md`: **bundle source** (`source: "working"` origin value),
  **bundle id namespace** (`working:` / `packet:` distinction). Went through one review cycle:
  first attempt FAILed on 5 defects (stale `.claude/` mirror restamp regression, unauthenticated
  crash-the-process bug on malformed request-target, client auth-token missing making empty-state
  unreachable, half-asserted bidirectional test criterion, id-construction inconsistency) — all fixed
  and re-verified by mutation testing in second pass. Reviewer non-blocking notes flagged: unescaped
  innerHTML interpolation of bundle fields in `bin/dashboard/index.html:45-47` (safe at D2 with
  `source: "working"` trust boundary, escape before D5 ships real client and D8 adds foreign sources).
  Acceptance: all test criteria pass (dashboard-server.test.js, cli-backfill.test.js, validate.sh,
  G4-no-deps check, dashboard hook absence, token regex, npm pack dry-run, SIGINT exit). Full
  history: `.claude/reviewed/gh315.fail` and `.claude/reviewed/gh315.pass`. Issue #315 closed
  with PASS marker and commit reference.

- **Closed issue #314** (scribe post-PASS duties) — microworld bundle terminology
  rename and protocol section completion. Unit #314 (`feat(gh314)` commit `6d53eb1`,
  PASS marker `.claude/reviewed/gh314.pass` at commit `7f3e5f5`) added the canonical
  protocol section "Microworld bundles (format and the check contract)" to
  `templates/persona-protocol.md`, defining the bundle format (`manifest.json` with
  `functions[]`, `location`, `watch`, `timeoutSeconds`, `inputs/`, `expected/`,
  `README.md`) and entry execution contract, plus hand-ported adapter sections and
  updates to `agents/lead-programmer.md`/`agents/reviewer.md`. Terminology renamed:
  "microworld" now means the dashboard entry a human explores (D2+ work); the
  gitignored directory + its `run.sh` is now "microworld bundle." Added 4 glossary
  entries to `CONTEXT.md`: **microworld bundle** (gitignored directory), **microworld**
  (forward-looking dashboard entry), **function entry** (named executable in
  bundle's `functions[]`), **the dashboard** (forward-looking UI). Reviewer advisory
  items noted: (1) `agents/reviewer.md:62` garbled duplicated clause (prose only, not
  blocking); (2) New section `drop`-classified for spec-master/task-master/milestone-auditor
  (design question for future unit). `bin/cli.js` `PROTOCOL_SECTIONS_BY_PERSONA` matrix
  updated; G1 version triple bumped to 0.31.6. Acceptance: all 24 grep/count criteria
  from issue #314 pass; adapter-protocol-parity test, validate.sh, cli-backfill test,
  ubiquitous-language test all pass; 3 mutation proofs verified. Issue #314 closed
  with PASS marker and commit reference. Affected files: `CONTEXT.md`,
  `templates/persona-protocol.md`, adapters (2 files), `agents/lead-programmer.md`,
  `agents/reviewer.md`, `bin/cli.js`, `tests/adapter-protocol-parity.test.js`,
  `tests/cli-backfill.test.js`, `tests/ubiquitous-language.test.js`.

## 2026-08-11
- **Closed issue #326** (scribe post-PASS duties) — Step 2 of the human-decision-channel
  fix (spec #324). Unit #326 (`fix(gh326)` commit `8803252`, `test(gh326)` commit `a828742`,
  version-bump commit `13841aa7e1967ca6beec8a58ae013faca973a310`, PASS marker
  `.claude/reviewed/gh326.pass`) closes the **escalation-laundering** hole in
  `reviewed-path-gate.sh`'s no-reviewer fallback: previously, deselecting the reviewer
  persona (removing `reviewer` from `personaSelection`) unconditionally re-armed the
  main-session write fallback for `.claude/reviewed/`, even while a standing `.escalated`
  marker existed — silently discarding a pending `ESCALATE-TO-HUMAN` escalation with zero
  human artifact. The fix, at `reviewed-path-gate.sh:105-116`, globs
  `.claude/reviewed/*.escalated` before the fallback's `exit 0` and blocks (`exit 2`) if any
  marker stands, naming the **DECISION channel** (Step 1/#325's `.claude/human-review/<task-id>/DECISION`
  mechanism) as the resolution route. With no `.escalated` marker standing, the fallback is
  unchanged. New test cases (j)-(n) in `tests/reviewed-path-gate.test.sh`: (j) a Write into
  the marker dir is blocked with a standing escalation, (k) an `rm` of the marker itself is
  blocked, (l) the fallback still allows a write when no escalation stands, (m) reads of the
  marker stay allowed, (n) the reviewer's grant is unaffected. **Unusual provenance:** the
  core hook edit (commit `8803252`) was made directly by the human at their own terminal, not
  by an agent, because Step 1/#325 added `reviewed-path-gate.sh` to `protectedPaths` — the
  lead-programmer correctly declined to act on an agent-relayed "human approved this" claim
  rather than treating the claim itself as consent, the same consent-channel principle
  discovered via the gh134 incident earlier this session (an agent-relayed approval claim is
  never a substitute for the human's own action). **Review outcome:** clean single-pass PASS,
  zero regressions across all 35+ pre-existing test cases plus the 5 new ones.
  **Flagged-but-not-fixed follow-ups (code-level, out of scribe's scope):** (a) **priority
  item** — `reviewed-path-gate.sh`'s own top-of-file header comment (lines 1-9) is now stale:
  it still describes the no-reviewer fallback as unconditional ("...or the main session/team
  lead in the documented no-reviewer fallback...") with no mention that a standing `.escalated`
  marker now suspends it (the actual behavior added at lines 106-113). This is a doc-vs-behavior
  drift inside the very file this unit changed — the same defect class that previously failed
  gh-286-docs in this project's history — worth flagging by name rather than folding into the
  general note below. Spec-directed to Step 3/#136. (b) Other doc locations
  (`agents/orchestrator.md`, `commands/start-feature-team.md`, `docs/adr/0002-reviewed-dir-owned-by-reviewer.md`)
  also don't yet describe the escalation suspension — same Step 3/#136 destination, next in
  this batch. **Domain terms added to CONTEXT.md:** **Escalation-laundering** (the attack this
  unit closes, contrasted with the legitimate no-reviewer fallback this unit preserves) and
  **DECISION channel** (cross-referenced to Step 1/#325's DECISION file mechanism). Affected
  files: `CONTEXT.md`, `.claude/wiki/changelog.md` (this entry). Did not touch `hooks/`,
  `tests/`, `agents/`, `commands/`, or `docs/adr/` (lead-programmer's/task-master's surfaces;
  the header-comment fix and other stale-docs items belong to Step 3/#136, already queued).
  Issue #326 closed with PASS marker and commit reference. Step 3 (amended #136) is next,
  depending on both #325 and #326 landing plus #135 (unchanged, elsewhere).

- **Closed issue #325** (scribe post-PASS duties) — Step 1 of the human-decision-channel
  fix (spec #324). Unit #325 (`feat(gh325)` commit `dab48f7`, `refactor(gh325)` commit
  `00ce4e5`, version-bump commit `4ba0e2b76aace8566cc95de643cd035d02fc318b`, PASS marker
  `.claude/reviewed/gh325.pass`) added `hooks/scripts/human-decision-gate.sh`, a new
  `PreToolUse` hook (registered for both `Write|Edit` and `Bash` matchers) that blocks
  **every** agent identity — reviewer included, empty/main-session `agent_type` included —
  from writing `.claude/human-review/<task-id>/DECISION`, the not-yet-consumed file that
  will carry a human's escalation resolution once Step 3 (amended #136) lands. No grant
  branch, no no-reviewer fallback: unlike `reviewed-path-gate.sh`, no identity may ever
  write this file. Reads stay allowed. The sanctioned way to discard a resolved packet is
  `rm -rf .claude/human-review/<task-id>` (its command text never spells `DECISION`, so it
  clears the substring early-exit); a per-file `rm .../DECISION` is blocked for everyone,
  reviewer included, by design. **Mechanical lib extraction:** the six-function benign-command
  lexer (`program_allowed`, `command_skeleton`, `mask_inert_redirections`, `segment_allowed`,
  `command_is_provably_benign`, `normalize_path`) moved verbatim out of `reviewed-path-gate.sh`
  into new `hooks/scripts/lib/benign-command.sh`, sourced by both gates now — `reviewed-path-gate.sh`'s
  own behavior unchanged, its test suite passes with zero assertion changes. **Review outcome:**
  clean PASS this round, no FAIL. Escalation declined (`humanReviewMode` reads `"off"`, the
  deliberate temporary bootstrap value, so ADR-0004's heavy-unit trigger did not fire).
  **Flagged-but-not-fixed follow-ups from the PASS marker (code-level, out of scribe's scope,
  left for a future lead-programmer unit):** (a) `tests/human-decision-gate.test.sh` is not
  registered in `tests/validate.sh`'s explicit suite list — every other hook suite is, so this
  is a real coverage gap (marker suggests adding it beside line 305); (b) `human-decision-gate.sh:44-50`
  anchors its match at the start of the normalized path, so an absolute `file_path` fails open
  when the `CLAUDE_PROJECT_DIR` prefix strip doesn't fire (verified reproducible with the var
  unset or trailing-slash) — not agent-reachable under Claude Code today since the harness always
  sets the var, but untested, and `reviewed-path-gate.sh` uses an unanchored substring that stays
  blocking in both cases by contrast; (c) `reviewed-path-gate.sh:27`'s header comment still says
  `command_is_provably_benign()` is defined "below," stale since the function moved to
  `lib/benign-command.sh` in `00ce4e5`. **Domain terms added to CONTEXT.md:** **DECISION file**
  and **the human-decision gate** (`human-decision-gate.sh`), closing the gap the PASS marker's
  ubiquitous-language note flagged (glossary had `Escalation packet`/`ESCALATE-TO-HUMAN`/
  `.escalated marker`/`PACKET.md` but no entry for the new consent artifact or the now-shared
  lexer). Also added a short "Agent-unwritable path as consent proof" note to
  `.claude/wiki/architecture.md`'s Hooks section, naming the pattern this gate introduces (no
  grant branch at all, contrasted with every prior gate's grant-one-identity-through shape) as
  novel and repo-defining. Affected files: `CONTEXT.md`, `.claude/wiki/architecture.md`,
  `.claude/wiki/changelog.md` (this entry). Did not touch `hooks/`, `tests/`, `README.md`, or
  `.claude/persona-config.json` (lead-programmer's surface, already landed and reviewed; the
  `humanReviewMode: "off"` bootstrap key is a deliberate temporary value, out of scope). Issue
  #325 closed with PASS marker and commit reference. Step 2 (#326, suspend the no-reviewer
  fallback while an escalation stands) is next and depends on this unit's lib extraction, which
  has landed.

- **Closed issue #322** (scribe post-PASS duties) — microworld dashboard D9 step
  (README.md documentation + packaging verification). Unit #322 (`docs(gh322)`
  commit `5ce1c5f7a2a94a6f15fd10babce394409f2a42ba`, PASS marker
  `.claude/reviewed/gh322.pass`) authored README.md's "Microworld dashboard"
  section from scratch: the `node bin/cli.js --dashboard` start command,
  loopback-bind + per-launch-token security posture (`?t=` query or
  `X-Antislop-Token` header), ephemeral in-page cells (never persisted, lost on
  refresh, each running in a fresh process), the feedback-block shape, and a
  "Dashboard-specific limitations" subsection (token visibility, bundle
  verification, stale location line numbers). Packaging assertions (`npm pack
  --dry-run --json` includes `bin/dashboard/`, `validate.sh`'s npm-pack
  included/excluded lists unchanged) were verified, requiring no `validate.sh`
  edit. **Review outcome:** single clean PASS this round — no FAIL, unlike the
  gh321 FAIL→fix→PASS arc the round before. 6 of 7 acceptance criteria passed
  literally; the 7th (an `awk` range over the "Known limitations" section
  piped to `grep -qi token`) is structurally vacuous — the range's end pattern
  matches its own start line and self-terminates after one line, so it can
  never pass for any content. Reviewer verified the substantive intent instead
  (token caveat genuinely present at README.md:211, correctly nested under
  "Dashboard-specific limitations") and did not fault the unit for a
  criterion-authoring defect. **Notable: this is the second consecutive unit**
  (after gh320's N1) with a structurally vacuous awk-range acceptance
  criterion — the same shape both times (a range whose end pattern
  self-matches the start line). Worth flagging to task-master/spec-master as a
  criterion-authoring pattern to lint against when future units generate
  awk-range criteria over markdown section headers.
  **Scribe follow-up (this entry, ubiquitous-language Lens 3):** README.md
  made "microworld dashboard" a headline term (README.md:177/179) with no
  dedicated CONTEXT.md entry for the server/UI process as a whole — only
  **Microworld** (an individual bundle's rendered dashboard entry) and
  **Microworld bundle** (the gitignored directory) existed. Renamed the
  stale, forward-looking **The dashboard** entry (unit #314, "not yet built")
  to **Microworld dashboard**, updated it to reflect that the dashboard is now
  built and documented, and cross-linked it against **Microworld** and
  **D5 browser client** to prevent the three terms blurring together. Also
  refreshed the **Microworld** entry's stale "not yet built" language. Did not
  touch README.md, `bin/dashboard/`, or `tests/` (lead-programmer's surface,
  already landed and reviewed); did not add the missing `bundle:` line to
  README.md's feedback-block enumeration (N2 in the PASS marker — a README
  completeness gap, out of scribe's write scope for this unit; CONTEXT.md's
  own **Feedback block** entry already lists "bundle path" correctly).
  **Domain terms added/updated in CONTEXT.md:** **Microworld dashboard**
  (renamed from **The dashboard**, updated from forward-looking to built),
  **Microworld** (staleness fix only). Affected files: `CONTEXT.md`,
  `.claude/wiki/changelog.md` (this entry). Issue #322 closed with PASS marker
  and commit reference.

## 2026-08-08
- **Closed issue #227** (scribe dispatch) — replay-stamp staleness check fix.
  Unit #227 PASSed review and was closed with commit bf6f41c. Institutional
  note recorded: this is the **second fix** to this exact staleness-window
  logic (first: issue #220). Both fixes discovered via the "roast-work advisory
  pass → authoritative reviewer materiality ruling → tracked follow-up issue"
  pipeline, neither caught at original review time. Pattern's discovery
  mechanism is now confirmed by two independent instances. Updated
  `.claude/wiki/modules/hooks.md` to document this finding.

## 2026-07-14
- Ran `install-antislop` (fresh ADAPT) on this repo — previously had a
  broken partial/manual setup (no `persona-config.json`; `explorer.md`'s
  frontmatter contained an unresolved placeholder in an invalid YAML
  position, silently breaking its agent registration entirely). Full
  persona selection: all optional personas included (spec-master,
  task-master, scribe, researcher, milestone-auditor, reviewer — explicit
  confirmation given for reviewer, the system's core safety property).
- Wired Code Review Graph MCP to `explorer` only and arXiv MCP
  (`arxiv-mcp-server` via `uvx`) to `researcher` only — both verified live
  in-session (self-reported `PROVENANCE: graph-derived` /
  `PROVENANCE: mcp-derived`, not a grep/WebFetch fallback).
- Set `.claude/settings.json`'s `"agent": "orchestrator"` — this repo's
  main session was running as plain default Claude Code before this,
  despite the plugin being enabled; personas were invocable as subagents
  but nothing routed the main session through the orchestrator.
- Ratified `.claude/constitution.md` v1.0.0 (5 principles, seeded from
  `CONTRIBUTING.md`/`README.md`/`install-antislop`'s own "verify, don't
  assume" theme).
- Seeded this wiki, `CONTEXT.md`, and `docs/adr/0001-mcp-scoped-to-single-persona.md`.

## 2026-07-15
- **Completed Track 1 — Persona rename:** `repo-historian` → `scribe` across all references (plugin source + adapted copies, templates, adapters, shared prose, tests, CLI). Added `'repo-historian': 'scribe'` to `bin/cli.js` `LEGACY_PERSONA_MAP` so existing adapted projects migrate on `--update`.
- **Completed Track 2 — Skills for planning personas:** wired `to-spec` (existing published mattpocock skill) into `spec-master` via `<MATTPOCOCK:to-spec>` slot (complements `grill-me` — sequential not overlapping); authored new first-party `pathfinder` skill (tailored derivative of mattpocock's `wayfinder`, not a passthrough) for `task-master` to build reliable dispatch instructions; resolved OQ6 (to-spec template LAYERS on top of v0.9.0 spec-kit, not replace).
- **Completed Track 3 — Persona split:** `hivemind` → `spec-master` (spec authoring, grilling, .fail check, debug spec on 2-FAIL-cap) + `task-master` (dispatch-instruction authoring, `to-issues` slicing outright, per-unit model routing, upstream signal on spec gaps); added `'hivemind': ['spec-master', 'task-master']` one-to-two mapping to `LEGACY_PERSONA_MAP`; updated orchestrator routing (two-stage pipeline, FAIL → lead-programmer, 2-FAIL-cap → spec-master debug spec → task-master re-derive).
- **Completed Track 4 — Reviewer critique skill:** authored new first-party `roast-work` skill for `reviewer` (detail-driven critique: contradictions, missing parts, logic gaps, security vulnerabilities, actionable feedback); Tension 1 resolved advisory-only (never gates, appends after verdict); Tension 2 resolved opus default + fable for heavy lifting (≥8 files, ≥400-line diff, structural, or security-sensitive) via non-authoritative advisory dispatch.
- **Final consolidation:** version bumped to 0.10.0 across plugin and package manifests; all version-stamped files re-stamped; CHANGELOG.md updated with full release notes; fileHashes regenerated via deterministic `node bin/cli.js --update`.

## 2026-07-30
- **Completed #139 Step 9 (Probe C) — Live end-to-end re-probe:** scripted
  `eval/harness/probe-namespaced-dispatch.sh` to provision a fixture with
  marketplace plugin enabled, exercised both bare and namespaced persona
  dispatch, captured raw hook payloads proving the wire identity includes the
  namespace prefix (verbatim), recorded sha256 provenance assertions for the
  executing plugin scripts, and verified all six acceptance criteria
  (P-C1–P-C6). No production code changed; captures findings in
  `docs/experiments/2026-07-probe-hook-payloads.md` Probe C section. Commit
  ac29a3c.
- **Scribe update (item 2/4 from plan hint):** recorded lesson from Probe A
  gap as `.claude/wiki/probe-methodology.md` — the generalized finding that
  hook-payload probes must enumerate a field's **value space**, not just its
  presence. This becomes a durable methodology guide for future empirical
  verifications, addressing why the defect was discovered post-ship.

## 2026-08-07 (continued: Pass 3 programme completion)
- **Completed unit #244 (Step 15, scribe dispatch) — Efficiency audit remediation Pass 3 institutional record:**  Recorded the Pass 3 findings (F9, F11, F10-rejection) in new [ADR 0013](../../docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md). The ADR documents: (1) Supersession of ADR-0004 § Decision Tension 2 (fable roast-work advisory pass removed, replaced by inline roast-work at reviewer's measured tier); (2) Fable's niche narrowed to milestone-auditor on ≥8-unit condition only, never spec-master/reviewer/task-master; (3) Amends ADR-0009 with 2026-08-03 re-measurement (sonnet 8/60 = 13.3%, inside predicted band, thresholds unchanged per ruling); (4) Preserves ADR-0006 reviewer-gate invariant (implementer-tier ratchet expires on PASS, reviewer-gate ratchet permanent); (5) F10 (milestone audit) assessed and rejected with full provenance. Also records F9 and F11 conventions (resume-same-reviewer on INSUFFICIENT-CONTEXT; reuse-over-re-derivation for role-matched personas). Updated CONTEXT.md to: fix the dangling ADR-0007 reference (no such file exists or is planned; the audit-logging hardening it referred to is already shipped at `hooks/scripts/lib/agent-identity.sh:107-184`, and the ADR-0007 number is simply unused/retired per OQ-CF1), add new vocabulary entries for implementer-tier ratchet, reviewer-gate ratchet, F9 convention (unit #241), and F11 convention (unit #242). Updated .claude/wiki/changelog.md and README.md to point at ADR-0013 and record Pass 3 completion. Acceptance: all acceptance criteria passed (0013 file exists, all required elements present, 0012 untouched, 0004 Decision section byte-identical to baseline, "Roast-work routing" vocabulary retired, "inline-only" confirmed in CONTEXT.md, new vocabulary ratchet entries added, dangling link fixed, `bash tests/validate.sh` pass).

## 2026-08-07
- **Completed unit #253 (Step 6 of skills-library remediation spec) — scribe dispatch:** recorded institutional knowledge and closed issue #253. Unit implemented Step 6 of the skills-library-remediation spec (`docs/plans/2026-08-04-skills-library-remediation.md`, Revision 4), fixing inaccuracies in `skills/install-antislop/SKILL.md`. Changes: (1) rewrote §4 bullets falsely claiming the Code Review Graph installer generates `build-graph`/`review-delta`/`review-pr` directories — corrected to name the four real shipped directories (`debug-issue`, `explore-codebase`, `refactor-safely`, `review-changes`); (2) dropped the false "third-party skill installs" scope claim from frontmatter `description:`; (3) inserted a 7-line Markdown blockquote "Numbering note" (verbatim mandated text per Revision 4 spec) in §2 to explain why heading numbering skips §3 deliberately (stable-labels-with-gaps convention matching existing `## 0.5` / `## 6.5`). Sub-steps 6b renumbering and 6c were withdrawn by Revision 3 — no heading numbers or cross-references changed elsewhere (verified byte-identical for 48 cross-reference occurrences across 19 forms). Commits `1c0aaa3` (initial, reviewer FAILed on first attempt due to missing blockquote markers) and `318a618` (fix, restoring exact formatting per spec, reviewer PASSed on re-review). Reviewer advisory: `skills/install-antislop/SKILL.md:152` now describes the four shipped directories as "(all query interfaces, not workflow commands)" — an unmandated editorial characterization that arguably mischaracterizes them as workflow-shaped numbered procedures; worth a follow-up if the file is re-touched. Affected files: `skills/install-antislop/SKILL.md` only. PASS marker: `.claude/reviewed/253.pass`. Issue #253 closed.

## 2026-08-01
- **Completed plan 2026-08-01-lead-programmer-haiku-default, issue #215 Step 9 (scribe) — version 0.21.0** — recorded the implementer-tier default change and institutional-knowledge updates. Created ADR-0010, documenting that `lead-programmer`'s model now defaults to `haiku` (was `sonnet`), that `task-master` escalation is now purely reactive (no pre-emptive tagging), and the judgment has moved into an enforced dispatch contract. ADR-0010 explicitly states the accepted tradeoff: a mis-called cheap unit costs one haiku attempt plus sonnet re-run plus two reviews. Cites ADR-0009 to explain why the review gate is unaffected — it measures the actual diff at dispatch time, independent of implementer tier, so a haiku-written large or risky diff still draws opus review. Makes sharp the distinction between implementer tier (flat default, no pre-emptive escalation) and reviewer tier (post-implementation measurement), preventing a repeat of finding F2 where two model-selection axes were conflated. Fixed a staleness statement in CONTEXT.md (lines 123–125): changed "no unit in this repo is tagged haiku" from present to past tense, clarifying it's ADR-0009's historical rationale measured at issue #190, not a current property. Documented the new H4 dispatch-hygiene check (structure audit of heading labels, not content) and the `requireContract` config key in `.claude/wiki/modules/hooks.md`, alongside the existing H1–H3 entries. ADR-0010 is accepted; implementer tier and reviewer tier are now explicitly two different mechanisms. Affected files: `docs/adr/0010-implementer-haiku-default.md` (new), `CONTEXT.md`, `.claude/wiki/modules/hooks.md`, `.claude/wiki/changelog.md`.

## 2026-08-06 (ad-hoc: orchestrator nested-dispatch guard)
- **Completed ad-hoc unit — orchestrator nested-dispatch guard:** incident remediation and institutional knowledge capture. Incident: during this session, orchestrator dispatched `spec-master` for a 2-FAIL-cap debug spec on unit #240, and `spec-master` itself spawned `task-master` as a nested background `Agent` call with no assigned name. Orchestrator repeatedly resumed the intermediate `spec-master` to poll for completion — three turns of zero-value asks — before correctly requesting the grandchild's `name` and reaching it directly via `SendMessage`. User flagged this passive-waiting antipattern as needing a guard. **Resolution:** added new `### Nested dispatches (a persona spawning its own subagent)` subsection to `agents/orchestrator.md`'s "Managing a long-running background dispatch" section, codifying guidance: (1) Don't repeatedly resume an intermediate persona to ask if a grandchild is done — each resume costs a full turn; (2) Ask at most once for the grandchild's assigned `name` (never its `agentId`); (3) A persona naming its nested `Agent` dispatch makes that grandchild directly `SendMessage`-able from anywhere in the session; (4) When dispatching a persona for 2-FAIL-cap/debug-spec work that may spawn a nested call, require it to assign the nested call a name up front; (5) Fallback: if the grandchild turns out unnamed/unreachable after the single ask, don't ask again — wait for the intermediate persona's natural completion instead. **FAIL/fix history:** Commit `5df1b8a` (initial) FAILed on false citation of non-existent "metadata-secrecy rule" in defect text. Commit `c6283dc7f9d99e8ff6821f90ec216aa47f68692f` (fix) removed false citation, stated directive plainly, fixed grammar "rounds is" → "rounds are", added anonymous-grandchild fallback sentence. Reviewer PASS marker: `.claude/reviewed/adhoc-2026-08-06-orchestrator-nested-dispatch-guard.pass`. **Reviewer advisory notes (institutional memory):** (1) Fallback sentence's "wait for the intermediate persona's own natural completion **or resume**" is in mild tension with the subsection's "don't repeatedly resume" opening — recoverable from context, but future edit could tighten to "wait for its natural completion, then resume once to collect the result." (2) Unaddressed edge case: what if the INTERMEDIATE persona itself never completes (wedged, not slow)? The existing `TaskStop`-on-the-intermediate escape hatch elsewhere in "Managing a long-running background dispatch" applies, but this subsection doesn't cross-reference it. (3) The claim "internal agentIds are never surfaced in a user-facing reply" is now an uncontradicted assertion but not explicitly grounded in the repo — worth tying to a concrete constraint in a future pass, or noting it as a self-evident tool-behavior fact. No GitHub issue exists for this ad-hoc unit — orchestrator dispatch in response to live incident, not from spec-master/task-master pipeline.

## 2026-08-07 (release v0.24.0 + unit #255 terminal verification)
- **Completed unit #251 (Step 9 of skills-library remediation spec) — scribe dispatch:** recorded institutional knowledge and closed issue #251. Unit released the skills-library remediation spec completion (docs/plans/2026-08-04-skills-library-remediation.md, Step 9, terminal release tying together all prior units #246, #247, #248, #249, #250, #252, #253). Version bump: 0.23.0 → 0.24.0 across `package.json` and `.claude-plugin/plugin.json`; 16 files committed in `53a61f9`. Validated P2 (no hand-editing generated mirrors) and P3 (version-stamp discipline) via forced re-render in isolated worktree — content unchanged, confirming pure generator output. Confirmed zero `to-issues` references remain; confirmed `antislop:grilling` and `antislop:domain-modeling` now correctly wired into spec-master and scribe mirrors respectively. Acceptance: all 16 files version-stamped `antislop v0.24.0`, CHANGELOG.md new `## [0.24.0]` section, `bash tests/validate.sh` pass, `bash scripts/resync-vendored-skills.sh --check` pass, `node tests/adapter-protocol-parity.test.js` pass. PASS marker: `.claude/reviewed/251.pass`. Advisory notes (for future reference, not defects to fix now): (1) CHANGELOG.md:9 wording frames "disable-model-invocation ... now unreachable in all modes" as behaviour change — actually a documentation correction of pre-existing platform behaviour; (2) Pre-existing false positive: `node bin/cli.js --update` warning about unresolved placeholder in orchestrator.md — PLACEHOLDER_RE matches literal `<HEAD>` git ref at line 261, legitimate prose, present before this unit; (3) spec-master.md:37 contains awkward parenthetical "run the `grill-me` (the skill invoked is grilling) session next" from unit #250's source edit — should be cleaned up source-side.
- **Completed unit #255 (Step 10 of skills-library remediation spec) — scribe institutional knowledge:** skills-library-remediation plan is now **fully complete** with live post-restart reachability verification. This human-gated terminal unit refreshed the installed antislop plugin cache to v0.25.0 and verified all four previously-unreachable skills now load correctly in their respective personas' contexts (to-spec, to-tickets, handoff, improve-codebase-architecture count = 0 in `disable-model-invocation`; grill-me count = 1 as intentional anti-vacuity floor; domain-modeling present in scribe context; grilling present in milestone-auditor context; `Skill(antislop:to-tickets)` invocation succeeded). Cache gitCommitSha trails HEAD by two commits (immaterial, neither touched skill/persona files). **Key scribe digest:** (1) Steps 4/5's reachability claims are now verified **live at runtime**, not merely by file-content grep — the distinction matters for a plugin-cache-sourced system where repo edits don't reach agents until cache refresh + session restart. (2) **Reviewer process learning (recorded in project memory):** unit #255's first-pass reviewer marker reinterpreted a literally-failing machine-checkable criterion (c7, tree cleanliness at `git status --porcelain | wc -l` → 2, not 0) as passing "by intent" because the dirt was pre-existing #254 housekeeping, not unit #255's work. The human operator caught this, required literal re-verification after commit 72d612e (tree cleanup), and the reviewer self-reported this first-pass process error in the rewritten marker. Standing lesson: machine-checkable criterion failures are absolute; no "intent" reinterpretation. Updated CHANGELOG.md 0.24.0 entry to note live verification; updated CONTEXT.md to record plan completion. Affected repo files: `CHANGELOG.md`, `CONTEXT.md`, `.claude/wiki/changelog.md` (this entry). PASS marker: `.claude/reviewed/255.pass`. Issue #255 closed.

## 2026-08-06 (continued: unit #240 — Milestone 2 release, three-attempt saga with nested-dispatch and spec-gap incidents)
- **Completed unit #240 (Step 10, Milestone 2 release) — lead-programmer + spec-master + task-master + scribe** after THREE reviewer cycles with escalation to debug-spec and nested-dispatch incident. Version bump: 0.24.0 → 0.25.0; mirror regeneration; CHANGELOG.md entry naming F6 and F7 (spec-master ceremony conditional on measured ambiguity; ≤2-unit fast path). Full saga: **Attempt 1** (`e788127`, FAILed opus review) introduced two defects: (1) `.claude/protocol-digest.md` was cherry-picked out of the commit, leaving a stale version stamp; (2) CHANGELOG.md's F6 bullet cited spec risk labels "R-A, R-B, R-D" describing a different spec section, not F6 itself. **Fix-up** (`eb45cd8`) corrected both, but surfaced a NEW defect undetected by first-review: the F6 bullet's opening sentence falsely claimed "Grilling is now optional when scope is already enumerated," a plausible-sounding paraphrase contradicting reality. Unit #238 (commit `6a58dff`) only conditioned three things in `agents/spec-master.md:1383-1392` (dated `Q…→A…` lines, `CHKn` self-check, `to-spec` publication); grilling/interrogation itself remained unconditional. Original acceptance criterion 6 was substring-only (`grep -q 'F6'`), unable to catch plausible fabrication. **Attempt 2 FAILed** on this defect. **2-FAIL cap triggered:** orchestrator dispatched `spec-master` to produce debug spec, and `spec-master` spawned `task-master` directly as a nested background `Agent` call (no assigned name). Orchestrator repeatedly resumed the intermediate `spec-master` for status — three turns of zero-value replies — before correctly requesting the grandchild's `name` and reaching it directly. **Nested-dispatch incident:** user flagged the passive-waiting antipattern; this cascaded into the ad-hoc orchestrator-guard unit (committed separately, already PASSed, see 2026-08-06 entry above). `spec-master`'s debug spec (issue #240 comment) diagnosed the root cause (substring-only criterion 6) and prescribed: replace F6's false sentence verbatim with correct text from spec lines 1383-1392 (identifying the three real conditional elements); add new mechanical criterion 8 with three sub-checks (8a forbids claiming grilling/interrogation became conditional, 8b requires stating interrogation stays unconditional, 8c pins exact sentence via grep -F). **Second spec-gap:** fresh `task-master` dispatch (now routed directly, not nested) found a self-contradiction in debug-spec criterion 8 itself: "unconditional" contains "conditional" substring, and the original regex lacked word boundaries, causing 8b (stating "unconditional") to false-trigger 8a (forbidding "conditional"). `task-master` proved this empirically against a scratch copy — got n=1 where 0 was required — and correctly declined to patch locally, routing spec gap back up. `spec-master` dispatched again to fix ONLY criterion 8: added `\bconditional\b` word boundaries so "unconditional" no longer false-triggers 8a; fixed 8c to check normalized (newline-collapsed) text matching 8a/8b instead of raw multi-line grep -F (which also failed due to spec-mandated sentence wrapping). `spec-master` empirically verified the fix against four fixtures including exact line-wrap case. **Attempt 3** (`4c1530b`) PASSed after substantive reviewer verification: confirmed corrected F6 bullet accurately describes commit `6a58dff`'s actual changes; cross-checked against spec lines 1383-1392 real "Becomes CONDITIONAL" list; confirmed grilling genuinely remains unconditional in live `agents/spec-master.md:35-37`. **Three institutional findings for the record:** (1) Criterion-8 text originally posted to issue #240 tracker (during debug-spec) is stale/broken — first buggy version before word-boundary fix, literally unsatisfiable (grep -F line-orientation + conditional/unconditional substring collision); correct version now in issue #240's task-master comment. (2) Even the FIXED criterion 8(a) has subtle regression: dropped `-i` (case-insensitive) flag during word-boundary fix, vacuous against attempt 1's capital-G "Grilling is now optional..."; didn't affect PASS verdict (reviewer verified substance independently) but should be restored if pattern is reused. **Correct institutional form:** `s=$(sed -n '/F6 — spec-master/,/F7 —/p' CHANGELOG.md | sed '$d' | tr '\n' ' ' | tr -s ' '); n=$(printf '%s' "$s" | grep -incE '(grilling|interrogation) (is|becomes|now)?[^.]*?(optional|\bconditional\b)'); [ "$n" -eq 0 ]; n=$(printf '%s' "$s" | grep -ncE 'interrogation.{0,40}unconditional'); [ "$n" -ge 1 ]; n=$(printf '%s' "$s" | grep -F -c "Grilling/interrogation itself is unchanged and remains unconditional"); [ "$n" -ge 1 ]`. (3) Commits `5df1b8a`/`c6283dc` (separate orchestrator-guard unit) left `.claude/agents/orchestrator.md` and `.claude/persona-config.json` dirty relative to source — expected per that unit's changelog, not a defect. Commit `4c1530b` unaffected (touches only CHANGELOG.md). PASS marker: `.claude/reviewed/240.pass`. Issue #240 closed. **Affected files:** `CHANGELOG.md`, `package.json`, `.claude-plugin/plugin.json`, `.claude/agents/*.md` (9), `.claude/persona-protocol.md`, `.claude/persona-protocol-slim.md`, `.claude/persona-config.json`. Commits: `e788127` (attempt 1, FAIL), `eb45cd8` (fix, hidden defect → FAIL attempt 2), `4c1530b` (attempt 3, PASS).

## 2026-07-15 (continued)
- **Completed Track A (Step A.3) — Vendor the 3 repointed mattpocock skills:** vendored `to-spec`, `to-tickets`, and `code-review` from mattpocock/skills @ SHA e9fcdf95b402d360f90f1db8d776d5dd450f9234 as first-party `skills/` entries (provenance headers added). Each references `/setup-matt-pocock-skills` in upstream body — repointed to antislop's native mechanism (`install-antislop` + `.claude/persona-config.json` `issueTracker` field + retrieval contract) per plan design. No breaking changes to body prose besides the repoints. All 12 mattpocock-dependency skills now on disk (Track A complete): 9 byte-verbatim + 3 repointed. Acceptance: `grep -rniI 'setup-matt-pocock-skills' skills/to-spec skills/to-tickets skills/code-review` returns 0 matches; repoint recorded in each skill's provenance header; `bash tests/validate.sh` passes; `bash scripts/resync-vendored-skills.sh --check` exit 0 (0 drift on the pinned SHA).
- **Completed plan 2026-07-15-vendor-mattpocock-skills (all tracks A–F):** vendored the full 12-skill mattpocock dependency closure (grill-me, grilling, handoff, to-spec, to-tickets, tdd, diagnosing-bugs, improve-codebase-architecture, codebase-design, domain-modeling, implement, code-review) first-party into `skills/` under MIT license (© Matt Pocock), pinned at SHA e9fcdf95b402d360f90f1db8d776d5dd450f9234 (Track A complete: 9 byte-verbatim + 3 with documented repoints of /setup-matt-pocock-skills refs). Deleted the `<MATTPOCOCK:slot>` substitution machinery entirely (MATTPOCOCK_RE, applyMattpocockSubs, deriveMattpocockSubsForFile, hasMattpocockResidue, the substitutions map, --with-mattpocock/--only-mattpocock install paths, TDD-first test rewrite: Tracks B–C complete). Simplified install/adapt flow (mattpocock-selection step removed; issue-tracker capture moved to install-antislop native step: Track D complete). Documented periodic re-sync process (docs/maintenance/resync-vendored-skills.md + scripts/resync-vendored-skills.sh --check: Track E complete). Bumped version to 0.12.0, re-stamped all affected agent files, recorded capability loss (no more <MATTPOCOCK:slot> extension point; add new skills as first-party skills/<name>/ instead) in CHANGELOG.md [0.12.0] and new ADR-0005 (Track F complete). Acceptance: all Tracks landed reviewer-PASSed; plugin.json/package.json version equal at 0.12.0; all 12 skills `[OK]` under resync check; `bash tests/validate.sh` exit 0. ADR-0005 supersedes ADR-0003's slot-wiring language; deps.md and architecture.md updated to reflect final state (mattpocock/skills is one-time pinned source, not runtime dependency). Full plan: docs/plans/2026-07-15-vendor-mattpocock-skills.md. Re-sync runbook: docs/maintenance/resync-vendored-skills.md. Licenses: skills/THIRD-PARTY-NOTICES.md.

## 2026-08-16 (gh405, Dispatch B — scribe, Step 5 of the ceremony-reduction plan)
- **Completed unit gh405 (issue #405, Dispatch B of Step 5 of
  `docs/plans/2026-08-15-ceremony-reduction-solo-operator.md`) — filed the
  ADR covering Steps 2-4, annotated ADR-0018, added four glossary entries.**
  `lead-programmer`'s Dispatch A (version bump, CHANGELOG, mirror
  regeneration) is a separate half of the same unit, not covered here.
  Determined the next free ADR number by listing `docs/adr/` live at
  execution time (highest on disk was `0023`, no concurrent claim found) and
  wrote [ADR 0024](../../docs/adr/0024-ceremony-reduction-solo-operator.md),
  covering Step 2 (milestone audit becomes on-demand), Step 3 (fast path
  ≤2→≤5, `to-spec` publish threshold ≥3→≥6, coupled per Open Question 3),
  and Step 4 (2-FAIL cap asks the human via `AskUserQuestion` instead of
  auto-spawning a debug spec) as one decision, with an in-body **Amends
  ADR-0003** line for the fast-path/publish thresholds and references to
  both ADR-0003 and ADR-0018. Added an inline annotation to
  [ADR 0018](../../docs/adr/0018-human-in-the-loop-review-on-by-default.md)
  recording that this repo now runs the documented `humanReviewMode: "off"`
  opt-out locally and permanently (the solo-operator posture, distinct from
  the earlier, now-closed bootstrap window) — the annotation does not
  reverse ADR-0018's decision; the shipped default stays `critical`. Added
  four new `CONTEXT.md` glossary entries: **on-demand milestone audit**
  (Step 2), **solo-operator posture** (Step 1, this repo's `humanReviewMode:
  "off"` + `dispatchHygiene.mode: "warn"` combination), **parked unit**
  (Step 4 option (c) — no marker written, none deleted, distinguishable only
  by absence of further dispatch), and **operator** (an explicit synonym of
  **human**, since Step 2's shipped trigger literal "only when the operator
  explicitly asks" put that word into persona prose with no matching
  glossary term). Made an additive consistency pass over the existing "FAIL
  routing (post-reviewer)" and "Dispatch hygiene" glossary entries (already
  substantively updated by Steps 4 and 1's own dispatches): linked the
  former's option-(c) mention to the new **parked unit** entry, and added a
  clause to the latter noting this repo's own config runs `warn`. Also
  corrected a staleness gap surfaced in passing: the `humanReviewMode`
  glossary entry stated the bootstrap-window closure returned this repo's
  config to `critical` "the same as any other adapted project" — true as of
  unit #136, but superseded by this plan's Step 1 (the config now runs `off`
  again, permanently); appended a superseding note rather than rewriting the
  historical statement. **Not touched, per this dispatch's explicit
  boundary:** `docs/adr/0003-hivemind-split-spec-master-task-master.md`'s two
  standing `**Superseded by (ADR TBD, Step 5):**` placeholders now have a
  concrete answer (ADR-0024) but resolving them was not in this dispatch's
  affected-files list — flagged here as a loose end for a future pass, not
  fixed. Affected files: `docs/adr/0024-ceremony-reduction-solo-operator.md`
  (new), `docs/adr/0018-human-in-the-loop-review-on-by-default.md`,
  `CONTEXT.md`, `.claude/wiki/changelog.md` (this entry).

  **Superseding note (2026-08-16, gh405 close-out):** the "Not touched"
  statement above is stale. Commit `6c0b7c2`, one commit later in this same
  range, resolved both `docs/adr/0003-hivemind-split-spec-master-task-master.md`
  `**Superseded by (ADR TBD, Step 5):**` placeholders to `Superseded by
  #0024`. The original entry is left as-is (accurate as a log of this
  dispatch's own scope) — this note corrects it as a statement of current
  repo state.

## 2026-08-16 (adhoc units, `docs/plans/2026-08-16-ceremony-reduction-followups.md`)
- **Two adhoc units, dispatched directly from the plan document** (both below
  the ≤5 fast-path threshold — no `task-master`, no `to-tickets`, no tracker
  issue for either):
  - **`adhoc-2026-08-16-cap-paragraph-reconcile` (lead-programmer, Step 1 of
    the plan).** Rewrote `templates/persona-protocol.md`'s "Cap at 2 FAILs
    per unit" paragraph so it describes the human-gated cap and *points at*
    the orchestrator's own 2-FAIL-cap section instead of restating it and
    asserting the removed automatic `spec-master` spawn — the same
    pointer-not-restate convention the `Fourth verdict: escalate-to-human`
    section already documents elsewhere in the same file. The
    Codex/Cursor/prototype ports (`adapters/codex/agents-md-fragment.md`,
    `adapters/cursor/rules/persona-protocol.mdc`,
    `prototype/protocol-mcp/rules/continuing-after-fail.md`) were found
    **already correct** (already in the deferring, non-enumerating form) and
    were deliberately left untouched — recorded here so a future reader does
    not "discover" them as an unfixed gap. Also fixed a stale `<3 units`
    publish-threshold leftover in `agents/spec-master.md:175` (a `≤2`/`≥3`-era
    branch that, left alongside the current `≥6 units` branch, made 3-, 4-,
    and 5-unit specs match neither): Step 3's own criterion AC3.8 ("no `≥3
    units` threshold survives anywhere in `agents/`") had passed **vacuously**
    against this leftover, because the literal on disk was `<3 units`, not
    `≥3 units`. **Reusable lesson:** a "no stale value survives" criterion
    must grep the old literal, not the old concept, or a differently-spelled
    survivor passes the check while still contradicting the current value.
    Regenerated all mirrors (`--force-render`, since the mirror-parity gap
    already FAILed this milestone once as `gh403.fail`), bumped the version,
    and added the `CHANGELOG.md` entry. This unit's own commit is separate
    from this changelog entry's commit; see `git log` for its sha.
  - **`adhoc-2026-08-16-publish-threshold-glossary` (scribe, this entry).**
    Added two new cross-linked `CONTEXT.md` glossary entries, inserted
    immediately after the existing **`to-spec` skill** entry: **fast-path
    threshold** (≤5 dispatchable units — `spec-master` emits the
    nine-element dispatch contract directly, `task-master`/`to-tickets`
    bypassed; explicitly disambiguated from `bin/cli.js --update`'s
    unrelated *version-match fast path*) and **publish threshold** (≥6
    dispatchable units — `spec-master` publishes to the tracker with
    `ready-for-agent`; records `tracker-publish threshold` and
    `publish-threshold` as aliases of the canonical spelling). The two
    entries state and cross-link the OQ-3 coupling invariant from
    [ADR-0024](../../docs/adr/0024-ceremony-reduction-solo-operator.md):
    the two thresholds were raised together by design and must move
    together — a decoupled pair would let a 4-unit spec skip `task-master`
    while still filing a tracker issue nobody slices from. Neither term had
    a glossary entry before this pass (verified live: 100 pre-existing
    `**term**:` entries contained neither spelling). No version bump in this
    unit (that's the sibling unit's job; this unit's own AC2.8 asserts the
    version is unchanged from this unit's perspective). Affected files:
    `CONTEXT.md`, `.claude/wiki/changelog.md` (this entry).
