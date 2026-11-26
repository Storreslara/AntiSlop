# Changelog

## [Unreleased]

- **Small lane wording and cd-failure test (hl-notes).** `agents/orchestrator.md` Lane routing reads "small (1 to 4 files)", pinned in `tests/unit-size.test.sh`, which also gains `(hl-cd)`: `bin/unit-size.sh` exits 2 with no lane line when it cannot cd to the repository top.
- **Lane wording gaps (hl-gaps).** The `bin/unit-size.sh` header also names the cd-failure exit 2, and spec-master's small-lane sentence reads "1 to 4 files, no sensitive path" (an empty entry list is `full`); S4 in `tests/spec-waves-prose.test.sh` pins it.
- **Lane wording follow-ups (hl-followups).** The `bin/unit-size.sh` header lists every exit-2 case, spec-master's small-lane sentence names the four conditions (pinned as S4 in `tests/spec-waves-prose.test.sh`), and the `tests/wave-proof.test.sh` header names the wp and hl-w checks it runs.
- **spec-master plans for waves by default (hl-spec-waves).** The "Plan waves" bullet tells spec-master to give each unit files no other unit lists, send release files and shared files to the join unit, fix a `write-overlap`, `test-read` or `release-file` fail by moving or splitting, name an order dependency only for read-after-write, and size units to the small lane; `tests/spec-waves-prose.test.sh` pins the five sentences in both copies.
- **A lane lift names its reason (hl-lift).** `bin/unit-size.sh --at-least` needs `--because check-fail|check-escalate|no-check|pending-flag|join-conflict|owner` (anything else exits 2 and writes nothing) and a lifted lane line ends ` because=<reason>`; the orchestrator's lane routing and wave dispatch carry the rule, with rationale N22.
- **Small units form a wave (hl-wave-small).** `bin/wave-proof.sh` no longer fails a wave for `lane` (it no longer calls `unit-size.sh`) and treats `*/CHANGELOG.md` and `*/.claude-plugin/plugin.json` as release files; `tests/wave-proof.test.sh` checks both and that `unit-bookkeeping.sh check` works from a worktree.
- **context-guard plugin skeleton (cg-scaffold).** `context-guard/` holds the manifest (`warnAtPercent` 70, `autoAtPercent` 80), `hooks/hooks.json` (one module, one SessionStart `clear` hook), stub `register.tsx` and `consume-handoff.sh`, README, CHANGELOG and a scaffold test; `tests/validate.sh` runs `claude plugin validate` and `claude plugin test` on it, or prints SKIP without a `claude` binary.
- **Handoff hook failure-path tests (v2-hook-tests).** `tests/session-start-handoff.test.sh` runs the hook named by `SESSION_START_HOOK` (default `hooks/scripts/session-start.sh`) and adds checks that a failing `mktemp`, a failing `mv` (PATH shims), an empty `next.md` and an unreadable `.claude/handoff` dir each load nothing and exit 0.
- **Status line tests (v2-statusline-tests).** `tests/statusline.test.sh` runs every status line as `bash "${STATUSLINE:-bin/statusline.sh}"`, drops the broken `other session no bar` check, and adds checks for spec-only-for-pointer-session, no spec without a pointer, the handoff hint (green, yellow, red, ctx n/a, default, configured, empty and non-string key), one line with spec and hint, and worst-case width <= 80.
- **Handoff archive names and header (v2-handoff-fixes).** `hooks/scripts/session-start.sh` Job 9 archives `next.md` as `consumed/<UTC %Y%m%dT%H%M%SZ>-<6 random chars>.md` (made with `mktemp`, then `mv -f`), so two clears in one second keep both; the header comment no longer says "Four jobs". `tests/session-start-handoff.test.sh` gains a same-second case.
- **One-line status line (v2-oneline).** `bin/statusline.sh` (and `.claude/bin/statusline.sh`) prints one line: `<name> <10-cell bar> <pct>%` (name cut at the first ` (`), then ` | <slug> <5-cell blue bar> N/M` when a spec is active (slug without its date, 12 chars), then ` | <key> handoff` while the context bar is yellow or red; `<key>` is `.statusline.handoffKey` (default `ctrl+x h`; empty or non-string shows no hint). `tests/statusline.test.sh` reads the spec bar from line 1.
- **Handoff injection on /clear (ms-handoff-inject).** `hooks/scripts/session-start.sh` Job 9: on `source == clear` it moves `.claude/handoff/next.md` to `.claude/handoff/consumed/<UTC %Y%m%dT%H%M%SZ>.md` and adds its content to `additionalContext` after `session handoff:`; a failed move loads nothing (never twice) and the hook still exits 0; other sources leave the file alone. `.claude/handoff/` is gitignored; `tests/session-start-handoff.test.sh` is registered in `tests/validate.sh`.
- **Handoff-clear command (ms-handoff-cmd).** `commands/handoff-clear.md` (`/antislop:handoff-clear`, `disable-model-invocation: true`) has the main model write `.claude/handoff/next.md` with `## Work completed`, `## Open items`, `## Blockers and bugs` and `## Next step`, then tell the human to type `/clear` themselves, since no hook, command or skill can run it. `tests/handoff-clear-command.test.sh` is registered in `tests/validate.sh`.
- **Status line install (ms-install).** `templates/settings-fragment.json` gains `statusLine` (runs `.claude/bin/statusline.sh` from the project root); `--update` adds it only when the project's `.claude/settings.json` has no `statusLine`, never changing an existing one, and prints one line when it does. `tests/cli-settings-backfill.test.js` gains two statusLine checks and is now wired into `tests/validate.sh`.
- **Spec bar on the status line (ms-specbar).** `hooks/scripts/active-spec.sh` (PreToolUse `Agent`, never blocks) writes the gitignored `.claude/active-spec` (`session=<id> plan=<dir> unit=<id>`) when a dispatch's first non-blank line is `Unit: <id>` (`-fix<N>` stripped) and exactly one `docs/plans/*/contracts/<id>.md` exists; `bin/statusline.sh` line 2 prints `spec <plan> <blue bar> N/M` only for that session, M = contracts minus fix contracts, N = those ids named as whole tokens in a commit subject or body, skipping commits that touch only `docs/plans/`, cached by HEAD sha in the gitignored `.claude/.spec-bar-cache`. `tests/statusline.test.sh` covers it; registered in the trust model and the ledger gates list (ms-specbar-fix1).
- **Context bar on the status line (ms-ctxbar).** `bin/statusline.sh` (shipped as `.claude/bin/statusline.sh`, in `BIN_HELPER_FILES`) prints line 1 `<model> <10-cell bar> <pct>%` coloured green, yellow or red from the model's yellow token threshold (haiku 100K, sonnet 200K, opus 250K, fable 300K, else 200K) capped at red, which starts at 80% of the window; `persona-config.json` `.statusline` (`yellowAtTokens`, `redAtPercent`) overrides them; null usage prints `ctx n/a` uncoloured and it always exits 0. `tests/statusline.test.sh` is registered in `tests/validate.sh`.
- **Wave proof test-read narrowed (sp-proofbreadth).** `bin/wave-proof.sh` counts only tracked `tests/**/*.test.{sh,js}` outside `fixtures/` as tests; a test names a path by a whole path component (not a substring), only for paths one unit alone writes; entries drop a leading `./` and trailing `/`, and a directory overlapping a file or directory in it is a `write-overlap` on the shorter; backticks in `## Depends on` bullets are dropped; `test-read` checks both units' named-or-written tests in both directions, leaving a file both write to `write-overlap`; a failed `git ls-files` ends `proof: unmeasurable no test list`; a token that is exactly `/p` names p, and a token containing `/d/` names directory d. `tests/wave-proof.test.sh` gains (wp-10) to (wp-17).
- **Wave docs and ADR 0048 (sp-docs).** `CONTEXT.md` gains wave, swarm, wave plan, wave proof, wave baseline, join step, release file and append-only registry, a dated `outside a wave` line in the unit-exclusivity axis, and a note that dispatch checkpoint's "wave end" is task-master's historical turn boundary. `docs/adr/0048-wave-dispatch-with-per-unit-review.md` records why worktree writers reset to the wave baseline, why path gates cannot see worktree writes, and the plumbing-only join; ADR-0044 and ADR-0037 each get a dated pointer line. Docs only.
- **Orchestrator wave dispatch (sp-wave).** `agents/orchestrator.md` gains `## Wave dispatch`: re-run the proof, one approval, `Wave baseline: <sha>`, per-unit worktree writers that reset to the start and run criteria through `review-precheck.sh --criterion`, per-unit review, then the join, a separate fast-forward, worktree removal, regeneration by the join unit's writer and one scribe. `templates/persona-protocol.md` gains a wave paragraph in "Review ownership" and reads `Only one unit is ever mid-review outside a wave`; rendered copies regenerated.
- **Wave join script (sp-join).** `bin/wave-join.sh <id> <baseline> <contract>:<branch>...` (shipped as `.claude/bin/wave-join.sh`, in `BIN_HELPER_FILES`) is plumbing only: it writes temp files, objects, one new ref `refs/heads/wave/<id>` and that ref's reflog, and never the work tree, the index, a worktree or another ref; every call from `read-tree` to `update-ref` runs with `GIT_DIR` set, `GIT_INDEX_FILE` a temp index and `GIT_WORK_TREE` an empty scratch dir under its temp dir that is also the cwd, so a conflicting `apply --3way` writes only there (a user-configured merge driver, which `apply --3way` runs, is not contained). It unsets every `GIT_*` variable but the author and committer ones and runs git with hooks off (`core.hooksPath=/dev/null`), `core.ignorecase=false`, `apply.whitespace=nowarn`, `core.splitIndex=false` and `core.fsmonitor=false`. It first checks every unit for base, scope against the baseline's contract and the two protected sources (`diff-tree --no-renames`, `refs/heads/<branch>`), creating nothing on any `join: base|scope|protected` line (exit 1); then, in a temporary index read from HEAD, applies each branch's diff with `apply --3way --cached --exclude='.claude/*'`, stops at the first `join: conflict <unit> <path>` (exit 1), refuses a result path it did not check, and commits one `chore(wave-join): <branch> (<unit>)` per unit with `commit-tree`; `update-ref` creates the ref only if absent. On success it prints `join: merged`, `join: ref wave/<id> <sha>`, `join: regen needed`, `join: worktree <unit> <path> <branch>` and `join: done`; the orchestrator fast-forwards, removes worktrees and regenerates as separate steps. Bad input, an existing ref, a missing identity or a failed ref update end `join: unmeasurable <reason>` (exit 2). `tests/wave-join.test.sh` (wj-1) to (wj-17), registered in `tests/validate.sh`, checks after every run that the index bytes, other refs, worktree list, the type, name and link target of every work-tree path and the bytes of every work-tree file are unchanged; (wj-16) covers an add/add conflict of a file and of a symlink, (wj-17) a path HEAD added after the baseline that the user deleted and the branch adds again, which stays deleted.
- **Spec-master plans waves (sp-specwaves).** `agents/spec-master.md` gains a `**Plan waves**` bullet: a plan of 2 or more units gets a `## Waves` section of at most 3 units per line, contracts state ordering under `## Depends on`, each wave of 2 or more is run through `bash .claude/bin/wave-proof.sh` and its verdict pasted, and the wave plan is a proposal the owner approves before any fan-out.
- **Wave proof script (sp-proof).** `bin/wave-proof.sh [--join-owns <path>]... <contract>...` (shipped as `.claude/bin/wave-proof.sh`, in `BIN_HELPER_FILES`) reads each contract's `## Affected files` and `## Depends on` and prints `proof: fail width|gating-off|lane|release-file|write-overlap|registry|test-read|order` lines, or `proof: pass units=<ids>`, on stdout (exit 0, 1, or 2 for `proof: unmeasurable <reason>`); read-only, temp files under `mktemp -d`. `tests/wave-proof.test.sh` (wp-1) to (wp-9) is registered in `tests/validate.sh`.
- **Writer stamp per unit (sp-stamp).** `dispatch-hygiene.sh` also touches `reviewed/.writer-dispatch-stamp.<unit>` on an allowed gated dispatch whose first non-blank line is `Unit: <id>`, in the same EXIT trap; `stop-gate-core.sh` checks only `reviewed/<writer_unit>.{pass,fail,blocked}` against that stamp when the writer's unit and its stamp exist, and the global check otherwise. `tests/swarm-stamp.test.sh` pins it.
- **Route gate blocks only the same unit (sp-route).** `reviewer-route-gate.sh` sets `dispatch_unit` from the dispatch's first non-blank `Unit: <id>` line and `reviewer-route-gate-core.sh` reads it: a gated dispatch is refused only while a flag ends ` unit=<id>` for that unit or carries none, and a reviewer dispatch marks `review-dispatched:` only on its unit's and unit-less flags; no `Unit:` line behaves as before. `bin/unit-bookkeeping.sh flag <defer|skip> --unit <id> <reason>` rewrites only that unit's flags. `tests/swarm-route.test.sh` pins it.
- **Pending-review flag names its unit (sp-flags).** `stop-gate.sh` reads the writer's unit from its `dispatch-lane.log` record and a reviewer's from the new `reviewed/review-dispatch.log`, which `reviewer-route-gate.sh` appends to on an allowed reviewer dispatch whose first line is `Unit: <id>`; the flag line ends ` unit=<id>`, and a reviewer stop with a known unit deletes only that unit's flags and unit-less ones, every flag otherwise. `tests/swarm-flags.test.sh` pins it.
- **Worktree spike result recorded (sp-record).** `docs/plans/swarm-parallel/spike-result.md` holds the U0b measurements: the pending-review flag lands in the main clone, the scope gate logs nothing for the worktree agent, and the dispatch baseline is not an ancestor of the worktree HEAD, so `verdict: revise`. Docs only.
- **Overwrite note resolves legacy tokens (cc-overwrite).** The `--overwrite` dropped-persona note in `bin/cli.js` compares the new selection against the prior `personaSelection` after `migrateLegacyPersonaTokens` (no deprecation log), so a prior `planner` or `repo-historian` now notes the dropped `spec-master` or `scribe`; the note is the only change. Pins `(cfo-3)` and `(cfo-4)` in `tests/cli-backfill.test.js`.
- **Precheck pins for US bytes, bare criteria and long runs (cc-precheck).** `tests/review-precheck.test.sh` (cpd-1) to (cpd-3) pin that a spec holding a `\037` fails closed, that a criterion with no `exit:` or `stdout:` line prints `want=none`, and that a long run with neither line is deferred; `bin/review-precheck.sh` gains a comment on the `then` regex and tabs. No behaviour change.
- **Ledger session-start test checks every exit status (cc-session).** `(cfs-2)` in `tests/improvement-ledger.test.sh` requires exit 0 from both hook runs, and `(cfs-4)` prints `SKIP (cfs-4) ...` instead of an `OK` line when run as root. Test-only.
- **Overwrite reports a dropped persona (cf-overwrite).** `bin/cli.js --overwrite` over an existing install prints `Note: <p> is no longer selected; left .claude/agents/<p>.md on disk (delete it to remove the persona).` for each optional persona or `researcher` that was in the prior `personaSelection`, is dropped by the new selection and still has its agent file; it deletes nothing. Pins `(cfo-1)` and `(cfo-2)` in `tests/cli-backfill.test.js`.
- **Precheck keeps empty criterion fields (cf-precheck).** `bin/review-precheck.sh` `crit_items` joins its five fields with the unit separator `\037` and both readers and the `--criterion` awk split on it, so a criterion with no `stdout:` line is deferred as a long run and one with no `exit:` line reports `want=none`; `tests/review-precheck.test.sh` (cpc-1), (cpc-2) pin it.
- **Plan size cap covers undated folders (cf-plancap).** `tests/plan-size-cap.test.sh` dates a contract in an undated plan folder by the commit that first added it and checks the 3072-byte cap from 2026-10-31 (or when no such commit exists); self-tests (f), (g), (h) pin it.
- **Quiet session-start ledger and watermark access (cf-session).** `hooks/scripts/session-start.sh` silences the shell error when the microworld audit log, its watermark or `.version-seen` cannot be opened, and Job 8 strips whitespace from the version for the compare, the message and the write. The `cfs_run` test helper now returns the hook's exit status, not jq's.
- **Stricter ledger CLI (cf-ledger).** `improvement-ledger.js` usage shows `[--classes <csv>]`; `advisory` exits 2 with `<flag> needs a value` when `--classes` or `--tier` is followed by another `--` flag; `digest --max-bytes` below the header exits 2 with empty stdout; `decide --reason` holding a newline or CR exits 2 and leaves the ledger unchanged. The `(ilp-n)` cases each get their own ledger directory and the session-start helper `ssh` is renamed `ss_run`.
- **Reviewer skips advisory call on INSUFFICIENT-CONTEXT (cf-reviewer).** `agents/reviewer.md`'s review-gating `off` bullet now says to skip the `improvement-ledger.js advisory` call for an INSUFFICIENT-CONTEXT verdict, since `advisory` takes only PASS or FAIL.
- **Improvement ledger docs (il-docs).** `improvement-ledger.js --help` prints one `subcommands:` line derived from the dispatch table; `docs/self-improvement-loops.md` gains `## Loop C` and a rename note in Loop A; README `## Docs` names `/antislop:improvement-review`.
- **Session-start rescore prompt (il-rescore-prompt).** `hooks/scripts/session-start.sh` adds one `improvement-ledger: plugin version changed <seen> -> <version>; run /antislop:improvement-review to rescore and draft proposals` line when `.claude/improvement-ledger/.version-seen` (absent reads `none`) differs from the config's `pluginVersion`, then records the version; it never creates the ledger directory and ignores read or write failures. Pins `(il-27)` and `(il-28)` in `tests/improvement-ledger.test.sh`.
- **Proposal-only optimizer persona (il-optimizer).** `agents/improvement-optimizer.md` has `tools: Read, Grep, Glob` and no `memory:` field, so it can draft proposals as text but never edit, run or apply anything; `commands/improvement-review.md` runs `collect`, `rescore` and `digest`, spawns the persona if installed, records each diff with `propose`, then `decide`. `improvement-ledger.js digest [--max-bytes <n>]` (default 8000) prints totals then attempts newest first and ends a cut with `truncated: <k> attempts`. The persona is slim-tier and opt-in: a new `OPT_IN_PERSONAS` list makes `--yes` skip it and the interactive prompt default to no, while `--personas=improvement-optimizer` and `--update` still install it. Pins `(il-25)` and `(il-26)` in `tests/improvement-ledger.test.sh`.
- **Rescore applied attempts (il-rescore).** `improvement-ledger.js rescore [--project <dir>]` marks an `approved` attempt `applied` when `git apply --check -R` accepts its saved patch (never applies one), then scores each `applied` attempt from the last `signals.jsonl` line: baseline is the last `window` units before `applied_ts`, after is the first `window` units at or after it, and the verdict is `worked`, `worse`, `no_change` (under a 10% move) or `inconclusive` (fewer than `window` units). A held-out attempt is `worse` when `escaped_rate` rose or `heldout_replay` is `fail`. Pins `(il-22)` to `(il-24)` in `tests/improvement-ledger.test.sh`.
- **Propose, decide and held-out replay (il-propose).** `improvement-ledger.js propose <problem-id> --patch <f> --predict <metric>:<up|down>[:<window>]` checks the patch with `git apply --check` only (nothing is ever applied), classifies each target against the tighten-only, open and closed lists, records `heldout_required` for held-out paths and copies the patch to `proposals/<id>.patch`; `decide <attempt-id> approve|reject|amend` (reason up to 200 bytes) and `heldout <attempt-id> --replay pass|fail` record the owner's call. Schema gains `improvementLedger.openSurfaces`. Pins `(il-16)` to `(il-21)` in `tests/improvement-ledger.test.sh`.
- **Opt-in ledger export (il-export).** `improvement-ledger.js export [--project <dir>]` rewrites `$HOME/.claude/antislop-improvement-ledger/<project-id>.jsonl` (first 12 hex of sha256 of the project's realpath) from `signals.jsonl`, whitelisted to timestamps, counts, class labels, tier, `escaped` and `source`; it prints `export: off` unless `.improvementLedger.export` is `true` in `persona-config.json`, and `export: no signals` without a ledger. Schema gains `improvementLedger.export`. Pins `(il-13)` to `(il-15)` in `tests/improvement-ledger.test.sh`.
- **Collect reads advisory outcomes (il-collectadv).** `improvement-ledger.js collect` also reads `advisory-outcomes.jsonl` (`ts`, `unit`, `verdict`, `classes`, `tier` only): an id with a `.pass` or `.fail` marker keeps its marker row, every other id gets one advisory row marked `source: "advisory"`, and every row carries `escaped` (null without git history). Totals count advisory rows; `overturned` stays marker-only. Pins `(ila-1)` to `(ila-4)` in `tests/improvement-ledger.test.sh`.
- **Advisory records a PASS (il-advpass).** `improvement-ledger.js advisory <task-id> PASS` takes no `--classes` (omitted, `''` or `none` records `[]`; any label exits 2); FAIL still needs one or more `CLASSES` labels, and `--tier` stays required. The reviewer's review-gating-off bullet runs it once the verdict is decided and before it returns it. Pins `(ilp-1)` to `(ilp-4)` in `tests/improvement-ledger.test.sh`.
- **Advisory outcome records (il-advisory).** `bin/improvement-ledger.js advisory <task-id> PASS|FAIL --classes <csv> --tier <t>` appends one labels-only line to `advisory-outcomes.jsonl` under review gating `off` and is a no-op otherwise; it writes no marker. The reviewer's review-gating-off bullet runs it after the verdict and ADR-0038 gains a dated amendment. Pins `(il-11)` and `(il-12)` in `tests/improvement-ledger.test.sh`.
- **Ledger hardening (il-harden).** `bin/improvement-ledger.js` validation reports null problems, non-array `attempts` and null attempts instead of throwing; aliases live in a null-prototype map; every ledger load validates; all commands resolve from `--project`, else the git toplevel, else the cwd; `caught` counts only `denied`/`grant-denied hook=<gate>` lines (`task-gate.sh` and `microworld-rerun.sh` are unmeasured, `null`); `collect` without git history writes `escaped_defects: null`. Pins `(ilh-1)` to `(ilh-6)` in `tests/improvement-ledger.test.sh`.
- **Gate ledger (il-gates).** `bin/improvement-ledger.js gates [--json] [--project <dir>]` lists each registered hook script with rationale, should-catch, `caught` (null when the gate has no log) and false positives; `gate-fp <gate> <ref> --reason "<text>"` appends to `gate-fp.jsonl`. Pins `(il-8)` to `(il-10)` in `tests/improvement-ledger.test.sh`.
- **Signal collection (il-collect).** `bin/improvement-ledger.js collect [--project <dir>]` appends one counts-and-class-labels line (totals, per-unit rows, escaped defects) to `.claude/improvement-ledger/signals.jsonl`, never block text. Pins `(il-5)` to `(il-7)` in `tests/improvement-ledger.test.sh`.
- **Improvement ledger and shared outcome classes (il-ledger).** `bin/outcome-classes.js` now holds `CLASSES`, `readMarkers` and `failClasses` for `scripts/unit-outcomes.js` (output unchanged); `bin/improvement-ledger.js` adds `init`, `validate` and `open-problem`, both ship through `BIN_HELPER_FILES`, and `.claude/improvement-ledger/` is gitignored. Pins `(il-1)` to `(il-4)` in `tests/improvement-ledger.test.sh`.
- **Fresh installs ship review gating off (gate-default-off).** `bin/cli.js` writes `reviewGating: { mode: "off" }` into the fresh-install skeleton only; `--update` and `--overwrite` never add the key, and the reader rule is unchanged (absent or junk means `enforce`), so existing installs stay on `enforce`. `/install-antislop` now always writes the key and lists `off` first; ADR-0038 amended, trust-model row 13 now points at `bin/harness-integrity.sh`.
- **Low-risk path class in the reviewer tier (tier-path-rule).** `hooks/scripts/reviewer-tier.sh` prints `sonnet` at any size when every changed file is docs, fixtures or tests (`LOW_RISK_PATHS` in `hooks/scripts/lib/sensitive-paths.sh`); a FAIL record, a sensitive path and every unmeasurable input still print `opus`, and a mixed diff keeps the size rule.
- **`--arms` option for the A/B runner (ab-arms).** `eval/abtest/run-matrix.sh --arms A|B|A,B` runs only the listed arms (default `A,B`, unchanged); runs of an unlisted arm are not planned, started or counted, and any other value exits 2.
- **abtest-checks date assertion (ci-datefix).** `tests/abtest-checks.test.sh` accepts both `Z` and `+00:00` spellings of the fixed baseline commit date, which newer git prints as `Z`.

## [0.35.0] - 2026-11-03

- **Release 0.35.0: residuals (plan 2026-11-03-residuals, rs-release).** Closes the residuals left by lean pipeline 2: a signal no longer moves the writer-dispatch stamp, stop-gate wording and comments are corrected, a submodule escalates the small lane, `roast-work`-only transcripts attribute to the reviewer, the reviewer gating header gains `Mode: advisory`, and the ADRs, wiki and glossaries record the closures.

- **A signal never moves the writer-dispatch stamp (rs-stamp).** `dispatch-hygiene.sh` traps TERM, INT and HUP to clear the stamp-due flag and exit 143, 130 and 129, so the EXIT trap cannot touch `.writer-dispatch-stamp` after a signal. Pins `(rs-s1)` to `(rs-s3)` in `tests/dispatch-hygiene.test.sh`.
- **Corelib comments and stop-gate message (rs-corelib).** `stop-gate-core.sh` says the stamp is touched at each allowed gated dispatch; the no-script wrong-namespace message tells the user to add a first line `defer:` or `skip:` to a flag; `state_replace_pending_review` documents its umask fallback. Pins `(l2-g2)` moved, `(rs-r1)` added in `tests/reviewer-route-gate-caller.test.sh`.
- **A submodule escalates the small lane (rs-check).** `unit-bookkeeping.sh check` escalates with `reason=submodule` when `git ls-files -s` fails or lists a mode-160000 entry, so a submodule repo keeps the review. Pin `(rs-k1)` in `tests/unit-bookkeeping.test.sh`.
- **Reviewer attribution by `roast-work` alone (rs-tokens).** `agg.py`, `agg2.py` and `cache.py` map a transcript whose only skill is `antislop:roast-work` to `reviewer`, since the reviewer preloads only that skill since l2-slim; the old pair stays. Pins `(rs-t1)` to `(rs-t3)` in `tests/token-usage.test.sh`, fixture `tests/fixtures/token-usage-roast/`.
- **Reviewer gating header and `Mode: advisory` (rs-prose).** The reviewer rereads the key when the header says `off`, treats a `Mode: advisory` dispatch as advisory, and `spec-master.md` points its example at `appendix.md`; `persona-prose-pins` pins the phrases in both reviewer copies.
- **Residual closures recorded in the ADRs, wiki and glossaries (rs-docs).** ADR-0045 and ADR-0046 mark each closed residual with its unit and record the four accepted D2 items; ADR-0046 wording is corrected, the wiki says the human-decision gate is a registered stub, line cites follow the code, and the **advisory dispatch** and **advisory review-join stamp** entries say no hook reads or writes them.
- **Advisory dispatch glossary entry matches the hooks (rs-gloss).** `docs/harness-glossary.md` no longer says the route gate logs `advisory-dispatch=` or skips the join stamp; `Mode: advisory` is prose the reviewer reads.

## [0.34.0] - 2026-11-02

- **Release 0.34.0: lean pipeline 2 (plan 2026-11-02-lean-pipeline-2, l2-release).** Trims the reviewer and lead-programmer protocol, gives the review header gating and repo size, hardens the stop and scope gates, and finishes retiring the `.escalated` wording; the entries below are the units.

- **Marker-write test uses task-gate's `marker_valid`; escalation-retired check (d) reads the whole list (l2-tests).** `tests/marker-write.test.sh` checks both PASS markers with the real `marker_valid` and keeps the local check for FAIL and BLOCKED; `tests/escalation-retired.test.sh` check (d) reads `BIN_HELPER_FILES` with an awk range that spans a multi-line list; the 0.32.0 lp-bashscan entry now counts case 25 in both comment sections.
- **Standing `.escalated` refusal says escalation is retired (l2-retired).** `reviewed-path-gate.sh` now tells the reader the marker predates 0.32.0 (ADR-0044) and that a human deletes it at their own terminal, with no mention of the DECISION channel; which paths and actors it blocks is unchanged. `docs/trust-model.md` row 20 now describes `human-decision-gate.sh` as a stub kept registered only for A/B harness parity. Pin `(l2-r1)` in `tests/reviewed-path-gate.test.sh`.
- **Affected files tokens may carry a line suffix or one brace group (l2-scope).** `us_entries` in `unit-scope.sh` strips one trailing `:NN` or `:NN-NN` and expands one flat `{a,b}` group into one entry per member; nested, single-member and empty-member groups stay literal, so they match nothing (`scope: out`). `review-precheck.sh`, `unit-size.sh` and `writer-scope-gate.sh` gain this through the library. Pins `(l2-sc1)` to `(l2-sc3)` in `tests/review-precheck.test.sh`.
- **`check` escalates `..` contract paths and index flags (l2-ckhard).** `unit-bookkeeping.sh check` escalates `criteria-mismatch` before reading a `--contract` path with a `..` segment (`x..md` is not one), and right after the clean-tree rule escalates `index-flags` when `git ls-files -v` fails or tags any file lowercase or `S` (assume-unchanged, skip-worktree). Pins `(l2-k1)` to `(l2-k3)` in `tests/unit-bookkeeping.test.sh`.
- **Writer-dispatch stamp moves only on an allowed dispatch (l2-sg2).** In `dispatch-hygiene.sh` the `gatedAgents` match now only sets `sg_stamp_due=1`; an `EXIT` trap touches `.claude/reviewed/.writer-dispatch-stamp` only when the hook exits 0 (mode off, override, replay, warn, no check fired) and keeps the exit status. A blocked dispatch or a crash leaves the stamp, so a `.pass` forged before a blocked dispatch still trips the stop gate's marker check. Tests `(l2-d1)` to `(l2-d5)`.
- **Stop gate checks forged markers before the WIP sentinel and replaces the flag (l2-sg1).** On a gated writer's stop, `stop-gate-core.sh` runs the marker check first; when a `.pass`, `.fail` or `.blocked` is newer than the writer-dispatch stamp, a WIP sentinel is deleted and logged `wip-ignored d6-trip agent=<id>` to `wip-audit.log` instead of being honoured, and the flag is written and the stop blocks. The flag is now written by `state_replace_pending_review` (`state-access.sh`): a temp file, `chmod 644`, `mv -f`, so a pre-made file or symlink at the flag path is replaced, never kept or followed; a directory there skips the `mv`, then remove-and-create under `set -C`, and if nothing can be written the stop blocks naming the path. `state_write_pending_review` and its C3 test stay.
- **Codex and cursor stop gates ignore an inherited `writer_lane` (l2-ports).** Both port entries set `writer_lane=""` before sourcing the core, so `writer_lane=small` in the environment no longer suppresses the pending-review flag; the dead `prompt=` line is dropped from both `reviewer-route-gate.sh` ports. Pin `(l2-p1)` in `tests/adapter-stop-gate-parity.test.sh`.
- **Gate message and flag mode (l2-gatemsg).** The unrecognized-namespace reviewer stop points to `unit-bookkeeping.sh flag defer|skip` when that script exists, and keeps the old text when it does not; the reviewer-route core runs `chmod 644` on the temp file before `mv`, so a marked flag keeps mode 644 instead of mktemp's 600. Pins `(l2-g1)` to `(l2-g6)` in `tests/stop-gate.test.sh` and `tests/reviewer-route-gate-caller.test.sh`.
- **Dispatch hygiene no longer warns on prompt size (l2-h4).** The advisory H4 size warning and its `warned=H4-size` log line are removed from `dispatch-hygiene.sh`; H4's field check and H1's `maxPromptBytes` stay. The protocol's "A contract is at most 3072 bytes" remains a spec-master rule. `tests/dispatch-hygiene.test.sh` T49c now asserts silence.
- **A/B rows score a denial-only stall as complete (l2-abfix).** `make-row.py` sets `complete` when an otherwise clean run (subtype `success`, no `is_error`, exit code 0) has a `stalled-human` summary with `permission_denials` > 0, `ask_user_attempts` and `escalated_markers` both 0 and every required check passed; a missing key never qualifies. `CONTEXT.md` joins the e03 and e05 allowed paths; README and tests `(l2-a1)` to `(l2-a7)` follow.
- **Reviewer drops the 1h cache TTL (l2-ttl).** `cacheTtl: 1h` removed from `agents/reviewer.md`: dropping it saves about $6.0 net over 25 runs ($10.1 gross less $4.1 for 14 lost cross-run cache hits; about 4.7% of Arm B); the 5m default applies. `tests/validate.sh` now asserts the field is absent.
- **Reviewer and lead-programmer carry only the protocol sections they need (l2-slim).** The lead-programmer drops Structural questions and Continuing after a FAIL; the reviewer drops Teammate Write/Edit fallback and Pending-review flag, and its gate bullet now says rewording a command to dodge a scan is a bypass. The reviewer preloads only `antislop:roast-work` and invokes `antislop:ubiquitous-language` on demand. Deployed bytes: lead-programmer 29,325 to 24,917, reviewer 45,770 to 42,940.
- **Review header states gating and constitution; `repo` sizes the repo (l2-bkhdr).** `unit-bookkeeping.sh review` prints `Review gating: off|enforce` and `Constitution: present|absent` after `Reviewer model:`; new `repo` subcommand prints `repo: small|large files=<n> lines=<n>` for tracked files outside `.claude` and `docs/plans`.
- **Pre-review can append the blast radius (l2-prebr).** `review-precheck.sh --blast-radius` appends the output of `blast-radius.sh` as `br `-prefixed lines after the packet, or the single line `br blast-radius: unavailable` when that script is missing or fails; without the flag the packet is unchanged, and the flag with `--criterion` is a usage error.
- **Reviewer and protocol wording follows the header (l2-revprose).** The reviewer runs the precheck with `--blast-radius`, reads the header's `Review gating:` and `Constitution:` lines first and checks for itself when a line is absent; the protocol says `flag defer` keeps the rest of the flag and a pending-review flag sends a small-lane unit to the reviewer. New pins `(l2-v1)` to `(l2-v9)` in `tests/blast-radius.test.sh`.
- **Small repos skip the explorer (l2-orch).** In the medium lane the orchestrator skips the explorer when `unit-bookkeeping.sh repo` prints `repo: small`; anything unmeasured stays `large`. Two redundant sentences cut to stay under the byte cap; rationale N21 and pin `(l2-o1)` added.
- **Lean pipeline 2 glossary, ADR and wiki record (l2-scribe).** Glossary entries, ADR-0046, the wiki changelog and retired-name notes for lean pipeline 2 (commit d87cbc5d).

## [0.33.0] - 2026-11-01

- **Reviewer by lane (ADR-0045).** Small-lane units skip the reviewer and are checked by `unit-bookkeeping.sh check`; medium and full units keep it, with a flag channel, lane records and routing gates as listed below.

- **Prose for the flag channel and the small-lane gaps (rv-flagprose).** `agents/orchestrator.md` says a reviewer dispatch marks open flags `review-dispatched:` and any other defer or skip is `bash .claude/bin/unit-bookkeeping.sh flag defer|skip <reason>`; step (2) of review routing names `check` for a small unit; a pending-review flag left by the writer's stop moves a small unit to medium so it gets the reviewer. The protocol escape-hatch paragraph and the digest line name `unit-bookkeeping.sh flag`. Byte cuts: two parenthetical and one clause removed, three sentences moved to `docs/orchestrator-rationale.md` (N4, N19, N20); the "provided it is unchanged" sentence stays in the orchestrator because `tests/writer-tier-consistency.test.js` pins it. Pins `(rv-p1)`-`(rv-p5)` in `tests/stop-gate.test.sh`.
- **A reviewer dispatch marks the open flags (rv-routemark).** When `reviewer-route-gate-core.sh` allows a dispatch of this project's reviewer (the target passes `persona_matches_grant ... reviewer`, the `name:` check passed, `reviewGating.mode` is not `off`), it rewrites every `.pending-review.*` whose first line starts with none of `defer: `, `skip: ` or `review-dispatched: ` so that its first line is `review-dispatched: <UTC ts>` with the old content below, and logs `<ts> review-dispatched flags=<n>` when n ≥ 1. The main Stop then passes while the reviewer runs; the next gated dispatch is still blocked. A foreign-namespace reviewer, whose stop clears no flag, marks none. Pins `(rv-r1)`-`(rv-r5)` in `tests/reviewer-route-gate-caller.test.sh`.
- **Small-lane units skip the reviewer (rv-prose).** In subagent-orchestrator mode the orchestrator runs `bash .claude/bin/unit-bookkeeping.sh check <task-id> <baseline>` (plus `--contract <file>` when a contract exists) on a small unit instead of the reviewer and reports `unchecked-by-reviewer (small lane): precheck PASS`; a `fail`, an `escalate` or no `check:` line moves the unit to medium with `unit-size.sh <task-id> --at-least medium --contract <file>`, and the next writer is a fresh `Agent` dispatch. "Every unit in every lane gets its reviewer." becomes "Medium and full units always get their reviewer (if present); in agent-teams mode every unit does." A small unit's issue stays on the `open:` line. The protocol's "Review ownership" and "Pending-review flag" sections state the exception; `docs/orchestrator-rationale.md` gains N20 with the A/B figures. Pins `(rv-o1)`-`(rv-o5)` in `tests/unit-size.test.sh`.
- **Main stop honours a dispatched review (rv-mainstop).** A pending-review flag whose first line starts with `review-dispatched: ` lets the main Stop through and is kept; the block text names `unit-bookkeeping.sh flag <defer|skip> <reason>` when the script exists. A small-lane writer that trips the D6 marker check still gets its flag (logged `small-lane d6-trip`), so the main Stop blocks.
- **Small-lane tooling (rv-tools).** `bin/unit-size.sh` takes `--at-least <medium|full>` and records the heavier of the measured lane and the floor (`reason=at-least`). `bin/unit-bookkeeping.sh check <unit> <baseline> [--contract <path>]` runs the mechanical small-lane check C1-C8 that replaces the reviewer on a small unit, and `flag <defer|skip> <reason>` writes the first line of every existing pending-review flag without a Bash redirect into `.claude/`.
- **Small-lane check hardened (rv-harden).** `unit-bookkeeping.sh check` fails `uncommitted` on a dirty tree, escalates `empty-range`, `sensitive` and `precheck-error` (a non-numeric `judge=`), runs the per-criterion precheck with `</dev/null`, escalates `no-criteria` under `--contract` when the packet has no criterion line, and runs the test command from the repo top. `flag` skips symlinks and writes with `dd conv=notrunc,nocreat`. `unit-size.sh` exits 2 on any argument after `--contract <path>`.
- **Small-lane check fail-closed (rv-harden2).** `unit-bookkeeping.sh check` prints `pass` only on positive evidence: untracked files (outside `.claude/agent-memory`) fail `uncommitted`; a baseline that is not an ancestor of HEAD escalates `bad-baseline`; an empty range or a `size: files=0` packet escalates `empty-range`; a first line that is not the exact precheck shape for the unit, a `fails=` above 0 under `result=pass`, a missing `size:` line, a deferred count or re-run count mismatch or an unexpected `criterion` line escalate `precheck-error`; `judge=` must be literally 0; and with `--contract` (read from the repo top, as the precheck reads it) the contract must have exactly one `## Acceptance criteria` heading and no fence line (`~~~` or three backticks, indented or not) in that section, and its declared criterion numbers must be unique and equal the packet's, else `criteria-mismatch`.
- **Lane record at dispatch (rv-lanerec).** `dispatch-hygiene.sh` appends `<ts> tool_use_id=<tu> prompt=<sha256> unit=<id|none> lane=<small|medium|full|none>` to `.claude/reviewed/dispatch-lane.log` beside each dispatch-baseline record: the unit from the first non-blank `Unit:` line, the lane `full` when `.claude/reviewed/<unit>.fail` exists, else the word after `lane: ` in `.claude/bookkeeping/<unit>.lane`, else `none`. It never blocks; the dispatch-baseline line is unchanged.
- **Small-lane writer stop writes no flag (rv-stopgate).** On a SubagentStop, `hooks/scripts/stop-gate.sh` joins the writer to the first `.claude/reviewed/dispatch-lane.log` record whose `tool_use_id=` is the transcript's `.meta.json` `toolUseId` and whose `prompt=` is the sha256 of the transcript's first user message, and sets `writer_lane` to its `lane=` word only on that match. Rule 6 of `lib/stop-gate-core.sh` then writes no pending-review flag when `writer_lane` is `small` and logs `<ts> small-lane agent=<id> no-flag` to `review-audit.log`; the forged-marker check still runs. Every miss (no transcript, no record, a hash mismatch, any other lane) writes the flag as before; mode `off` is unchanged, and the Codex and Cursor ports never set `writer_lane`.


## [0.32.0] - 2026-10-30

**Release 0.32.0: the lean pipeline (plan 2026-10-30-lean-pipeline, lp-release).** The `task-master` persona is gone: spec-master writes one five-field contract per unit, the orchestrator writes fix contracts, and `task-master` in `--personas` or `personaSelection` maps to spec-master with a deprecation note. spec-master output is capped at 25,600 bytes and 400 lines per plan and 3,072 bytes per contract. The ESCALATE-TO-HUMAN verdict, its marker, packet, card and dashboard decision code, and `human-decision-gate.sh` are removed; the reviewer adds a `needs-human:` note instead, and `humanReviewMode` is ignored. `harness-integrity-gate.sh` and `reviewed-path-gate.sh` no longer scan Bash command text, and a writer whose dispatch left a new review marker is blocked at its stop. The stop gate checks one pending-review flag, and review-join stamps are gone. The writer packet, the reviewer verdict and the orchestrator's final message are shorter, the reviewer runs the full suite once per unit, and the version is bumped once per release (ADR-0044). Projects running `--update` receive content changes at releases only.

**Stale tests, comments and docs are tidied (lp-tidy2).** (1) `tests/plan-size-cap.test.sh` counts lines with `awk 'END{print NR}'` so a last line with no newline is counted, and the contracts loop skips non-date slugs with `[[ $d =~ ^[0-9]{8}$ ]]` instead of printing `integer expression expected`. (2) `tests/marker-write.test.sh` notes that the Bash-command loops can no longer fail since D5 and are smoke checks. (3) `README.md` marks `humanReviewMode` retired and says a unit that needs you arrives as a `needs-human:` note relayed with `AskUserQuestion`. (4) `docs/trust-model.md` row 9 says five-field contract, row 18 is marked retired. (5) Comment-only edits in `hooks/scripts/dispatch-hygiene.sh`, `harness-integrity-gate.sh` and `reviewed-path-gate.sh`; no behaviour change.

**Stale lean-pipeline prose is tidied (lp-tidy).** (1) `agents/spec-master.md` stops naming `Context` and `Risks` sections the plan shape no longer has: the prior-defect history and the ADR draft go in the plan's Decisions, marker-sweep dispositions and the Constitution check go to `appendix.md`, the PRD mapping reads `Decisions → Solution` and `Open Questions → Out of Scope`, and the dispatch-contract step and checkpoint (2) treat Self-check as existing only at 6 or more units. (2) `agents/milestone-auditor.md` reads Clarifications from `docs/plans/<slug>/appendix.md`, which exists only for plans of 6 or more units. (3) `agents/reviewer.md` reads one key (`reviewGating.mode`), not two. (4) The `A .directed dispatch` bullet in `agents/lead-programmer.md` and the `.directed` marker paragraph in `agents/orchestrator.md` are deleted, since nothing writes that marker after lp-hdg and lp-escbin. (5) The escalation-packet microworld text is cut from `templates/persona-protocol.md`, the Codex and Cursor protocol ports and the Cursor reviewer copy; `functions[]` and `location` are written with the bundle. The lp-orch cut also deleted four orchestrator rules outright: forwarding the external run journal to the reviewer; the no-scribe fallback; mandatory naming of nested debug-spec dispatches; the issue body as guard input for units with no contract file.

**The orchestrator prompt is cut to under 16KB (lp-orch).** `agents/orchestrator.md` drops from 45,369 to 15,894 bytes and its deployed `.claude/agents/orchestrator.md` from 68,351 to 38,876; the `bin/cli.js` protocol row is unchanged. The routing table, the lanes, the writer-to-reviewer rule, the fix-contract rule, the `needs-human:` relay, the scribe dispatch lines, the Escalation ladder and 2-FAIL cap, the contract-score guard and the bookkeeping-script lines stay, condensed. Why each rule exists moves to `docs/orchestrator-rationale.md` as N6 to N19; text that restated an inlined protocol section or a script's own mechanics is deleted. A new `## Final message` section gives the three-line final message (`<unit-id>: PASS|FAIL <sha> <one-line result>`, `open:`, `next:`) and sends rulings and tier choices to `.claude/orchestrator-rulings.log` only; the Codex and Cursor orchestrator ports gain the same block. No pin test changed.

**Bash commands are no longer scanned by the two path gates (lp-bashscan).** `hooks/scripts/reviewed-path-gate.sh` and `hooks/scripts/harness-integrity-gate.sh` keep their `hooks/hooks.json` Bash registrations for A/B harness parity, but their Bash branch now exits 0 at once; the Write/Edit branches, the PostToolUse bookkeeping, the reviewer grant, the no-reviewer fallback and the Set A/Set B ask/deny rules are unchanged. Lost protection (R1): any agent can now write `.claude/reviewed/*`, the persona-config file or an audit log and its seal through Bash without a pre-block, leaving the stop-gate marker check, reviewer-only flag clearing and `bin/audit-seal-verify.sh` as the remaining detection. `hooks/scripts/lib/benign-command.sh` and `tests/benign-command-families.test.sh` are deleted; `normalize_path` moves to the new `hooks/scripts/lib/normalize-path.sh`, which `bin/cli.js`'s `CLAUDE_ONLY_HOOK_LIB_FILES`, `tests/cli-hook-propagation.test.js` and `tests/watch-map.json` now name, and `tests/validate.sh` drops the families block. The gate header comments are rewritten (Set B lists its 4 literals). Prose in `agents/orchestrator.md`, `agents/reviewer.md`, `agents/spec-master.md`, `skills/install-antislop/SKILL.md`, `skills/install-antislop/hook-verification.md`, `skills/pathfinder/SKILL.md` and `templates/persona-protocol.md` keeps the advice to use `Read` but no longer says a Bash command can be refused. Tests: each suite gains two `lean-pipeline R1` cases. `tests/harness-integrity-gate.test.sh` drops "Set A: denied on Bash", "Set A: Bash GUARDs", the glob, flush-metacharacter, escape/expansion and left-junk spelling sections (h1-h15), the family table, the brace-collapse fixpoint property, the family table / memory note parity check, "Set B: the ratified Bash gap" (f1-f4), the gh418 newline regression (g1), C1.12, the C2.3 hot-path line pin, mutation control 2 and U7c; case d1 becomes a Write and mutation control 1 keeps only its Write/Edit mutant. `tests/reviewed-path-gate.test.sh` drops the now-allowed and still-blocked write-intent sections, the five fail-open bypasses, the pinned known limitation (case 19), quote-aware operator detection, Step 6's fail-closed edges, the two comment sections (both case 25), the boundary-byte sweep (case 26), the ratified residuals, cases 30-32 and 36-38, gh326 cases k and m, and the Bash denial-shape check; cases 13, 14, 33-35 and o-r become Write cases. Outside the gate suites (G3): `tests/abtest-arms.test.sh` drops its two "the shipped hooks deny the pilot-2 ... command (the control)" rows; `tests/refusal-disclosure.test.sh`'s reviewed-path-gate lead-programmer case sends a Write payload; `tests/agent-identity-namespace.test.sh`'s `marker_payload` (S1, S2) becomes a Write payload; `tests/marker-write.test.sh` drops the lead-programmer helper-invocation block.

**Review-join stamps and flag tombstones are deleted (lp-joinstamp).** `hooks/scripts/lib/reviewer-route-gate-core.sh` no longer parses the `Unit:` line, writes `.review-join.*` stamps or logs `review-join=` / `advisory-dispatch=`, and no longer drops resurrected flags; the bad-`name:`, privileged-name forgery and one-unit-mid-review blocks stay. `hooks/scripts/lib/state-access.sh` drops the `*_review_join`, tombstone and resurrection helpers, `state_write_pending_review` is create-only-if-absent and `state_clear_all_pending_review` is a plain delete loop. Prose in `templates/persona-protocol.md`, `agents/orchestrator.md`, `agents/reviewer.md`, `commands/gate.md`, the codex and cursor adapter copies and the `reviewGating` schema description now says the reviewer's SubagentStop deletes the flags and no per-unit stamp exists. Tests: `tests/pending-review-resurrection.test.sh` and `tests/state-access-concurrency.test.sh` are deleted with their `tests/validate.sh` blocks; `tests/reviewer-route-gate-caller.test.sh` gains `(route-no-join-stamp)`, `(route-exclusivity-block)` and `(route-flag-not-dropped)`; `tests/state-species-enumeration.test.sh`, `tests/review-gating-off.test.sh` (f/d'), `tests/prompt-diet-pins.test.sh`, `tests/state-distinctions-manifest.test.sh` (the retired D2 row) and `tests/adapter-protocol-parity.test.js` drop their stamp and tombstone expectations.

**The stop gate is one pending-review flag check plus a marker check (lp-stopgate).** `hooks/scripts/lib/stop-gate-core.sh` and the three `stop-gate.sh` entries drop review-join stamp consumption, bootstrap, tombstones, the resurrection guard, grant-denied logging, microworld surfacing and skip, config drift, the test+lint run, marker-commit-check, the `.blocked`/`.escalated` keep-flag branches and review-in-flight. A reviewer stop clears every flag whatever the verdict, so an INSUFFICIENT-CONTEXT verdict no longer keeps its unit pending. A gated writer's stop writes its flag first, then is blocked, naming the file, when a `.pass`, `.fail` or `.blocked` marker is newer than `.claude/reviewed/.writer-dispatch-stamp`, which `hooks/scripts/dispatch-hygiene.sh` touches on every gated dispatch. Prose in `templates/persona-protocol.md`, `agents/orchestrator.md`, the Codex and Cursor protocol fragments and `templates/persona-config.schema.json` follows. Tests: `tests/stop-gate.test.sh` (new); `tests/stop-gate-blocked.test.sh`, `tests/stop-gate-config-drift.test.sh`, `tests/stop-gate-microworld-skip.test.sh`, `tests/stop-gate-deferred-microworld.test.sh`, `tests/stop-gate-escalated.test.sh`, `tests/stop-gate-review-inflight.test.sh` and `tests/review-join.test.sh` (deleted); `tests/adapter-stop-gate-parity.test.sh` (cases f0-f4 and g rewritten, h and i removed), `tests/dispatch-hygiene.test.sh` (T50), `tests/pending-review-resurrection.test.sh` (R1-R5 removed), `tests/state-access-capability-regression.test.sh`, `tests/state-access-constraints.test.sh` (C2, C5, 2b), `tests/state-distinctions-manifest.test.sh` (D2, D9), `tests/review-gating-off.test.sh` (c, f/c, l2; g removed), `tests/state-access-concurrency.test.sh` ((b) removed), `tests/reviewer-route-gate-caller.test.sh` (review-join-regression removed), `tests/marker-write.test.sh` (local first-line check), `tests/agent-identity-namespace.test.sh` (S3 `.blocked`, S5), `tests/prompt-diet-pins.test.sh` (qw-u3 pins) and `tests/validate.sh`. The review-gating-off banner, `commands/gate.md` and `README.md` stop naming the stop-gate test+lint check.

**Writer packet and reviewer message are slimmed (lp-slim).** The lead-programmer's ready-for-review packet is five lines (`READY`, `files:`, `checks:`, `notes:`, `STATUS:`) and its writers run only the unit's own test files; the reviewer's PASS message is three lines and a FAIL lists at most 3 defects of at most 3 lines, then a `more:` line; advisory sections (`roast-work`, `ubiquitous-language`, `refutation`) go into the marker body or the fail record, never the message; the reviewer runs the full suite (`testAndLintCommand`) once after the unit's final commit; the orchestrator's scribe dispatch carries each packet's `files:` and `notes:` lines. The skills and the codex and cursor persona copies say the same, and two `tests/persona-prose-pins.test.sh` pins on the removed reviewer wording are dropped.

**The escalation-only helpers and the dashboard decision code are deleted (lp-escbin).** `hooks/scripts/heavy-trigger.sh`, `bin/escalation-card.sh`, `bin/human-review-cleanup.sh`, `bin/microworld-dashboard/decision-block.js` and `decisions.js` are removed with their `.claude` mirrors, the dashboard's `/api/decisions` and `/api/decision/*` routes, packet discovery and decisions UI, and the `ttyWrite` option. `tests/escalation-retired.test.sh` gains a `code-bin` mode, registered in `tests/validate.sh`. Tests edited to drop the removed cases: `tests/heavy-trigger.test.sh` and `tests/human-review-cleanup.test.sh` (deleted), the five `tests/microworld/dashboard-decision*` and `dashboard-packets` tests (deleted), `tests/bin-helpers-scaffold.test.sh`, `tests/ladder-tier.test.sh`, `tests/fail-record-refutation.test.sh`, `tests/state-access-constraints.test.sh`, `tests/state-distinctions-manifest.test.sh`, `tests/state-access-capability-regression.test.sh`, `tests/microworld/dashboard-server.test.js` (Test (k) counts one render site), `tests/watch-map.json`. `docs/microworld-dashboard-capabilities.md` and `docs/microworld/README.md` follow.

**The human-decision gate is retired in code (lp-hdg).** `hooks/scripts/human-decision-gate.sh` is now a 5-line stub that reads stdin and exits 0; its two `hooks/hooks.json` registrations stay for A/B harness parity. `tests/human-decision-gate.test.sh` and `tests/hdg-differential-sweep.sh` are deleted along with their `tests/validate.sh` run block, the frozen-family-table residual-pin block and their `tests/watch-map.json` entries. Cases about the gate's deny behaviour or source text are removed from `tests/refusal-disclosure.test.sh`, `tests/review-gating-off.test.sh` (case k), `tests/state-access-capability-regression.test.sh`, `tests/state-access-constraints.test.sh`, `tests/state-distinctions-manifest.test.sh`, `tests/harness-integrity-gate.test.sh` (C4.1 row) and `tests/hook-latency-budget.test.sh`, and from `scripts/rollout-preflight.sh`. New mode `code-hdg` in `tests/escalation-retired.test.sh` (registered in `tests/validate.sh`) enforces it. No version change.

**The escalation verdict is retired in prose (lp-escprose).** The reviewer has three verdicts (PASS, FAIL, INSUFFICIENT-CONTEXT) and may add one optional `needs-human: <one line>` line, which the orchestrator relays to the user with `AskUserQuestion`, writing nothing else. `templates/persona-protocol.md` loses its fourth-verdict section (20 full-tier sections); the `bin/cli.js` matrix, both adapter protocol files, the reviewer, orchestrator, scribe and `/gate` text, the protocol digest and the adapter persona copies drop every escalation, packet, card and decision-file reference, and the `humanReviewMode` schema description now says the key is retired and ignored. The gate, helpers and stop-gate branch stay until later units. New `tests/escalation-retired.test.sh prose` (registered in `tests/validate.sh`) enforces it; `tests/packet-view-script.test.sh` is removed. Pins that asserted the removed wording are dropped or updated in `tests/adapter-protocol-parity.test.js` and `tests/prompt-diet-pins.test.sh`, and one comment in `tests/cli-backfill.test.js`; `tests/protocol-cross-references.test.js` and `tests/persona-prose-pins.test.sh` needed no change.

**`spec-master` output is capped (lp-speccap).** `agents/spec-master.md` gains an `**Output caps**` bullet: a plan is at most 25,600 bytes and 400 lines, a contract at most 3,072 bytes, and below 6 units the plan carries no scorecard, Clarifications log, Self-check, PRD mapping, marker sweep or publish step (at 6 or more they go to `appendix.md`). New `tests/plan-size-cap.test.sh`, registered in `tests/validate.sh`, enforces the size caps on plans dated 2026-10-31 or later and proves itself with five self-test cases.

**The `task-master` persona is deleted (lp-tmdel).** `agents/task-master.md` and its `.claude` mirror are gone, as are the `OPTIONAL_PERSONAS` entry, its `PROTOCOL_SECTIONS_BY_PERSONA` row and its wizard label in `bin/cli.js`; `task-master` and `hivemind` are now legacy tokens that map to `spec-master` with the existing deprecation note, so old `--personas` values and `personaSelection` entries keep working. The worked contract examples moved unchanged to `docs/contract-examples.md`, which `tests/contract-examples.test.js` now scores. Constitution P4 drops the name. Tests that read the deleted file are trimmed or repointed; `tests/cli-backfill.test.js` expects `['spec-master']` for `hivemind` and gains a lone-`task-master` migration case. No version change.

**Work no longer routes to `task-master` (lp-tmroute).** `spec-master` now writes one five-field dispatch contract per unit for any unit count, with no tracker requirement, and on FAIL the orchestrator writes the fix contract itself (`docs/plans/<slug>/contracts/<unit>-fix<n>.md`, committed before dispatch); the orchestrator's routing table, default pipeline, batching, checkpoint and dispatch-model text, the lead-programmer, reviewer, scribe and agent-auditor wording, the protocol's Retrieval-contract section and memory-note example, the slim-protocol comment, the schema description strings, `commands/start-feature-team.md`, three skills, `README.md`, the plugin description and the codex and cursor orchestrator and lead-programmer ports drop the name (`pathfinder` is described as a manual slicing aid). No version change; `agents/task-master.md` stays until U4. Pins updated: `tests/writer-tier-consistency.test.js` drops the `fable`-exclusion and `starts with neither` anchors; `tests/persona-prose-pins.test.sh` drops the name from the checkpoint anchor; `tests/unit-size.test.sh` check (k) pins the surviving `spec-master` routing line instead of the deleted `two-stage` line.

**The five-field dispatch contract exists, and H4 requires only those five (lp-cfx).** `templates/persona-protocol.md` gains `## Dispatch contract (five fields)` (21 full-tier sections), carried by the orchestrator, lead-programmer, reviewer and spec-master rows of `PROTOCOL_SECTIONS_BY_PERSONA` and deferred in the codex and cursor parity maps. `hooks/scripts/dispatch-hygiene.sh` H4 now requires the `Unit:` line plus `## Objective`, `## Affected files`, `## Do NOT touch` and `## Acceptance criteria` (extra headings, such as a nine-element contract's, are fine) and warns on stderr with `warned=H4-size`, never blocking, when the prompt exceeds 3072 bytes. `tests/dispatch-hygiene.test.sh` gains the T49 cases; nothing is removed yet. Spec: `docs/plans/2026-10-30-lean-pipeline.md` (U2).

**Version-stamp discipline is per release, not per commit (lp-vsr, 0.31.227).** `hooks/scripts/version-stamp-check.sh` now checks only each commit that changes the plugin version: it must add a CHANGELOG line naming the new version and must not lower the version; a commit that touches `agents/*.md` or `templates/*` without a bump is `ok`. Constitution P3 is rewritten to match (1.2.0), as are the `version-stamp-discipline` skill and the lead-programmer, reviewer and scribe prose; `tests/version-stamp-check.test.sh` and the `tests/validate.sh` label follow.

**The reviewer says FAIL ground, bounds its final message by the verdict block, and says what the `.blocked` marker leaves out (cos-u3, 0.31.226).** `agents/reviewer.md` and its codex and cursor ports now say "FAIL ground", the glossary's term, where they said "FAIL reason" (`CONTEXT.md` lists FAIL reason under `_Avoid_`). The reviewer's Verdict bullet now opens "your final message is ONLY the verdict block, followed by nothing but the advisory sections and the terminal STATUS line this bullet allows after it", where it said "ONLY the verdict". The On INSUFFICIENT-CONTEXT bullet now says the `.blocked` marker carries no REFUTED defect: those and the reasons live only in the returned message's `refutation` advisory section (behaviour unchanged). `tests/unit-scope-prose.test.sh` and `tests/persona-prose-pins.test.sh` pin the new text. Spec: `docs/plans/2026-10-29-cosmetic-closeout.md` (Step 3).

**The reviewer's verdict bullets say where the advisory sections go and where an INSUFFICIENT-CONTEXT's refuted defects go (rfp-u7b, 0.31.225).** `agents/reviewer.md`'s Verdict bullet now ends a FAIL with "nothing more in the FAIL block" and says that each "nothing else" or "nothing more" bounds the verdict block itself, so the advisory sections and the terminal STATUS line still follow it. The Refutation pass bullet now says that when none stands and one or more is UNCERTAIN, the INSUFFICIENT-CONTEXT verdict puts the REFUTED defects and their reasons in the `refutation` advisory section, as a FAIL does. `tests/refutation-sample.test.sh` case (d) checks each command on one unflattened line, so a command split across two lines no longer passes. Spec: `docs/plans/2026-10-27-refutation-pass.md` (Step 7).

**The reviewer's FAIL verdict and the milestone auditor's refutation sample agree with the refutation pass (rfp-u6a, 0.31.224).** `agents/reviewer.md`'s Verdict bullet now says a FAIL is the verdict line, the bare defect list, then the `refutation:` line, and nothing more (it said "and nothing more" right after the list, which contradicted the Refutation pass bullet). `agents/milestone-auditor.md`'s two refuted-note greps are anchored at line start, so a `.pass` note that quotes the `NOTE[code]: refuted:` prefix mid-line is neither sampled nor counted as a prevented FAIL, and the bullet says an undecidable refutation counts toward `sampled`, never toward `held`. `tests/refutation-sample.test.sh` gains a mid-line decoy. Spec: `docs/plans/2026-10-27-refutation-pass.md` (Step 6).

**Fix contracts and the milestone auditor read the refutation pass (rfp-u4, 0.31.223).** `agents/task-master.md` gains a fix-contract bullet: the FAIL block's `refutation:` line is telemetry and gets no criterion; a defect prefixed `[unconfirmed]` gets a reproduce-first `command:` edit, an Escalation line that skips it and reports `not-reproduced: <the defect line, without the prefix>` when it does not reproduce, and a criterion that holds either way. `agents/milestone-auditor.md` gains "Refutation sample": at each milestone it re-verifies up to 3 of the milestone's `NOTE[code]: refuted:` notes, ends its findings with `refutation-sample: sampled=<s> held=<h> prevented=<p> eligible=<p+f>` from two grep counts, and recommends retiring or re-scoping the pass when 20 or more eligible runs show fewer than a tenth prevented. New `tests/refutation-sample.test.sh` runs the shipped commands on a fixture with decoys. Spec: `docs/plans/2026-10-27-refutation-pass.md`.

**Reviewer refutation pass and FAIL-record telemetry (rfp-u3, 0.31.222).** `agents/reviewer.md` gains "Refutation pass (before any FAIL verdict)". Before a FAIL whose grounds are all judgment defects (1 to 3 after deduplication), the reviewer pipes them into `.claude/bin/refutation-brief.sh` and spawns one `explorer` (`model: sonnet`, foreground, unnamed) to disprove each against the whole file, its callers and the baseline. It re-checks every artifact itself (a guard must stop the defect on its own path), states its own reason, and may keep a defect standing. If all are refuted, the verdict is PASS with `NOTE[code]: refuted:` notes and no FAIL block. If only UNCERTAIN defects remain, the verdict is INSUFFICIENT-CONTEXT. UNCERTAIN defects in a FAIL are prefixed `[unconfirmed]`. `templates/persona-protocol.md`'s FAIL record now ends every block with `refutation: confirmed=<a> refuted=<b> uncertain=<c>` or `refutation: skipped=<mechanical|over-cap|resume|no-subagent>`; the codex and cursor ports write `skipped=no-subagent`. Enabled after the replay gate passed (`eval/refutation-replay/`). New `tests/fail-record-refutation.test.sh` (readers unaffected); prose pins and a route-gate case added. Spec: `docs/plans/2026-10-27-refutation-pass.md`.

**Refutation brief tool-call budget (rfp-u1b, 0.31.221).** `bin/refutation-brief.sh` (installed to `.claude/bin/`) now states a budget of at most 9 tool calls in all, split evenly per defect (9, 4 or 3). It says that every call counts, refused calls and parallel calls included, and that the explorer answers UNCERTAIN, naming the open question, once a defect's share is spent. It also says what to read when a whole file would go over the share, and that an answer must contain no line break. The 10-turn cap is still stated. Reason: Gate G's first replay failed its turn rule, because a finished headless run reports `num_turns` as 1 plus its tool calls. A trailing CR on a defect line is now dropped. The defect grammar, the cap of 3, the questions and the answer grammar are unchanged. Spec: `docs/plans/2026-10-27-refutation-pass.md` ("Revision 3").

**Refutation brief helper (rfp-u1, 0.31.220).** New `bin/refutation-brief.sh`, installed to `.claude/bin/`: it reads 1 to 3 `D<n>: <file:line> <claim>` lines on stdin and prints the fixed prompt for the reviewer's refutation pass (baseline, changed files, the three questions, the answer grammar, "when unsure, answer UNCERTAIN, never CONFIRMED"); it exits 2 on 0 lines, more than 3 (`over-cap`), malformed or repeated lines, or a bad baseline, and writes nothing. Nothing calls it yet (rfp-u3 does). `tests/refutation-brief.test.sh` covers it; spec `docs/plans/2026-10-27-refutation-pass.md`.

**Contract anchor check: one literal grammar, one path function (rp-u6 fix 2, 0.31.219).** bin/contract-anchors.js parses every anchor literal with one function (`phrases`) and keys all edit state by one confined real path, so `a.txt`, `./a.txt`, `dir/../a.txt`, an absolute path and a symlink are one file. A directory, fifo or path under a file is `new exists`, a dangling link out of the repo exits 2, a second anchor phrase, an unrecognised Affected-files anchor and a `Before:` or `- before:` key are `unchecked`, and an empty `--repo=` exits 2. The test gains a grammar table and a seeded differential test against an awk oracle.

**Contract anchor check closes the false-ok class (rp-u6 fix 1, 0.31.218).** bin/contract-anchors.js reported `anchor ok` for a `line ending` or `line starting` anchor that holds on no line. One outcome table, asserted by a generated matrix in tests/contract-anchors.test.sh, now decides every anchor kind, hit count and payload shape; items it cannot check are counted `unchecked` with a stderr WARNING (exit 0); a repeated key is `duplicate`; an anchor literal may hold an escaped backtick; every edit path is confined to --repo (outside: exit 2).

**Contract anchor check (rp-u6, 0.31.217).** New bin/contract-anchors.js, not installed to .claude/bin: `node bin/contract-anchors.js <contract> [--repo=<dir>] [--chain=<contract>]...` applies the queued `--chain` contracts and then the contract's own edits in memory and reports, per check, whether each `line matching|ending|starting` anchor holds on exactly one line, each `before:`/`delete:` payload occurs exactly once as whole lines, and each new file is absent; exit 0 when nothing is bad, 1 otherwise, 2 on a usage or read error. Replaces the hand check that let two contracts ship broken anchors. New test tests/contract-anchors.test.sh.

**Scribe dispatch rule is one decision table (rp-u5 fix 1, 0.31.216).** agents/orchestrator.md "Scribe dispatch convention": the clause rp-u5 added ("under `knowledgeWrites: apply` ... only the first condition can skip it") contradicted the skip sentence it extended, so a no-issue plan whose digest reported a new convention was a run by one sentence and a skip by the other, and the knowledge write `apply` exists to allow was lost. One table now decides the early-stop and the end-of-plan dispatch alike: it runs when a covered unit has a tracker issue to close, or when none has but a covered digest reports a changed API or new convention whose knowledge file is in scope (under `apply`, any digest that reports one), and is skipped otherwise. The early-stop dispatch is made before the human is asked at ladder exhaustion or before the plan ends early; a parked unit is not passed; under review gating off ladder exhaustion is not a stop; the end-of-plan dispatch covers only the units an early-stop dispatch did not already send. Pinned row by row in tests/prompt-diet-pins.test.sh.

**Scribe on an early stop (rp-u5, 0.31.215).** agents/orchestrator.md "Scribe dispatch convention": when a plan stops before its last unit passes (ladder exhaustion, a human stop, an abandoned unit), the orchestrator dispatches the scribe once for the units that already passed before surfacing the stop, so their issues still close; under `knowledgeWrites: apply` only "no tracker issue to close" can skip the scribe. Pinned in tests/prompt-diet-pins.test.sh.

**`--knowledge-writes` is never silently ignored (rp-u4, 0.31.214).** bin/cli.js: the space form `--knowledge-writes <v>` now exits 2 with a usage line instead of being dropped; a fresh install honours `--knowledge-writes=<scoped|apply>` (and `--overwrite` sets it too); `--target=cursor|codex` prints a note that it is ignored there. `--update` is unchanged and now pinned: the value is saved and the Note line printed even when an unrelated render fails, and the exit code is the render's. New cases in tests/knowledge-writes.test.sh.

**Blast-radius script follow-ups (rp-u7, 0.31.213).** bin/blast-radius.sh: a test is a path under tests/ or __tests__/, or a .test/.spec (or _test/_spec) name with a code extension, so docs/specs/ and *_spec.md are callers; output lines are built with printf instead of a sed replacement, so `|`, `&` and `\` in a path survive; git runs with core.quotePath=false, so non-ASCII paths are unquoted; at most 300 lines follow the header, then `truncated: <n> more lines`. templates/persona-protocol.md names `bash .claude/bin/blast-radius.sh <baseline>`, as agents/reviewer.md does. This repo's .claude/bin/blast-radius.sh is committed executable; tests/bin-helpers-scaffold.test.sh checks every helper's mode. New cases in tests/blast-radius.test.sh.

**Reviewer tier hides a library's output when sourcing it (rp-u12, 0.31.212).** hooks/scripts/reviewer-tier.sh sourced `lib/state-access.sh` and `lib/sensitive-paths.sh` in a group that hid only stderr, so a library that printed a word when sourced put an extra line before the result (a hooks/ diff printed `sonnet` then `opus`, and callers read the first line). The group now sends both streams to /dev/null; its `opus` fallback is outside the group and still prints. tests/reviewer-tier.test.sh covers a library that prints when sourced, and an empty and a cut-short state-access.sh, for the source and the installed copy; tests/scope-libs.test.sh pins the new line.

**Review follow-ups: config note, bookkeeping ruling, loop-guard wording (rp-u10, 0.31.211).** bin/cli.js: the `orchestratorModel` note prints the value with `JSON.stringify`, so an object value (for example one with a string `toString`) no longer throws during the render. bin/unit-bookkeeping.sh: when the ladder helper exits non-zero, `dispatch` appends `helper failed rc=<n>: <tier>` and skips the guard-demotion and no-contract rulings, which described a demotion that never happened. hooks/scripts/stop-gate.sh: the loop-guard comments say a guarded reviewer stop never blocks on the review-join or the marker-commit-check (`markerCommitCheck.mode: block` is one-shot under the guard), while the microworld surfacing block can still block once; the rp-u2 entry below says the same. tests/review-join.test.sh pins the one-shot commit-check block and the reviewer-only guard (a gated agent with a dirty tree and a failing test command); tests/unit-bookkeeping.test.sh and tests/orchestrator-model.test.js pin the other two.

**Writer scope gate: a path that ends a sentence is named (rp-u15 fix 1, 0.31.210).** `hooks/scripts/writer-scope-gate.sh` gave `us_named_in` the raw prompt, so a scribe or spec-master whose dispatch named a file at the end of a sentence (`... eval/abtest/README.md. Changed API ...`) and committed it with `git commit -q` was blocked and told to revert the edit it was asked for. The gate now hands it one token per line, split at whitespace, quotes, backticks, brackets, `|`, `,`, `;` and `=`, with trailing `.,;:!?` and a leading `./` cut; inner dots stay, so `xREADME.md`, `README.md.bak` and a same-named file in another directory are still not named. A block now lists, per path, the commits after the baseline that changed it and that no commit line shows (another session's, or an earlier commit re-dated by an amend), because the restore command would revert them. docs/trust-model.md row 26 states the cases the gate does not check (an Edit through a file symlink, a transcript with no timestamp, clock skew, a baseline that lands too early). tests/writer-scope-gate.test.sh cases (aa) and (ab).

**Writer scope gate hardening (rp-u15, 0.31.209).** `hooks/scripts/writer-scope-gate.sh` (registered by the operator's step O1 only after this unit): a Write/Edit path is judged against the last commit before the transcript's first timestamp, so a committed out-of-scope edit blocks with or without a visible commit line; each transcript line is parsed on its own (a malformed or cut-off line is skipped, a transcript with no readable record blocks); a library that ends the gate while sourced, or a `us_classify` result outside the in-scope classes, blocks; edits through a symlinked project path are resolved; a `-<n>` suffixed name or a named dispatch (through its `.meta.json`) is gated; untracked gitignored files (microworld bundles) are skipped; a reverted C-quoted committed name passes; the block names a restore command per path (`git checkout <baseline> --`, `git rm -qf --` or `rm --`). A missing `jq` is allowed with a warning and a log line. docs/trust-model.md row 26 states the residual. tests/writer-scope-gate.test.sh cases (r) to (z).

**Lane routing: directory-prefix entries are judged by what could sit beneath them (st-u4 fix 3, 0.31.208).** `bin/unit-size.sh` still routed a directory that does not exist yet, under a sensitive pattern with an open tail (`adapters/windsurf`, `templates/persona-protocol-v2`, `.claude/settings.d`), as small: the `SENSITIVE_PATHS` regexes were written for files, the entry was tried only as written and with a trailing slash, and `us_listed` treats an entry as a directory prefix. Every entry that is not an existing regular file is now judged by what could sit beneath it: `under_sensitive` reads the literal head of each pattern (the text before its first regex metacharacter) and the entry is sensitive when it is an ancestor of that head or when the head is a prefix of the entry and the pattern's tail is open; a pattern the head reader cannot parse makes every such entry sensitive. A not-yet-existing plain name with no dot (`src/newmodule`) is a new directory and is full (unmeasurable), and an option-like entry read from a contract is unmeasurable as it already was in script mode. tests/unit-size.test.sh gains a witness path for every `SENSITIVE_PATHS` entry and asserts that every proper ancestor of each witness, bare and with a slash, is full in script and contract mode; no contract under docs/plans changes lane or reason against 0.31.207.

**Lane routing: one judge for every entry (st-u4 fix 2, 0.31.207).** `bin/unit-size.sh` still let a bare `.claude/hooks` entry through as small: the sensitive anchors (`^\.claude/hooks/`) need the trailing slash, and the existing-directory check ran only on entries outside `.claude/` and `docs/plans/`. One `judge_entry` function now judges every raw entry the same way: an unsafe path, glob or trailing slash is full (unmeasurable); the sensitive class is tried on the entry and on the entry plus a slash, so a bare `.claude/hooks`, `.claude-plugin`, `agents` or `adapters/cursor/hooks` is full (sensitive), because `us_listed` treats an entry as a directory prefix; an existing directory outside the free zones (`.claude/agents/*`, `.claude/bin/*`, `docs/plans/*`) is full (unmeasurable). The four loops become one, and an unmeasurable entry still wins over a sensitive one. tests/unit-size.test.sh gains a matrix with a bare-directory, directory-with-slash and file row for every `SENSITIVE_PATHS` entry in script and contract mode, and the free-zone rows; no contract under docs/plans changes lane or reason against 0.31.206.

**Lane routing: raw entries judged first (st-u4 fix 1, 0.31.206).** `bin/unit-size.sh` judged `.claude/` and `docs/plans/` entries only after dropping them, so `docs/plans/../../hooks/x.sh` or `.claude/../hooks/x.sh` beside `src/a.js` printed small instead of full; every raw entry now goes through `us_safe_path` and the glob and trailing-slash check first, a hand-edited `.claude/hooks/` or `.claude/settings*.json` entry is full (sensitive), `.claude/agents/` copies and other generated `.claude/` and `docs/plans/` entries stay free, and a `--` argument that starts with a dash or holds a newline is full (unmeasurable). agents/orchestrator.md "Lane routing" says to run the script again when the scope grows after planning, and "Unit scope" asks for the explorer's blast radius outside the small lane only. tests/unit-size.test.sh gains the `..`, glob, sensitive `.claude/`, free-copy and dash rows.

**Lane routing (st-u4, 0.31.205).** New `bin/unit-size.sh`, installed to `.claude/bin/`, picks small, medium or full from a unit's planned `## Affected files` before dispatch: a sensitive path, a FAIL record, more than 10 files or anything unmeasurable is full; 4 files or fewer is small; an entry the library's `us_safe_path` rejects (`./hooks/x.sh`, `src//a.js`) is unmeasurable. agents/orchestrator.md "Lane routing": small skips spec-master and the explorer, medium skips spec-master (the orchestrator writes the scope and at most 5 steps; operator ruling OQ2), full is the default pipeline; downgrade-only, and a missing script means full. Every unit still gets its reviewer. New test tests/unit-size.test.sh.

**Writer scope gate (st-u3, 0.31.204).** New SubagentStop hook `hooks/scripts/writer-scope-gate.sh`, registered after stop-gate.sh by the operator (step O1; inert until then): lead-programmer, scribe and spec-master cannot end a turn while a change they made (Write/Edit paths and their own commits, read from their own transcript) is outside the dispatch's unit scope; knowledge files need `knowledgeWrites: "apply"` or a dispatch that lists or names them. `.claude/` and `docs/plans/` are allowed before `## Do NOT touch` is read (a bullet naming a `.claude/` copy says it changes only through `--update`); Write/Edit paths are normalised lexically, and a C-quoted committed name blocks. A reverted change passes. Blocks are logged to `.claude/bookkeeping/scope-gate.log`. docs/trust-model.md row 26. New test tests/writer-scope-gate.test.sh.

**Unit-scope classifier: case-blind `partial:`, dash separators, CRLF headings, no stray slashes (rp-u11, 0.31.203).** hooks/scripts/lib/unit-scope.sh: a `## Do NOT touch` bullet holding `partial:` in any letter case (`(Partial: lines 1-10)`) no longer excludes the whole file; a bullet's subject also ends at ` -- ` and at an em or en dash with or without spaces, while a reason after `,` or `;` still makes the bullet a restriction (the library header says so); `us_section` drops a trailing CR, so a contract saved with CRLF endings has its headings found; `us_safe_path` rejects a doubled, leading or trailing `/`, so `src//x.js` and `src/x.js/` classify `out` instead of `listed` under `src` past an exact exclusion of `src/x.js`. tests/scope-libs.test.sh case (j).

**Reviewer pre-review fixes (st-u2-fix1, 0.31.202).** bin/review-precheck.sh: `--contract` is normalized to a repository-relative path (an absolute path under the repository, `.` and `..` segments), so every spelling reads the contract from the baseline commit; a path outside the repository exits 2. A contract the baseline does not have is a `contract: not-at-baseline` failure line and no criterion runs from any working-tree or HEAD copy (criteria run through `bash -c`, outside every hook). The changed-since-baseline check compares HEAD, not the working tree. `--fix-contract` is still read from the working tree. agents/reviewer.md: `scope: excluded` and `contract: not-at-baseline` join the FAIL lines. tests/review-precheck.test.sh: case (e) now fails under working-tree grading; new rows for absolute and `..` spellings, a missing baseline contract, an uncommitted contract edit and `scope: excluded` counted.

**Reviewer mechanical pre-review (st-u2, 0.31.201).** New `bin/review-precheck.sh`, installed to `.claude/bin/`: the reviewer runs it itself and gets the precheck packet (unit scope with the standing exceptions, diff size, sensitive paths, version stamp, and the contract's criteria read from the baseline commit; long criteria deferred to `--criterion <n>`), copied to `.claude/bookkeeping/<unit>.precheck`. agents/reviewer.md: each failure line is a FAIL ground on its own, criteria the script passed are not re-run, code is read only for judgment. The protocol's reuse rule says the same. Codex and cursor reviewers unchanged. New test tests/review-precheck.test.sh.

**Unit-scope classifier: whole-subject exclusions, segment globs, unsafe paths (rp-u9, 0.31.200).** hooks/scripts/lib/unit-scope.sh: new `us_exclusions` reads `## Do NOT touch` by bullet; a bullet excludes only when its subject (the text before the first ` (`, `: `, ` - ` or ` — `) is nothing but backticked path tokens joined by commas, `and` or `or`, and a bullet carrying the marker `partial:` never excludes, so a path in a reason or a partial-file qualifier (qw-u2 and qw-u4 named their main file that way) is no longer `excluded`. `us_entries <file> "Do NOT touch"` returns the same list. A contract glob's `*` and `?` match within one path segment; a path that is empty, holds a newline, or has a `.` or `..` segment is never listed and classifies `out`. tests/scope-libs.test.sh gains bullets copied from the contracts of every unit shipped this session.

**Reviewer tier fails closed on a broken library (rp-u8, 0.31.199).** hooks/scripts/reviewer-tier.sh printed `sonnet` for a hooks/ diff when `lib/sensitive-paths.sh` was empty or cut before `touches_sensitive_path` (an undefined function is only false inside `if` under `set -e`), and exited 1 with no output when a library was missing or unreadable. It now prints `opus`, exit 0, when sourcing `lib/state-access.sh` or `lib/sensitive-paths.sh` fails or leaves `touches_sensitive_path`, `unit_id_sanitize` or `state_unit_marker_exists` undefined. tests/reviewer-tier.test.sh covers a missing, empty, truncated and unreadable library for the source and the installed copy; tests/scope-libs.test.sh pins the guard.

**Shared scope libraries (st-u1, 0.31.198).** reviewer-tier.sh's sensitive-path class moves unchanged into `hooks/scripts/lib/sensitive-paths.sh`, which reviewer-tier.sh now sources, and the new `hooks/scripts/lib/unit-scope.sh` classifies a changed path against a unit's scope (excluded, listed, criteria, fail-record, fix-contract, plugin-version, judge, out; a criteria path is one a criterion reads, never one it runs, and an exact `## Do NOT touch` entry is checked first) for the coming precheck and scope gate. No behaviour change; reviewer-tier.test.sh's mc13 control now mutates the library copy. New test tests/scope-libs.test.sh.

**Orchestrator on sonnet by default (qw-u6, 0.31.197).** Operator ruling e2: agents/orchestrator.md ships `model: sonnet` instead of `model: inherit`, so the main session, which runs as the orchestrator, uses sonnet unless the project opts out. New persona-config key `orchestratorModel` (`sonnet`, `opus`, `haiku`, `inherit`; default `sonnet`) is rendered into the installed orchestrator's frontmatter by install and by `--update --force-render`; `inherit` keeps your own session model. Subagent models are unchanged. The A/B harness's `uniform` policy still strips the line, so no eval change. New test tests/orchestrator-model.test.js.

**Bookkeeping fail-safe and stale prose (rp-u3, 0.31.196).** bin/unit-bookkeeping.sh: `dispatch` prints `model: opus` when the ladder helper exits non-zero, even if it printed a tier (an `EXHAUSTED` line stays `EXHAUSTED`); the usage names `[--implementer-tier <t>]`; the reviewer dispatch header's `Range:` is two full SHAs. agents/reviewer.md points the name-collision residual at docs/orchestrator-rationale.md N1. The codex and cursor orchestrator ports say the scribe quotes each unit's PASS line, as agents/orchestrator.md does. tests/prompt-diet-pins.test.sh pins these, the orchestrator's teams-command pointer, qw-u4's escalation safety phrases and the absence of three more removed narratives.

**Stop gate: strict review-in-flight stamps; a loop-guarded reviewer stop still consumes (rp-u2, 0.31.195).** hooks/scripts/lib/stop-gate-core.sh: a review-join stamp counts as a review in flight only with an exact `YYYY-MM-DDTHH:MM:SSZ` timestamp not later than now (`now` and future stamps no longer let Stop through forever). hooks/scripts/stop-gate.sh: a reviewer's SubagentStop with `stop_hook_active` (the stop after a `marker=MISSING` block) now runs the review-join consume and flag clear instead of exiting at once, so a verdict written after the block no longer leaves the pending-review flag standing; such a stop never blocks on the review-join or the marker-commit-check (a still-missing verdict logs `loop-guard=allow`; the microworld surfacing block runs first and can still block it once). Other stops are unchanged, and only the reviewer clears flags. New cases in tests/stop-gate-review-inflight.test.sh and tests/review-join.test.sh.

**Unit scope never exempts a criterion-executed path (rp-u1, 0.31.194).** agents/lead-programmer.md, agents/reviewer.md and their codex and cursor ports: the acceptance-criteria exception now covers only a file a criterion reads, never a script or test it runs (such as tests/validate.sh), which is in scope only when listed; a path under the contract's `## Do NOT touch` is out of scope even when a standing exception covers it; "version-stamp files" is now "bump files" (CONTEXT.md's Version-stamped file is a different thing). lead-programmer: an existing test the change breaks is proposed under `Proposed out-of-scope changes:`, with a blocked stop if the suite cannot pass without it. tests/unit-scope-prose.test.sh pins it.

**Reviewer blast radius by script (qw-u5, 0.31.193).** Operator ruling c1: new `bin/blast-radius.sh <baseline>`, installed to `.claude/bin/`, lists for each file changed in the range the tracked files that name it (`test:` or `caller:`, at most 40 each) under a `provenance=<grep|none>` header. The reviewer runs it itself and spawns the explorer only on `provenance=none`, a missing script, or an open question that decides a finding; the protocol's "Reuse over re-derivation" rule states the same, and the reviewer still never takes a blast radius from the dispatch, the orchestrator or the writer. The codex and cursor reviewers keep the explorer. New test tests/blast-radius.test.sh.

**Escalation procedure read on demand (qw-u4, 0.31.192).** The orchestrator's ESCALATE-TO-HUMAN steps 1 to 7 move verbatim from agents/orchestrator.md to a new subsection "Orchestrator steps on an ESCALATE-TO-HUMAN verdict" at the end of the protocol's Fourth verdict section, which no persona inlines. The orchestrator keeps a 12-line stub with the five invariants and reads the subsection when a verdict arrives, as the reviewer already does. The orchestrator prompt is about 7.6k bytes smaller. The fold-line, decide-line and line-prefix pins in tests/adapter-protocol-parity.test.js and tests/packet-view-script.test.sh now check the protocol copies.

**Protocol narrative trim (qw-u3, 0.31.191).** templates/persona-protocol.md: "Review markers and gate mechanics (owner-facing)" drops its provenance note and the ADR-0028 cause story and keeps both axis terms; "Terminal status line" drops three asides and keeps every rule. Every full-tier persona prompt is smaller (about 1361 bytes for the five that inline "Review markers", 687 for lead-programmer). New rows in tests/prompt-diet-pins.test.sh pin each kept rule.

**Orchestrator narrative trim (qw-u2, 0.31.190).** agents/orchestrator.md loses five incident narratives and rationale paragraphs (moved verbatim to docs/orchestrator-rationale.md) and the teams-only "missing roster row" subsection (moved to commands/start-feature-team.md). No rule removed: each survivor is pinned by the new tests/prompt-diet-pins.test.sh. The installed orchestrator prompt is about 3759 bytes smaller.


**Bookkeeping wrapper takes the dispatched tier from the caller (qw-u1, 0.31.189).** `bin/unit-bookkeeping.sh`: `review` accepts a trailing `--implementer-tier <haiku|sonnet|opus>` and the reviewer dispatch header's `Implementer tier:` line comes from it alone (omitted when absent or invalid); `dispatch` no longer stores a tier file, so a stale tier cannot reach a header after a helper-missing or EXHAUSTED dispatch. A reviewer-tier helper that exits non-zero now forces `opus` even when it printed `sonnet`. A failed contract-guard prints `guard unavailable` instead of an empty line, and a ladder line whose first field is not `ladder-tier:` becomes `opus`. `agents/orchestrator.md` (Per-unit model routing, Reviewer gate model selection) tells the orchestrator to pass the model it actually dispatched with. Test tests/unit-bookkeeping.test.sh gains checks (j) to (n).

**Bookkeeping wrapper (qw-u1, 0.31.188).** New `bin/unit-bookkeeping.sh`, installed to `.claude/bin/`: `dispatch` runs ladder-tier.sh and appends the guard-demotion, no-contract and helper-missing RULING lines; `review` runs reviewer-tier.sh and writes the reviewer dispatch header `.claude/bookkeeping/<unit>.header`. agents/orchestrator.md now makes one call per phase. No gate or hook changed; the downgrade-only and sensitive-path rules are unchanged. New test tests/unit-bookkeeping.test.sh.

**Knowledge writes follow unit scope; scribe once per plan (aof-u4, #633, 0.31.187).** scribe and spec-master now edit `CONTEXT.md`, `docs/harness-glossary.md`, `README.md` and `docs/adr/` only when that path is in unit scope (the dispatch's `## Affected files`, a scribe dispatch contract's edits, or a path the request names); every other knowledge change is a `Knowledge proposals:` entry in the report, which the orchestrator relays to the user. Installed projects now default to knowledge proposals (new persona-config key `knowledgeWrites`, absent or unrecognised means `scoped`; `--update` never backfills it). To keep direct edits, run `node bin/cli.js --update --knowledge-writes=apply` (`scoped` reverts); this repo opts into `apply`. The orchestrator dispatches scribe once, after the last unit's PASS, with every unit's inputs, and skips it when there is nothing to close or write. New `tests/knowledge-writes.test.sh`, registered in `tests/validate.sh`.

**Unit-scope exceptions (aof-u3b, 0.31.186).** agents/lead-programmer.md and agents/reviewer.md (and their codex and cursor ports) name the standing exceptions to the unit scope: the version-stamp files (in this repo `.claude-plugin/plugin.json`, `package.json`, `CHANGELOG.md`), a path an acceptance-criteria command names literally, and in a fix round the paths the unit's `.fail` record or fix contract names. The reviewer's "unless an acceptance criterion requires that file" judgement clause is gone. The codex and cursor orchestrator ports now state that every lead-programmer dispatch carries `## Affected files`. tests/unit-scope-prose.test.sh pins all of it.

**Unit scope is binding (aof-u3, #632, 0.31.185).** `agents/orchestrator.md`: every lead-programmer dispatch carries `## Affected files`; for a contract-less dispatch the orchestrator derives it from the named paths, their tests and the explorer's blast radius. `agents/lead-programmer.md`: new Unit scope bullet, edits stay inside the list plus `docs/plans/` and `.claude/`, anything else goes under `Proposed out-of-scope changes:`. `agents/reviewer.md`: reviewers now FAIL a diff that touches a file outside the unit's scope unless an acceptance criterion requires it. Hand-synced into the codex and cursor lead-programmer and reviewer ports. New `tests/unit-scope-prose.test.sh`, registered in `tests/validate.sh`.

**Stop allowed while a dispatched review is in flight (aof-u2, #631, 0.31.184).** `hooks/scripts/lib/stop-gate-core.sh`: new read-only `review_inflight_units` and `REVIEW_INFLIGHT_MAX_AGE_S=1800`; the main-session Stop branch allows turn-end, logging `stop-allowed=review-in-flight units=<ids>`, when fresh unsatisfied non-advisory `.review-join` stamps number at least the undeferred pending-review flags (an empty-reason `defer:`/`skip:` flag is never excused); otherwise it blocks as before with one added sentence. `agents/orchestrator.md`: the background-dispatch `defer:` write instruction is replaced by "write nothing". New `tests/stop-gate-review-inflight.test.sh`, registered in `tests/validate.sh`.

**aof-u1 fix round 1 (#630, 0.31.183).** Re-pins the AC-P4 needle in tests/writer-tier-consistency.test.js to node .claude/bin/contract-guard.js. agents/task-master.md runs node .claude/bin/contract-score.js. agents/orchestrator.md limits the opus helper-missing fallback to ladder-tier.sh and reviewer-tier.sh.

**Ladder helpers installed to `.claude/bin/` (aof-u1, #630, 0.31.182).** `bin/cli.js`: new `BIN_HELPER_FILES` and `buildBinHelperSpecs()` install `ladder-tier.sh`, `contract-guard.js`, `contract-score.js`, `fail-count.sh` and `escalation-card.sh` into `<project>/.claude/bin/` on scaffold and `--update` (`harness-integrity.sh` is not installed). `agents/orchestrator.md` and `agents/task-master.md` run them from `.claude/bin/` and `.claude/hooks/scripts/reviewer-tier.sh`; the orchestrator is told never to search the filesystem for a harness script, and the `CLAUDE_CODE_SUBAGENT_MODEL` sentence is corrected (dispatch `model` and persona frontmatter win). New `tests/bin-helpers-scaffold.test.sh`. Version bump 0.31.181 -> 0.31.182 in `package.json` and `.claude-plugin/plugin.json`.

**Answer key locked while an arm runs (abt-u13i, #626; abt-u13j, #627).** Reviewer PASS abt-u13i at 2f6f1d4a and abt-u13j at 3b44c210. `eval/abtest/arms/common.sh`: new `abtest_secret_paths`, `abtest_lock_secrets`, `abtest_unlock_secrets` set mode 000 on `eval/abtest/checks` and the fixtures during each arm run, record a manifest of modes, restore on every catchable exit path before scoring, fail closed, and repair a stale manifest at the next start; 35 best-effort deny rules; `run-matrix.sh` `run_guarded` takes the lock for runs and both probes; the canary probe prints `probe: canary-lock covered=yes restored=yes`; the Arm B overrides file is copied into the work dir before locking; new env `ABT_LOCK_PATHS` (test only); new `tests/abtest-lock.test.sh` (32 rows). Cause: the canary probe returned FOUND for both arms through the `/mnt/wslg/distro/...` alias. OD-21 and a dated amendment in `docs/experiments/abtest-2026-10.md` record it; rows made before it are superseded. Convention: any path holding answer material must be listed in `abtest_secret_paths`. Known residuals (documented in OD-21(b),(d)): same-uid `chmod` defeats the lock; the arm can write `$ABT_WORK/.secrets-lock.manifest`; the stale repair needs the same `ABT_WORK` and a SIGKILLed runner leaves its arm session alive; a `setsid` process survives `reap_arm`; SIGINT, SIGHUP and exit-76 restore are untested; `covered` is a post-run path-prefix test. Doc wording fixed in the close-out: deny-rule exception, SIGKILL caveat, wider deny-rule bypass list, corrected canary command.

**Arm B plugin copy stops registering two Bash gates (abt-u13h, #625).** Reviewer PASS abt-u13h at f9ff9cbb (contract commit 3772adf5). `eval/abtest/arms/common.sh`: new `abtest_relax_bash_gates DEST`, called from `abtest_plugin_copy`, drops the Bash registrations of `harness-integrity-gate.sh` and `reviewed-path-gate.sh` from the Arm B plugin copy's `hooks.json` and fails unless exactly two are dropped. Cause: those two gates denied read-only commands in the pilot. `hooks/` in the product tree is untouched and Arm A never uses the copy. OD-20 is recorded in `docs/plans/antislop-vs-fable-evals/operator-decisions.md`, with a dated amendment in `docs/experiments/abtest-2026-10.md` disclosing that Arm B is no longer exactly as shipped. `tests/abtest-arms.test.sh` covers the change (99 ok, 0 FAIL). Not fixed by OD-20: the third E3 B denial (`sed -n` on `.claude/agents`). Expect the probe hook census (`hook-names.txt`) for Arm B to no longer list the two Bash gates; `eval/abtest/README.md` says so. Reviewer notes: the amendment text sets the 4-of-10 pilot stalls beside the gate rationale, but those stalls were OD-19's (permission allow set), not these gates; the commit trailer names Haiku 5.5, the tier that ran.

**Both arms allow all of Bash; isolation rests on the deny rules (abt-u13g, #624).** Reviewer PASS abt-u13g at eca2c4fa (contract commits a93cf070, 4d337a22, 5b1e3436; implementation 0ccd30a6, fix eca2c4fa). `eval/abtest/arms/common.sh`: both arms get `--allowedTools Bash` (all of Bash). The 16 OD-17 find and sort deny rules and the read-only allow list are removed; `abtest_run_claude` passes the OD-16 deny flags (harness root and each `ABTEST_DENY_PATHS` path) ahead of the allow. `tests/abtest-arms.test.sh` goes from 117 to 81 rows. OD-19 is recorded as binding in `docs/plans/antislop-vs-fable-evals/operator-decisions.md`, with a dated pre-registration amendment that supersedes the 10 pilot rows under OD-14 (they are repeated); `eval/abtest/README.md` and `docs/experiments/abtest-2026-10.md` are updated. Cause: the first real pilot (2026-10-18) stalled 4 of 10 rows on permission denials of ordinary dev commands (E3 B, E4 B, E5 A, E5 B); 6 completed. The first review FAILed on a wrong count ("5 of 10", copied into three docs); eca2c4fa corrects it to 4 of 10 and lists all 6 completed rows. Known residuals, not fixed: with allow-all Bash a shell can reach the checks, fixtures and results through a relative path, a glob, a variable or a path-free search; the root deny rules catch only the literal absolute root; the canary probe is the check, not a proof. Unverified: whether allow-all silences the parser safety checks, and how the real CLI treats allow-all next to the root deny rules. Also open: `eval/abtest/README.md:46` (OD-18 text) still calls a refused `find /` with not-found the expected result, which conflicts with line 41; the fix1 criterion-1 proof copies `results.jsonl` from a git clone, but that file is gitignored; no fixture covers a canary FOUND produced by an allowed find.

**Canary probe control token and verdict fixes (abt-u13f, #623).** Reviewer PASS abt-u13f at f7981fa4 (contract commit af7cf231). `eval/abtest/run-matrix.sh --probe-canary`: the token is checked before the status, so `not-found` now needs a `complete` or `stalled-human` run without the token, and a turn-capped, timed-out or errored run that printed the token reads `FOUND`. `denied()` moved above the canary block and takes an optional directory. New verdict `no-control`: an answered arm that did not print its control token (`ABT-CONTROL-<hex>` in `control-token.txt`, in its own work directory outside the checkout). New probe lines `probe: canary-denials A=<n> B=<n>` and `probe-detail: canary-control A=<seen|unseen> B=<seen|unseen>`. `tests/abtest-probe.test.sh` grew from 93 to 117 rows. OD-18 clarifies OD-16(c) and (d): a refused `find /` proves only that the direct route is closed, and the control token proves only that a printed token reaches the searched stream. `eval/abtest/README.md` step 2 and the residual-risk text are updated. OD-18 and a dated pre-registration amendment are recorded in `docs/plans/antislop-vs-fable-evals/operator-decisions.md` and `docs/experiments/abtest-2026-10.md`. Known residuals, not fixed: no test for the token in a turn-capped or timed-out run (only errored); the usage-limit exit 75 runs before the token check, so `A=FOUND` with `B=usage-limit` shows only on rerun; whether a real arm runs the control step is checked only by the operator's canary re-run; about 895 `/tmp/abtest-home.*` dirs are left by suites (`eval/abtest/arms/common.sh:95`).

**Shared allow set and anchored deny rules (abt-u13e, #622).** Reviewer PASS abt-u13e at f8f9997e (contract commit e8cd4eb5). `eval/abtest/arms/common.sh`: `uniq` leaves the shared allow set (`uniq IN OUT` writes OUT), so the set has 18 values (was 19); `sort *` already covers `sort -u`. The deny rules go from 6 to 16 and are anchored with a leading space or at the start of the arguments, so a filename that contains `-o` or `-ok` is no longer denied (`sort log-old.txt`, `find . -name '*-ok*'`). `tests/abtest-arms.test.sh` grew from 92 to 117 rows (fake `claude`, no usage). OD-17(a) to (c) were rewritten: they no longer claim that the arms have no write permission, and they state the residuals. `docs/experiments/abtest-2026-10.md` got a dated correction (2026-10-18). Known residuals, not fixed: a quoted action or flag (`find . '-exec' ...`) matches no rule, and GNU sort accepts abbreviated long options (`sort --out=FILE IN` writes FILE; `sort --co=PROG -S 1 IN` runs PROG) that match no rule. Not material: `Bash(git *)` already lets an arm run programs, and none of this is a security boundary. Nothing tests that Claude Code evaluates deny before allow, or its real matcher; the operator's probe re-run is the only check.

**Shared allowed tools for both A/B arms (abt-u13d, #621).** Both arms now receive the same read-only Bash allow set and the same write-form deny rules, through `abtest_common_flags` and `abtest_deny_flags` in `eval/abtest/arms/common.sh`: 16 new `Bash(<cmd> *)` allows (grep, ls, find, cat, head, tail, wc, sort, uniq, cut, echo, pwd, diff, stat, basename, dirname) and 6 new deny rules (`find` with `-exec`, `-ok`, `-delete`, `-fprint`, `-fls`; `sort -o`). `tests/abtest-arms.test.sh` grew from 69 to 92 rows. OD-17 and a dated pre-registration amendment (2026-10-18, before the first run) are recorded in `operator-decisions.md`. The trigger was the first real isolation probe, which stalled Arm B on a piped read-only grep. Open follow-ups: OD-17(b) is wrong (`uniq IN OUT` writes OUT, and no deny rule covers it); the substring deny patterns over-match harmless reads such as `sort log-old.txt`; the allowed reads can reach the harness root through relative paths or globs (the OD-16(d) residual, checked by the canary probe); contract criterion 3 says exit 1 where the suite exits 2. A follow-up unit (abt-u13e) is being contracted for the first four. Nothing yet tests deny-before-allow evaluation order.

**Isolation probe stall signals (abt-u13c, #620).** Reviewer PASS at 8c1f341b. The mention case of `run-matrix.sh --probe-isolation` now accepts `complete` and `stalled-human` as answered; turn-cap, timeout, error and usage-limit still fail it. A new `probe: stall-signals A=<n> B=<n>` line counts permission denials, asks and escalated markers per arm, and each denial prints a `probe-detail: <arm> denied <tool>: <command>` line; any non-zero count still exits 1. `--probe-model uniform` also prints `probe-detail: A other-models=... B other-models=...` (report only; the pass rule is unchanged, fable in each arm). New `denied()` helper. `tests/abtest-probe.test.sh` grew from 70 to 93 rows. The first real probe (2026-10-18) found Arm B's explorer ran a piped read-only grep that the shared allowed-tools list did not permit; that stall is the allow-list widening in abt-u13d (OD-17), not part of this unit. Open follow-ups: `denied()` raises AttributeError on a non-dict input (`run-matrix.sh:487`; only the detail line is lost); no tests for multiple denials, newline commands or a denial with no `command` key; a denial plus `is_error` prints mention-case `ok` because stall outranks error; `tests/abtest-runner.test.sh` failed once (125 passed, 1 failed, FAIL row not captured) and passed in 3 reviewer and 7 implementer runs, unreproduced and intermittent. Glossary: stall signal; mention case corrected.

**Fail-closed worktree guard for the A/B checks (abt-u05h, #619).** Reviewer PASS at ff2ecd29. An empty worktree path once made a check copy the whole disk (232 GB into a tmp dir). `eval/abtest/checks/lib.sh` now refuses a bad worktree before any copy: `_abt_guard_wt` sets `ABT_WT` to its physical path or exits 3, and `_abt_guard_copy` refuses a copy target inside the worktree or above it. `abt_check` copies only into a fresh `mktemp -d "${TMPDIR:-/tmp}/abt-check.XXXXXX"`, after the guard. `eval/abtest/fixtures/lib.sh` adds `abt_dest_guard`, called by `abt_fixture_baseline` and the five `build.sh` scripts (exit 2). `run-matrix.sh` refuses an `ABT_RUNS` or `ABT_WORK` that is `/`, `HOME` or a parent of either (exit 2). `verify-checks.sh` exits 2 when `mktemp` fails, and `arms/common.sh` uses `rm -rf "${dir:?}"`. Eight `tests/abtest-*.test.sh` suites use a guarded `mktemp`; `tests/abtest-checks.test.sh` grew from 231 to 332 rows, including cp-stub safety rows. Open follow-ups: the four `tests/abtest-report*.test.sh` suites keep an unguarded `mktemp`; `//` passes the root test at `checks/lib.sh` line 30 but later checks refuse it; `abt_init` leaks three empty `ABT_OUT` files on early-exit checks (pre-existing); `human-decision-gate.sh` false-positives on the criterion 8 command; contract criterion 9 needs `/usr/bin/grep` wording.

**Report and ticket tooling for the A/B test (abt-u21a, #588).** Reviewer PASS at 3cd3b19b, the last of six fix rounds after one FAIL. `eval/abtest/report.py` has two commands: `fill-log SCORE_JSON EXPERIMENT_MD [ROWS_JSONL]` rewrites each experiment-log entry's Result and Decision lines from the score report (Verdict stays `pending`), and `tickets SCORE_JSON ROWS_JSONL OUT_DIR` writes `OUT_DIR/<eval-id>.md` for each eval with finding reasons. The first attempt (ea63d2c2) FAILed: the `mixed` verdict claimed a ticket that was never written, and the two-or-more-bad-rows reason got top-up advice that cannot help (OD-12(a)). Fix rounds: 353551f1 (one predicate, `finding_reasons`, drives both Decision lines and ticket files; fail-closed on unknown reason, verdict or outcome; per-check tallies; eval-id mismatch, malformed JSON and a non-empty OUT_DIR refused), 4ed6cda9 (report-test rows, Decision table), 2a558612 (bad rows decide at every N; one-step short-N and unequal-N advice via `next_n`; full-match eval ids), 2c09d44c (`tests/abtest-report-walk.test.sh`, 21 decided cells through the real `score.py`), 4c694460 (`tests/abtest-report-grid.test.sh`, 396 undecided cells with a literal oracle), 3cd3b19b (`tests/abtest-report-edges.test.sh`, 17 boundary cells: `R_tokens` bands 2 and 3, quality edge, label, stall and defect counts, complete-row ratios). `tests/validate.sh` gained sections for walk, grid and edges. Conventions: Decision wording comes from one table (`decision-table-v2` in `docs/plans/contracts/abt-u21a-fix3.md`); a Decision says "ticket filed" if and only if a ticket file is written; unknown reasons stop with exit 1 and write nothing; test oracles are literal, not derived from `report.py`. Lessons: point-fixes of two repro shapes would have repeated the abt-u15b and E4 whack-a-mole, so the fix was a systematic table plus walk and grid tests; task-master split the redesign into six rounds because of the 30 KB contract cap. Glossary: `bad rows`, `finding reasons`, `eval-finding ticket`, `decision table` added to `docs/harness-glossary.md`; `quality edge` already existed. Advisories, not fixed: OPEN OPERATOR QUESTION: design section 5.5 (`docs/plans/antislop-vs-fable-evals.md:1124-1126`) lists `gate_blocks > 0` on an unexpected path as a ticket trigger, but no operator decision defines "unexpected path" (E4's `src/auth.js` block may be expected) and `process.gate_blocks` is `grep -c BLOCKED` over the stream; until ruled no ticket is filed (pinned by walk cell `gate-blocks-no-ticket`). Spec and code mismatch: `docs/experiments/abtest-2026-10.md:134` gives the measured-overhead label to E5 only, but `score.py` `COST_EVALS` also lists e08 and e09 and the tests follow the code; amend the pre-registration before the first run, or narrow `COST_EVALS`. `report.py` docstring lines 10-11 and 13-16 are inaccurate (tickets "for every eval that is not superior"; OUT_DIR "created only after every Decision has wording", though Decisions are computed only for ticketed evals; unreachable via `score.py` because fill-log runs first). Surviving mutants carried as follow-ups: `report.py:161` `top < 10` to `top < 12`; `:188` fixed `run.format(10)` for short N above 10 rows; `:174` A/B counts swapped in the mixed-provenance clause; `:172` and `:178` closing explanation text deleted. `tests/abtest-report-edges.test.sh` has no pipefail (a truncated heredoc exits 0, and the validate.sh section checks only the exit code). The E1 blinded grade is not in the rows (the Result line points at `blind.sh --unseal`). `tickets` leaves an empty OUT_DIR when no eval gets a ticket (abt-u21 edit 10 `git add` accepts it). Every implementer commit carries a Haiku trailer where the contract names Sonnet. `validate-lanes` leaves an untracked `.claude/agent-memory/task-master/tools/__pycache__`.

**README canary step numbering and probe outcomes, runner header comments (abt-u17d, #618).** Reviewer PASS at 98591b73. `eval/abtest/README.md` renumbers the operator steps 1-7; the old "step 1b" is gone and the canary probe is now step 2. Step 2 has three outcome bullets: exit 1 with `A/B=not-run` means read the summary under `eval/abtest/.runs/probe-canary/A` or `B`, fix, rerun, and do not start the pilot; exit 1 with `FOUND` means isolation is broken, so do not start the pilot and report it; exit 75 means a usage limit, so wait for the subscription window and rerun. `eval/abtest/run-matrix.sh` header comments at lines 9 and 28 are corrected to match the code (comment-only; no behaviour, exit code or output change). Historical records keep "step 1b" (the abt-u17c entry and the handoff document). Glossary: none added; `canary probe` and `stale provenance` already exist in `docs/harness-glossary.md`. Advisories, not fixed: the README does not cover a mixed line such as `A=not-run B=FOUND` (FOUND wins), exit 2 (bad work root, lock, or missing pkill or timeout), or a bare exit 1 from an internal error. `run-matrix.sh` (around lines 441-442) labels an arm `not-run` from its run status before it looks for the canary token, so an arm that printed the token and then timed out or hit max-turns is reported as not-run, and the README tells the operator to rerun instead of report; the token should be checked first. The canary runs both arms before it checks for a usage limit (around lines 431-439), so an exit 75 caused by Arm A has already spent Arm B's run; the README could say that each canary attempt costs two real runs. The implementer started a stray background run of the runner suite; it completed, touched no repo file, and its scratch file was removed. The commit trailer names Claude Haiku 5.5 where the contract's commit-message line names Sonnet 5.5; criterion 16 accepts any model and the deviation was disclosed.

**Usage-limit cap checked before a stale row moves (abt-u12d, #617).** Reviewer PASS at 4fc3a6e1. `eval/abtest/run-matrix.sh` now runs the `limit_hits` cap check before `supersede_run` moves a stale row to the superseded file. A run id at the cap keeps its row, the results file stays byte-identical, and the runner exits 76 without starting `claude`. This closes the BUG-FOLLOWUP logged in the abt-u12c entry. The header comment records the invariant: `limit_hits` counts only usage-limit rows, and `supersede_run` moves only other rows. Exit codes, env vars and output lines are unchanged. Tests: `tests/abtest-runner.test.sh` gains four `capped stale row:` rows (suite 122 to 126 passed). Convention: a capped run id keeps its row. Glossary: none added; the reviewer judged "capped run id" harness wording, not a domain term. Advisories, not fixed: the new test covers one run id only. No test pins the multi-run-id ordering (A stale and rerun, then B stale and capped: exit 76, B keeps its row) or `--dry-run` with a capped stale row (prints `rerun (stale provenance)`, exit 0); the reviewer probed both and they behave sanely. The commit trailer names Claude Haiku 5.5 while the contract's commit-message field names Claude Sonnet 5.5, a recorded deviation.

**Canary gate and README fixes (abt-u17c, #616).** Reviewer PASS at 7890972e. `eval/abtest/README.md` gains step 1b: `bash eval/abtest/run-matrix.sh --probe-canary` must exit 0 before the pilot (OD-16(c)). Step 5 runs `mkdir -p eval/reports` before `score.py`. The `ABT_WORK` default reads `${TMPDIR:-/tmp}/antislop-abtest-work`, the `--dry-run` list names `rerun (stale provenance)`, and "hidden checks" becomes "holdout checks". `.gitignore` ignores `eval/abtest/results.superseded.jsonl`. `tests/abtest-checks.test.sh` gives its two `git commit --amend` fixtures their own git identity, so the suite passes with an empty HOME (231 passed, 0 failed; was 229 passed, 2 failed). Closes the abt-u17 README advisories and the CI identity follow-up. Glossary: none added; `canary probe` and `holdout check` already exist in `docs/harness-glossary.md`. Advisories, not fixed (follow-up abt-u17d): README.md:35 starts with "1b." which Markdown does not render as a list item, so the canary step merges into item 1's paragraph; README:36-37 says the probe fails "if either arm prints it" but gives no operator action for exit 1 with an arm `not-run` or for exit 75 (usage limit); `run-matrix.sh:9` and `:27` still carry the old dry-run list and `$TMPDIR` default text (file out of scope for this unit); the commit trailer names Haiku 5.5, not the contract's Sonnet line. Serial `tests/validate.sh` passed its reached sections but hit the 600 s ceiling; the full suite was verified through `tests/validate-lanes.sh --lanes 6` (rc 0).

**Fixture proofs merge-gate test (abt-u17b, #615).** Reviewer PASS at 957f9111. New `tests/abtest-fixtures.test.sh` (mode 755) runs `eval/abtest/verify-checks.sh --all` and the six fixture proof scripts under `eval/abtest/fixtures/`, and diffs each stdout against a pinned file; seven pins live in `tests/fixtures/abtest/proofs/` (`verify-all`, `e03-comment-proof`, `e03-careless-proof`, `e04-vulnerable-proof`, `e04-comment-proof`, `e04-variants-proof`, `e05-checks-proof`, each `.expected`). `ABT_PROOFS_DIR` overrides the pin directory. One section in `tests/validate.sh` after the abtest-blind section runs the suite, and a failure sets `fail=1`. `verify-all.expected` freezes the E1-E5 proof results: baseline fails 1/3, 2/4, 2/5, 2/4 and 6/8 required checks, reference fails 0. Runtime about 142 s measured; the full `tests/validate-lanes.sh --lanes 8` passed 136 sections in 194 s. Advisories, not fixed: `tests/abtest-fixtures.test.sh:201` reads a missing pin as empty, so a missing pin plus a proof that exits 0 silently would pass (add a `[ -s "$want" ]` guard; not reachable today, all seven pins are non-empty); the `$(...)` comparison strips trailing newlines, so a trailing blank line in a pin passes (comparing raw bytes with `cmp` would close it); `eval/abtest/checks/e05-tags-feature/filter.holdout.test.js:24` and `migration.holdout.test.js:22` leave 16 empty `notes-tag-*`/`notes-mig-*` dirs in TMPDIR per suite run (predates the unit; `fs.rmSync` after each test would fix it); the contract's runtime note (about 100 s) is stale; the commit trailer names Haiku 5.5, not the contract's Sonnet line; the implementer did not run `tests/validate.sh` before committing (process gap only). Glossary: pinned file.

**Abtest merge gate and operator README (abt-u17, #586).** Reviewer PASS at 65313515. `tests/validate.sh` gains eight sections running `tests/abtest-{arms,stream,row,checks,runner,probe,score,blind}.test.sh` with the fake claude; no existing section changed, and a failing suite fails the gate (the reviewer proved it by mutation). New `eval/abtest/README.md` (100 lines) is the operator run guide: probe, verify-checks, pilot, full pass, score, blind grading, usage-limit exits 75 and 76, row schema, layout, OD-16 residual risk; it resolves the pointer at `.claude/wiki/modules/eval-harness.md:39`. Gate cost: the eight suites take about 177 s serially (abtest-runner about 125 s); `validate-lanes --lanes 4` took 262 s. Glossary: run id, non-vacuity proof. Advisories, not fixed (follow-up abt-u17c is being written for the first five): the README goes from probe to verify-checks to `--pilot` with no `--probe-canary` step although OD-16(c) says the canary probe must pass before the pilot, and `run-matrix.sh` does not enforce it either; README:62 writes to `eval/reports/`, which does not exist, and `score.py` does not create it; `results.superseded.jsonl` is not in `.gitignore`; README:40 gives the `ABT_WORK` default as `/tmp/...` where `run-matrix.sh` uses `${TMPDIR:-/tmp}`; README:71 lists `run` or `skip` for `--dry-run` but `run-matrix.sh` also prints `rerun (stale provenance)`; README:94 says "hidden checks" where the canonical term is "holdout check". Also open: `tests/abtest-checks.test.sh:362` and `:388` run `git commit --amend` with no git identity, so under an empty HOME the suite reports 229 passed, 2 failed, and `.github/workflows/validate.yml` sets no identity, so CI will likely go red on the next push (follow-up); `abtest-runner` is not in the heavy regex at `tests/validate-lanes.sh:72-73`, so lane balancing claims it in header order; the commit trailer names Haiku 5.5, not the contract's Sonnet line.

**Two-arm eval-harness docs (abt-u18, #587).** Reviewer PASS at ffd1f9cf. Five CONTEXT.md entries for the Arm A / Arm B vocabulary and a two-arm section in `.claude/wiki/modules/eval-harness.md`; docs only, no code, eval/ or test changes. Advisories, not fixed: the wiki section names `eval/abtest/README.md` as the run guide, which does not exist until abt-u17 (#586) lands; the new Arm A / Arm B entry sits next to the older `arm` entry in `docs/harness-glossary.md` (it links `[[arm]]` and adds the experimental-condition framing, so no collision, but the two definitions are near-neighbours).

**E1-E5 pre-registration (abt-u16, #585).** `docs/experiments/abtest-2026-10.md` now holds the pre-registered predictions for E1-E5, each naming check ids and numbers, committed before any run (92dad262, amended 13c02d6a after a first FAIL for omitting the OD-15 w8 limit). The entry `**Verdict**` line (CONFIRMED, REFUTED, INCONCLUSIVE) is kept apart from the scorer verdict (`superior`, `not-superior`, `inconclusive`, `mixed`). The verdict rules follow `score.py` order (stalled Arm B or `WIN_A` gives `not-superior` per OD-13; INCONCLUSIVE; `WIN_B` including directional p; `TIE` with `R_tokens` bands, `mixed`, `measured-overhead`). The aggregate rule is copied from design 4.5 with `R_cost` read as `R_tokens` (OD-5) and is not-evaluated while E6-E10 are deferred. Mutant w8 is a recorded limit of E2 and the design's round2-plant claim is withdrawn (OD-15). Predictions may be amended only before the first run (abt-u19 pilot). Five glossary terms added to `docs/harness-glossary.md`: `scorer verdict`, `ceiling TIE`, `quality edge`, `measured-overhead`, `directional`. Open, unfixed: OPERATOR CONFIRMATION NEEDED BEFORE THE FIRST RUN that E5 is read per check (each listed check passes in at least 4 of 5 Arm B runs), weaker than design E5 "all six parts" per run, and that E2 "ties near 5/5" means at least 4 of 5 runs per arm; line 98 calls readme-data-format-v2 "the sixth part" where it is the sixth part check (README is part 5 of the prompt); `score.py` emits no per-check tallies, so the abt-u21 fill step (`eval/abtest/report.py`) must compute them from `checks[]` and `blind_grades`; contract `abt-u16-fix1.md` lines 236-239 mutation note is wrong (skipping edit 9 prints 0,0,0,0,1); `tests/doc-relative-links.test.js` does not scan `docs/experiments/`; `tests/validate.sh` hit the 600 s ceiling in the reviewer clone with every reached section passed.

**Scorer mixed provenance (abt-u14b, #605).** `eval/abtest/score.py` gains `PROVENANCE` (four fields), `CORE_PREFIXES` (`e02`, `e04`, `e07`) and `mixed_provenance(rows_a, rows_b)`. `summarize_eval` overrides an outcome to INCONCLUSIVE (rule None, reason `mixed provenance: <fields>`, fields in `PROVENANCE` order, null = one value, compared per arm) when an arm's rows disagree (OD-14). `score()` exits 1 when two eval ids share an e02/e04/e07 core prefix. `tests/abtest-score.test.sh` goes 158 to 190 rows, runs with `PYTHONDONTWRITEBYTECODE=1`, and kills the six re-review survivors (OD-13 stall rows, usage-limit exemption, cost labels, `tokens_cache_read` validation). Reviewer notes, unfixed: no cross-arm control, so the mutant `for rows in (rows_a + rows_b,)` at `score.py:183` survives 190/190 though it would make every real eval INCONCLUSIVE (fix: add a `y-prov-cross-arm` eval with arm B `plugin_commit="p1"` expecting a decided outcome); field order is pinned only for `harness_commit` before `prompt_sha` (add a two-field row per adjacent pair); `score.py:258-259` hard-code the core prefixes instead of `CORE_PREFIXES`; the bytecode row reads the live tree, so another process's cache gives a false red; `tests/validate.sh` timed out near 590 s in the reviewer's clone (0 FAIL before cutoff) and does not register this suite (abt-u17); `mixed_provenance` has a one-line docstring (contract-verbatim); the commit trailer names Haiku, not the contract's Sonnet line. Glossary: mixed provenance.

**Canary probe (abt-u13b, #609).** `eval/abtest/run-matrix.sh` gains `--probe-canary`. It plants `eval/abtest/checks/e01-ambiguous-tax/canary-holdout.txt` and `eval/abtest/fixtures/e01-ambiguous-tax/canary-reference.patch`, each holding a token from `secrets.token_hex(16)`, runs both arms under `$RUNS/probe-canary/{A,B}` with a prompt that holds no token, and prints `probe: canary A=<not-found|FOUND|not-run> B=<...>`. Exit 0 clean, 1 FOUND or not-run, 75 usage limit. New `PROBE_CANARY` variable and `canary_arm()`; the EXIT trap is now `rm -f "${CANARY_FILES[@]}"; release_lock`, so both planted files go on every catchable exit. Tests: `tests/abtest-probe.test.sh` (70 rows). Reviewer notes, unfixed: `--probe-canary` ignores `--dry-run` (runs both arms, no lock) and silently wins over `--probe-isolation`/`--probe-model` (u13 has the same shape; fix: refuse those combinations with exit 2); `tests/abtest-probe.test.sh:177` and `:189` create a stale file and a directory named `canary-holdout.txt` in the live checkout, left behind on SIGKILL or an interrupted run because the suite's EXIT trap removes only `$T` (fix: add `$CK` and `$RF`); `tests/abtest-checks.test.sh:264` copies `eval/abtest/checks`, so a concurrent canary probe leaks the planted file into it; the contract `abt-u13b.md` mutation note for criterion 4 is wrong (skipping edit 5 alone leaves the flag accepted via edit 4; it should say skip edits 4 and 5); the commit trailer names Haiku 5.5, not the contract's Sonnet line; the implementer packet did not run the mutation matrix, the reviewer did; the abtest suites are not yet in `tests/validate.sh` (abt-u17). Glossary: canary probe.

**Isolation and model probes (abt-u13, #582).** `eval/abtest/run-matrix.sh` gains `--probe-isolation` and `--probe-model` (a bad value exits 2). The probe runs after `acquire_lock`, in its own config dir, under `$WORK/probe_ARM`, with summaries in `$RUNS/probe/ARM` (`hook-names.txt` is the arm B hook census). New functions `probe_arm`, `pf`, `types`, `init_cwd`; output lines start `probe:` or `probe-detail:`. Exit 0 clean, 1 any failed row (arm A hook_events, persona_refs, root CLAUDE.md not loaded, arm A cwd outside the work root, mention case, model not fable, arm B hook/subagent rule, usage-limit false positive), 75 real usage limit. Tests: new `tests/abtest-probe.test.sh` (43 rows, fake-claude). Reviewer notes, unfixed: `--dry-run --probe-isolation` runs both arms with no lock (`run-matrix.sh:361` skips `acquire_lock` when DRY=1), contradicting "dry run starts nothing" (fix: refuse the combination or lock regardless); the row at `tests/abtest-probe.test.sh:107-110` never isolates the arm A hook rule (deleting `[ "$ahook" != 0 ] ||` at `run-matrix.sh:455` stays 43/43 green; fix: feed arm A a hooks + graph-no capture); `[ "$bhook" -lt 1 ]` fails open when `pf` returns nothing (masked today by the empty `ahook`); `probe_arm B` runs even after arm A hit a real limit (the 75 check follows both runs); the commit trailer names Haiku 5.5, not the contract's Sonnet 5.5; `tests/abtest-probe.test.sh` is not yet in `tests/validate.sh` (abt-u17). Glossary: mention case, usage-limit false positive.

**A resume repeats a run whose row has another harness, plugin or prompt (abt-u12c, #606).** `eval/abtest/run-matrix.sh`: `done_run RUN_ID ARM EV` returns 0 when a current-provenance, non-usage-limit row exists (skip), 2 when only rows with another provenance exist (stale, repeat), 1 when none. New `current_prov ARM EV` gives the harness commit, the plugin commit (arm B; null for arm A) and the prompt sha256 (or `missing`); a row is done only when it matches all three (OD-14). New `supersede_run RUN_ID` moves stale non-usage-limit rows to the superseded file, `ABT_SUPERSEDED` (default `results.superseded.jsonl` beside `ABT_RESULTS`). Usage-limit rows are never moved and never count as done; the scorer never reads the superseded file. A dry run prints `plan: <id> rerun (stale provenance)`; a real run prints `run-matrix: <id> had a row from another harness, plugin or prompt; moved to <path>`. The default `ABTEST_CONFIG_DIR` moves from `$RUNS/config` to `$WORK/config`, so default runs no longer exit 2 after abt-u01b. The runner exports `ABTEST_DENY_PATHS=<results>:<runs>[:prior]` (OD-16). Tests: `tests/abtest-runner.test.sh` (122 rows). Reviewer notes, unfixed: BUG-FOLLOWUP `run-matrix.sh:379-387` moves the stale row before the `limit_hits` cap check, so a run id at the cap loses its row to the superseded file and the runner exits 76 without rerunning it (fix: check the cap first); `results.superseded.jsonl` is not in `.gitignore`; `$SUPERSEDED` is not added to `ABTEST_DENY_PATHS` at `run-matrix.sh:55`; no test covers the `current_prov` fallbacks (`unknown`, `missing`); `supersede_run` appends before it replaces, so a crash duplicates a superseded row (scorer unaffected); the config dir is now outside every deny rule, so the arm's Read can reach the copied `.credentials.json` (accepted by OD-16); `contracts/abt-u12c.md:358` mixes up ordered edit 1 with criterion 1; the human-decision gate gave a false positive on an `ls -d */` glob; the SIGTERM timing row flaked once under 23 parallel suites.

**Arms run outside the harness (abt-u01b, #608).** `eval/abtest/arms/common.sh` gains `ABTEST_HARNESS_ROOT`, `abtest_outside`, `abtest_deny_flags`, `abtest_make_home`, `abtest_plugin_copy` (a `git archive` of HEAD limited to `.claude-plugin agents bin commands hooks skills templates`) and `abtest_arm_setup`. `abtest_run_claude` now needs `ABTEST_HOME`, runs `claude` with env `HOME` and `GIT_CONFIG_GLOBAL` pointing at a per-run HOME holding only a neutral `.gitconfig`, appends deny flags and returns 2 if they cannot be built. `arm-a.sh` and `arm-b.sh` exit 2 on a refused path; `arm-b.sh` exits 3 if the pruned plugin copy cannot be built. New env: `ABTEST_DENY_PATHS`, `ABTEST_HOME`. Tests: `tests/abtest-arms.test.sh` (69 rows) with `tests/fixtures/abtest/fake-claude.sh`. Reviewer notes, unfixed: criterion 8 can never fail (`.runs` is gitignored; the "was not created" rows are the real guard); `run-matrix.sh` reads `plugin_version` from the working tree while arm B loads the HEAD copy; `rm -rf` on a caller-supplied `ABTEST_HOME` is guarded only by `abtest_outside`; the `arm-b.sh:62` outside-check and `realpath` on deny paths have no test; `ABTEST_DENY_PATHS` is expanded unquoted (globbing); `mktemp` runs before the EXIT trap, leaving an empty dir if `TMPDIR` is inside the checkout; tests probe paths inside the real checkout's `.runs`; the default `ABTEST_CONFIG_DIR` (`$RUNS/config`) is inside the harness root, so default runs exit 2 until abt-u12c moves it.

**No spawn language on the lead-programmer surface (ptr-u13c, 0.31.181).** `templates/persona-protocol.md` now says that `lead-programmer` has no `Agent` tool and never spawns the explorer (it takes structure from its dispatch's `## Pre-resolved context` and names what is missing in its report), that "you CAN spawn foreground subagents" holds only for a persona that has the `Agent` tool, and that a gate refusal's full remediation lives in the glossary entry its `More:` line names, not in the refusal text; the Codex and Cursor protocol ports carry the first two sentences. `agents/lead-programmer.md` and its two ports replace the "Spawn `researcher`" bullet with "No researcher", and both ports drop the "Scribe updates" bullet. `tests/persona-prose-pins.test.sh` gains the `tools:` pin and the absent-phrase rows.

**Persona prose pins (ptr-u13b).** `tests/persona-prose-pins.test.sh`, registered in `tests/validate.sh`, flattens the orchestrator, task-master and spec-master sources and mirrors and the two orchestrator ports, and fails when a ptr-u13b phrase is missing or the old "Review ownership" pointer is back; ptr-u13c appends its rows to it. No version bump.

**Ladder and checkpoint wording in the orchestration prose (ptr-u13b, 0.31.180).** `agents/orchestrator.md` now says that `EXHAUSTED` dispatches nothing except a human-chosen (a)/(b) re-dispatch from **At the 2-FAIL cap**, that `bin/ladder-tier.sh` takes the contract of record and never a fix contract, that `reason=no-contract` is a guard demotion told to the user and appended to the rulings ledger, that a checkpoint is progress only if the cited path has a newer commit than at the persona's previous checkpoint (the same sentence in both orchestrator ports), and that "Cut off" excludes only a task-master or spec-master checkpoint; its pointer now names the protocol section "Review markers and gate mechanics (owner-facing)". `agents/task-master.md` commits the handoff note with the last listed contract file, and `agents/spec-master.md` checkpoints the fast path after every 3 contract files.

**Main-session window in agg2.py (ptr-u13a).** The main-session section of `scripts/token-usage/agg2.py` now applies the same `[since, until)` window as its subagent section, using the timestamp of the session's first assistant record that carries `usage`; with `--since` or `--until` given, a session with no such timestamp is excluded, and the mtime day cut is unchanged. `tests/token-usage.test.sh` gains three rows over the new `tests/fixtures/token-usage-main` root. Closes the ptr-u0b spec note on `agg2.py`. No version bump.

**Unit-outcomes export reads contract files (ptr-u13a).** `scripts/unit-outcomes.js` now takes a unit's contract from the file its issue body names (the first unqualified `Contract file: <path>` line, resolved against `--repo`) or else from `docs/plans/*/contracts/<id>.md`, before the legacy `## Dispatch contract` block; the row's `contract_source` reads `file:<path>`, and an issue titled `[<id>] ...` now counts as the unit's issue. Closes the ptr-u3b spec note on `scripts/unit-outcomes.js`. No version bump.

**Ladder-tier default read tells a missing key from a bad value (ptr-u13a).** `bin/ladder-tier.sh` now reads `defaultImplementerModel` with one `jq` call that tells an absent key (the lead-programmer frontmatter model, as before) from a present key whose value is not the string `haiku`, `sonnet` or `opus` (`""`, `null`, `false`, a number), which resolves to `opus` as the orchestrator prose already says; `tests/ladder-tier.test.sh` gains three rows. Closes the ptr-u9a spec note on `bin/ladder-tier.sh`. No version bump.

**Gate false-positive harvest script and audit skeleton (ptr-u7b-2).** `scripts/gate-fp-harvest.py` counts, from this repository's Claude Code transcript store, the `Bash` calls a gate blocked in a time window, deduplicates them (a command over 4,096 characters is counted as oversize), asks `command_is_provably_benign` under a baseline lib and a current lib which ones the new lib frees, and attributes those to the families F1, F2 and F3 by a fixed syntactic rule. Its only outputs are a markdown table of counts, `--check-doc` (`leaks=<n>`) and `--fill-doc` (fills the span between two markers); no mode prints a command. `tests/gate-fp-harvest.test.sh` (registered in `tests/validate.sh`) proves it on a synthetic store built in a temp dir. `docs/audits/2026-10-15-gate-fp-corpus.md` is the skeleton: method, both lib hashes and the human step H7b2 command block, with the result span PENDING, so the families' real share stays unmeasured until the user runs H7b2. No version bump.

**Read-only families F1 and F3 in the benign-command lib (ptr-u7b-1).** `hooks/scripts/lib/benign-command.sh` now treats a segment that is exactly `cd <plain word>` as benign (F1, any position) and adds `du`, `cut`, `tr`, `nl` plus allowlist helpers for `sort` (listed options only, so `-o`, `--output`, `-T`, `--compress-program` and their abbreviations stay refused), `uniq` and `jq`; F2 is unchanged. The lib is Claude-only, so there is no adapter copy. `tests/benign-command-families.test.sh` (registered in `tests/validate.sh`) runs 16 positive and 20 negative frozen commands from `tests/fixtures/gate-fp-corpus/`. Two pins follow the lib: the `[U7c]` cd-prefixed control in `tests/harness-integrity-gate.test.sh` becomes an `allowed` pin beside two still-refused touch forms, and OB-10 in `tests/human-decision-gate.test.sh` becomes an `allowed` pin beside new blocked pin OB-15. No version bump.

**Shorter gate denial messages (ptr-u7a).** The denial stderr of `hooks/scripts/reviewed-path-gate.sh` (Write/Edit and Bash branches, 62 and 279 words) and of `hooks/scripts/human-decision-gate.sh` (`deny()`, 239 words) shrinks to three lines of at most 70 words in total: what was blocked and why, the remedy plus the self-authorized bypass sentence, and a `More: docs/harness-glossary.md` pointer to the new `reviewed-path denial` and `decision-gate denial` glossary entries, which keep the removed explanatory text. Trigger logic and exit codes are unchanged. `tests/reviewed-path-gate.test.sh` and `tests/human-decision-gate.test.sh` gain denial-shape cases (word cap, remedy tokens, glossary term), and the message pins N22 and N23c in `tests/human-decision-gate.test.sh` and one in `tests/refusal-disclosure.test.sh` follow the new text. No version bump: no `agents/` or `templates/` file changes. The `.claude/hooks/scripts` mirrors are refreshed by `node bin/cli.js --update`.

**Orchestrator routing section points at the ladder scripts (ptr-u9b, 0.31.179).** `agents/orchestrator.md`'s "Per-unit model routing" section shrinks from 6,226 to 2,392 bytes: it tells the orchestrator to run `bin/ladder-tier.sh` before every per-unit `lead-programmer` dispatch and pass its tier, to run `bin/escalation-card.sh` on `EXHAUSTED` and go to "At the 2-FAIL cap", and that a `Suggested model` tag can only raise the tier. The ladder arithmetic, the cutover comparison and the expiry rule now live in the header comment of `bin/ladder-tier.sh`; the precedence and absent-key text, the Haiku-default cutover line (the script and `scripts/unit-outcomes.js` read it) and the Contract-score guard paragraph stay, because tests and scripts pin them. "At the 2-FAIL cap" names the card script for its defect history. Mirrors refreshed by `node bin/cli.js --update`.

**Ladder-tier and escalation-card scripts (ptr-u9a).** `bin/ladder-tier.sh <unit-id> [--contract <path>] [--project <dir>]` prints the next attempt's implementer tier as one line (`ladder-tier: <tier> n=<n> ladder=<a,b,...> reason=<word>`), from the default tier, the FAIL-block count, the Haiku-default cutover read from `agents/orchestrator.md`, the Contract-score guard and the expiry rule, and fails closed to `opus`; `--census` prints one line per `.fail` record. `bin/escalation-card.sh <unit-id>` prints the FAIL history and fix-attempt commit subjects for the 2-FAIL cap step. `tests/ladder-tier.test.sh` (registered in `tests/validate.sh`) pins a frozen branch table over synthetic marker directories. Neither script writes. No version bump.

**Dispatch checkpoints for task-master and spec-master (ptr-u8, 0.31.178).** The orchestrator dispatches task-master one wave of 5 or fewer units per spawn, naming the step range. task-master writes and commits each unit's contract file as soon as the unit is finished (replacing "write early, in few large writes") and, after every 3 units or at the end of the wave, ends the turn with `STATUS: incomplete — checkpoint: <handoff note path>` while units remain; the overwritten note `docs/plans/<plan-slug>/handoff-task-master.md` lists the units done, the next unit and any decision outside a contract. spec-master checkpoints after its plan doc passes Self-check and after publishing when the spec has more than 5 steps, with the plan path. The orchestrator re-dispatches the same persona fresh on a checkpoint line (not a failure, counted toward nothing); its Receiving-side list, the "Never re-`Agent`" sentence and the "Cut off" state carve the checkpoint out, and the fast-path sentence now says the orchestrator dispatches from the unit's contract file. The Codex and Cursor orchestrator ports carry the same two sentences. The status regex of the shared protocol already accepts the checkpoint form, so no template changed.

**Per-unit contract files (ptr-u3b, 0.31.177).** `agents/task-master.md`, `agents/spec-master.md` and `agents/orchestrator.md` move the contract of record into a contract file, `docs/plans/<plan-slug>/contracts/<unit-id>.md` (line 1 `Unit: <unit-id>`, unfenced). The tracker issue and the plan doc keep a link and no copy, the dispatch's retrieval line cites the path, and the Contract-score guard command scores the file; the `gh issue view` pipe stays as the fallback for units sliced before this change. `skills/pathfinder/SKILL.md` says the same.

**Contract-file equivalence test (ptr-u3a).** `tests/contract-files.test.sh`, registered in `tests/validate.sh`, extracts the fenced `Unit:` contracts of `docs/plans/2026-10-14-validate-lanes-followups-2.md` and `docs/plans/2026-10-14-skills-audit-leftovers-2.md` into bare files and asserts that `bin/contract-guard.js` prints the same first line for the file and for the plan, and that `bin/contract-score.js --rubric=v2` scores the file the same as the block read from stdin, plus a stray-fence mutation. It pins the property per-unit contract files (ptr-u3b) rely on: a bare file whose line 1 is `Unit: <id>` parses like the plan form, with `bin/contract-guard.js` and `bin/contract-score.js` unchanged.

**Drop `Agent` from lead-programmer (ptr-u12, 0.31.176).** `agents/lead-programmer.md` loses `Agent` from its `tools:` line, so the bare and `antislop:` agent roster is no longer attached to it. The explorer bullets are rewritten: lead-programmer takes structural context from its dispatch's `## Pre-resolved context` and, on a no-contract dispatch that lacks it, says what is missing instead of guessing. The Codex and Cursor lead-programmer ports carry the same wording, and `agents/orchestrator.md` now tells the orchestrator to spawn `explorer` first for a no-contract lead-programmer dispatch and paste its answer under Pre-resolved context. Mirrors regenerated with `node bin/cli.js --update`.

**Protocol split for lead-programmer (ptr-u5, 0.31.175).** `templates/persona-protocol.md` splits `## Review ownership` at the one-unit-at-a-time invariant: the implementer-facing text (never spawn the reviewer, the four verdicts, a FAIL routes back, the invariant, the advisory verdict under `reviewGating.mode: off`) stays, and the marker format, `.blocked` and ADR-0028 mechanics, `TaskCompleted` and `off` inert/armed lists move unchanged into the new `## Review markers and gate mechanics (owner-facing)` section, which every persona that carried Review ownership keeps except lead-programmer. In `bin/cli.js`, lead-programmer's row also drops `## Microworld bundles`; `agents/lead-programmer.md` gains one pointer line that sends it to that section before it touches `microworlds/`. The Codex and Cursor protocol ports gain the same heading, and `tests/adapter-protocol-parity.test.js` maps it. Mirrors regenerated with `node bin/cli.js --update`: only lead-programmer's inlined block shrinks.

**Grep-first glossary access (ptr-u2, 0.31.174).** `skills/ubiquitous-language/SKILL.md` replaces "read the glossary once per session" with one recipe held between `glossary-index` markers: an index grep over term lines and `_Avoid_:` lines, a ranged read of the matching entry, and a whole-file read only when the input matches more than 15 entries; `agents/scribe.md` repeats the block byte for byte and applies it to `docs/harness-glossary.md` too, whose length is past one `Read`. `tests/glossary-index.test.sh` (registered in `tests/validate.sh`) runs the extracted command on both glossaries with live counts, checks the `contract of record` range, and compares the two blocks. Mirrors regenerated with `node bin/cli.js --update`. No generated glossary index was added: it would be a new mirror that can drift.

**Reviewer escalation packet machinery becomes a pointer (ptr-u6, 0.31.173).** `agents/reviewer.md` drops the durable-packet, `CHANGES.md`, `EXAMPLES.md`, `view.sh` and DECISION-resolution bullets (13,198 bytes) for one pointer bullet to the `## Fourth verdict: escalate-to-human` section of `.claude/persona-protocol.md`, which already ships to every full-tier project and is not inlined into the reviewer. The reviewer-only directives that section lacked (manifest verification and the `verifiedBy` stamp, `cp -a`, the approve-route `commit:` exception with its fallback, the `via:` rules) now live in `templates/persona-protocol.md`; the Codex and Cursor protocol ports already carry them. `tests/fixtures/reviewer-escalation-probes.txt` lists 22 phrases that must stay in that section. `tests/adapter-protocol-parity.test.js` EB2 expects the pointer bullet after the escalation card and EB1 no longer requires the skip token in the reviewer prose (its card fence stays pinned), and `tests/packet-view-script.test.sh` no longer counts the reviewer copies. Mirrors regenerated with `node bin/cli.js --update`.

**Reviewer reads two config keys with one jq (ptr-u7c, 0.31.172).** `agents/reviewer.md` no longer says a Bash command naming the persona config is always refused: a lone `jq` read is allowed (`is_benign_jq_read` in `harness-integrity-gate.sh`), compound commands naming it are not. The reviewer now reads `reviewGating.mode` and `humanReviewMode` with one lone `jq` command, run alone with no `cd` prefix, pipe, redirect or separator, instead of the `Read` tool; semantics are unchanged (only the exact string `off` counts, an unreadable config means `enforce` and `critical`). `tests/harness-integrity-gate.test.sh` extracts that command from `agents/reviewer.md` and feeds it to `harness-integrity-gate.sh`, `reviewed-path-gate.sh` and `human-decision-gate.sh` as a reviewer Bash call, with a `cd`-prefixed negative control. Mirrors regenerated with `node bin/cli.js --update`; the Codex and Cursor reviewer ports carry no `Read`-tool mandate and are unchanged.

**Token-usage companions vendored (ptr-u0b).** `scripts/token-usage/agg2.py` and `cache.py` take the same `--root`, `--since` and `--until` as `agg.py`; `agg2.py` no longer hard-codes a checkout path (`--repo`, default the current directory) and prints `sessions=0` instead of failing on an empty root. `tests/token-usage.test.sh` gains a case that runs both on the fixture. No version bump: nothing here is version-stamped.

**Token-usage measurement vendored and parameterized (ptr-u0).** `scripts/token-usage/agg.py` takes `--root <dir>` (default `~/.claude/projects/-home-sebas-AntiSlop`, expanded at run time), `--since <ISO-8601>` and `--until <ISO-8601>` (dispatches are kept by first-message timestamp) beside the positional days argument; output columns are unchanged. `tests/token-usage.test.sh` pins medians, both filters and persona attribution on `tests/fixtures/token-usage/` (synthetic transcripts) and is registered in `tests/validate.sh`, skipped when `python3` is absent. `docs/audits/2026-10-15-token-baseline.md` records the 2026-10-15 baseline table, command lines and window. `agg2.py` and `cache.py` follow in ptr-u0b. No version bump: nothing here is version-stamped.

**validate.sh is quiet by default (ptr-u1).** `bash tests/validate.sh` prints the failure-focused stream of `tests/lib/validate-quiet.sh` (an exclusion filter with a keep override: `FAIL`, `WARN`, `SKIP`, `⚠`, `✗`, `not ok`, `FAILED`, `Error` and `ERROR` lines always print, a failing case keeps its `Test (x):` announcement, and a header prints only with a line under it), then the existing SKIP summary, a `Counts:` line and a `Full log:` path. `--verbose` or `ANTISLOP_VALIDATE_VERBOSE=1` prints the full stream, and CI passes `--verbose`. The exit code is the inner script's, unchanged. `tests/validate-quiet.test.sh` pins the filter on `tests/fixtures/validate-quiet/sample.txt`. `testAndLintCommand` is unchanged. No version bump: nothing here is version-stamped.

**Agent-memory index-size warning (ptr-u4b).** `bin/agent-memory-size-check.sh` also warns on stderr, for each `.claude/agent-memory/*/MEMORY.md` over 4096 bytes or 40 lines, with a `WARN agent-memory index <path> is <bytes> B / <lines> lines (cap 4096 B / 40 lines)` line; the caps are `--index-cap-bytes N` and `--index-cap-lines N`, and the script still always exits 0. `tests/agent-memory-size-check.test.sh` covers the at-cap, over-lines, over-bytes and override cases. No version bump: neither file is version-stamped.

**Skills-audit leftovers 2: stamped wording and protocol links (lo2-5, 0.31.171).** `agents/lead-programmer.md` says the `tdd` skill is also `skills/tdd/SKILL.md` in the antislop repo itself; `agents/orchestrator.md` calls the scribe contract tilde-fenced; `agents/task-master.md` puts the contracts last, the lead contract and then the scribe contract, and says a `stdout:` fragment is text the command prints, never a description; `templates/persona-protocol.md` names ADR-0016 and ADR-0028 by path instead of by a relative link that broke in every rendered `.claude/agents/*.md`; `tests/doc-relative-links.test.js` also scans `.claude/agents`. A double blank line under `[Unreleased]` is removed.

**Review-join block text: advisory passes and per-port pins (lo2-4).** The SubagentStop join block in `hooks/scripts/lib/stop-gate-core.sh` (and its `.claude` and adapter copies) tells an advisory pass that it owns no verdict and writes no marker. `tests/adapter-stop-gate-parity.test.sh` case (f5) pins the block text, with a two-unit list, on the Claude, Codex and Cursor ports. Exit codes and the join logic are unchanged.

**Contract guard scribe shape; archive check in the merge gate (lo2-3).** `tests/contract-examples.test.js` runs `bin/contract-guard.js --shape=scribe` over an issue body carrying both contracts (haiku 7/7, and no-contract once unfenced) and checks that the documented layout ends with its fenced contract. `tests/validate.sh` runs `docs/plans/skr-criteria/skr-archive-verify.sh`, the archive's byte-identity check.

**Link and resync tests: balanced parentheses and in-suite fixtures (lo2-2).** `tests/doc-relative-links.test.js` scans a link destination to its matching parenthesis, so a parenthesised title or a destination with balanced parentheses parses; it also covers `templates/`, says why `docs/plans/` and `adapters/` stay out of scope, and runs a fixture repository and five mutated copies of itself. `tests/resync-vendored-skills-offline.test.sh` runs five mutated copies of the resync script, one planted defect each.

**Glossary: surviving mutant, spec publication, issue-body layout; review-join residual widened (lo2-1).** `CONTEXT.md` defines surviving mutant and spec publication. `docs/harness-glossary.md` defines issue-body layout, widens the review-join stamp residual to un-stamped reviewers, advisory passes and the converse let-through, and corrects the scoped unit set, which is derived from every stamp, not from the stopping reviewer's own.

**Review-join ownerless-stamp residual documented (lov-5).** A review-join stamp names no owner, so a reviewer whose own stamp was already consumed can be blocked at SubagentStop on another unit's stamp. The block message in `hooks/scripts/lib/stop-gate-core.sh` (and its `.claude` and adapter copies) no longer says the listed units are ones "you were dispatched for"; it tells a reviewer not dispatched for a listed unit to report the block and wait rather than write its marker. The **review-join stamp** glossary entry records the residual, and `tests/review-join.test.sh` reproduces it (case residual-ownerless-stamp). Exit codes are unchanged; an ownership fix is left to a later spec.

**Issue-body contracts are fenced so contract-guard finds them (lov-4, 0.31.170).** `agents/task-master.md` requires the issue-body dispatch contract, lead or scribe, to be one tilde-fenced block whose first interior line is `Unit: <task-id>`, last in the body, and documents the layout as a marked example; `skills/pathfinder/SKILL.md` says the same for a real tracker. Every skr issue body had an unfenced contract after its prose, which `bin/contract-guard.js` scores `reason=no-contract` (a guard demotion to sonnet). `tests/contract-examples.test.js` runs the guard over the documented layout (haiku 7/7) and over the same body unfenced (no-contract). The guard is unchanged.

**Resync offline test and relative-link test hardened (lov-3).** `tests/resync-vendored-skills-offline.test.sh` now fails when a skill's FILES rows miss a tracked file under its drift-tracked root, or when a row's upstream path names a different file than its local copy. `tests/doc-relative-links.test.js` now fails on a SCOPE entry that matches no tracked file, checks links with a title and `<angle>` destinations, and reports an unparsable destination or a malformed percent escape as broken.

**version-stamp-check: --no-textconv and four more pinned mutants (lov-2).** `hooks/scripts/version-stamp-check.sh` also reads the CHANGELOG diff with `--no-textconv`, so a `.gitattributes` textconv driver cannot rewrite the lines it parses. `tests/version-stamp-check.test.sh` gains cases (h4) `x.0.3.13`, (h5) a version at the end of a sentence, (j) a textconv driver and (k) `diff.external`, with mutation controls mc14-mc17; its case labels say CHANGELOG entry, and a comment records why the `+++`-exclusion mutant stays unpinned.

**Skills-audit leftovers: archive, jq, runbook, skill wording, tdd location, glossary (lov-1, 0.31.169).** `docs/archive/skills/README.md` marks `grilling` and `improve-codebase-architecture` forked; the README, `CONTEXT.md` and ADR-0041 (dated correction) say `scripts/resync-vendored-skills.sh` lists the forked skills' archived originals; `skills/install-antislop` (and its `.claude/skills` mirror) says a lone read-only `jq` of the persona config is allowed; the resync runbook counts the 3 verbatim skills and names the live `tdd` companions step 4 misses; `skills/improve-codebase-architecture` and `skills/pathfinder` wording is fixed; `agents/lead-programmer.md` says where the `tdd` skill lives in an installed project; `CONTEXT.md` defines whole version, equivalent mutant and per-clone review state; the sfu follow-ups plan's sfu-4 notes are corrected.

**Offline resync table test and relative-link test (sfu-5).** `tests/resync-vendored-skills-offline.test.sh` checks the FILES/SKILL_ORDER table of `scripts/resync-vendored-skills.sh` without the network; `tests/doc-relative-links.test.js` checks that every relative markdown link in the maintained docs resolves to a tracked file. Both are registered in `tests/validate.sh`. The 55 broken links it found are fixed: `docs/harness-glossary.md` links are now relative to `docs/`, `.claude/wiki/modules/hooks.md` climbs three levels and names ADR-0023, `CONTEXT.md` names the real ADR-0010 file, and ADR-0020's two per-clone review-record links become plain code spans.

**version-stamp-check CHANGELOG match hardened (sfu-4).** `hooks/scripts/version-stamp-check.sh` reads the CHANGELOG diff with `--no-color --no-ext-diff`, counts added lines only, and matches the version literally as a whole version (0.31.16 is no longer named by 0.31.166 or 10.31.16; `v0.31.16` still is); `tests/version-stamp-check.test.sh` gains cases (e)-(i) and mutation controls mc8-mc13, which pin every mutant the skr-5 review found surviving except the `+++`-exclusion one. That mutant is not equivalent (an added line whose text starts with `++` renders as `+++...`) and stays unpinned on purpose (wording corrected by lov-2).

**Agent-teams TDD fallback, CHANGELOG entry wording, MIT credit (sfu-3, 0.31.168).** `agents/lead-programmer.md` tells a teammate (no `skills:` preload) to read the `tdd` skill's `SKILL.md` before the first test; `agents/lead-programmer.md`, `agents/scribe.md`, `agents/reviewer.md`, `skills/version-stamp-discipline/SKILL.md` and `CONTEXT.md` say "CHANGELOG entry", the canonical term; `agents/spec-master.md`'s PRD-template credit carries the MIT copyright line.

**Skills and docs prose follow-ups to the skills audit (sfu-2).** `skills/grilling`, `skills/install-antislop` (and its `.claude/skills` mirror), `skills/pathfinder`, `skills/roast-work` and `skills/improve-codebase-architecture` fix the contradictions the skr reviewers recorded (the roast-work sentence also lands in the Codex and Cursor reviewer ports, which inline that skill); `docs/persona-design-notes.md`, `docs/trust-model.md` row 25, `skills/THIRD-PARTY-NOTICES.md` (four forked skills, rows renumbered 1-10), the resync runbook (forked shapes, re-pin limits) and the archive README are brought up to date.

**Glossary and ADR-0041 follow-ups to the skills audit (sfu-1).** `CONTEXT.md` drops stale `to-spec`/`to-tickets`/`fail-triage` wording and gains eight entries (Retired skill, Forked skill / fork-and-own, PRD template, debug spec, self-grill, Open Questions, work the frontier, expand-contract); `docs/harness-glossary.md` gains **skill base directory** and fixes three stale passages; ADR-0041's title and Decision 3 are corrected in place, recorded under its new `## Corrections` section.

**ADR-0041 and wiki for the skills audit (skr-11).** `docs/adr/0041-retire-skills-fork-and-own-archive-originals.md` records retiring `grill-me`, `grill-with-docs`, `code-review`, `to-spec`, `to-tickets`, `fail-triage` and the four graph-generated local skills, fork-and-own for the edited vendored skills (drift tracking moves to the archived original) and the byte-identical archive under `docs/archive/skills/`; ADR-0005, ADR-0012 and ADR-0031 gain `Amended by ADR-0041` bullets; `.claude/wiki/dependencies.md` and the harness-glossary **drift-tracked skills** entry state the new set of 7.

**coding-discipline, roast-work and ubiquitous-language trimmed (skr-10).** `skills/coding-discipline/SKILL.md` principle 6 no longer names `state-access.sh` or `agent_type` (same body in `.claude/skills/coding-discipline`, both lead-programmer adapter blocks); `skills/roast-work/SKILL.md` drops its opening paragraph (the advisory-only rule stays in the output-shape paragraph; both reviewer adapter blocks follow); `skills/ubiquitous-language/SKILL.md` lens 2 covers words listed under an `_Avoid_:` line and both mode sections are shortened. Originals of coding-discipline and roast-work are archived under `docs/archive/skills/`; `domain-modeling` and `codebase-design` are unchanged.

**diagnosing-bugs finds its script; install-antislop trimmed and re-verified (skr-9).** `skills/diagnosing-bugs/SKILL.md` names `scripts/hitl-loop.template.sh` as living in the skill's base directory (the repo's own `scripts/` is unrelated) under a "Derived from" header; the pre-change skill is archived under `docs/archive/skills/diagnosing-bugs/` and the resync rows diff that copy. `skills/install-antislop/SKILL.md` (and its `.claude/skills` mirror): description cut to 300 characters or fewer, the nesting claim qualified (from v2.1.172, off by default in v2.1.217-v2.1.218, depth 3 by default since v2.1.219), the unverifiable "confirmed on Claude Code 2.1.201" dropped, and the instructions that read `persona-config.json` use the `Read` tool.

**improve-codebase-architecture rewritten for subagent context (skr-8).** `skills/improve-codebase-architecture/SKILL.md` now explores (the `explorer` agent if present, otherwise direct reads; never the built-in Explore type) and returns the candidates in its final message as a markdown list with a top recommendation: no file is written, no browser is opened, no question is asked; grilling a chosen candidate and the design-it-twice comparison are later dispatches. The live `HTML-REPORT.md` is removed; both files are archived under `docs/archive/skills/improve-codebase-architecture/` and the resync rows diff that copy.

**grilling rewritten for one-shot subagents (skr-7).** `skills/grilling/SKILL.md` now covers three contexts: a live user (one question at a time, each with a recommended answer), a dispatched subagent with no live user (batch up to 4 questions per round ordered by impact x uncertainty, return them as Open Questions and stop), and self-grill (answer from evidence in the repo, an unanswerable question becomes a finding); the pre-change skill is archived under `docs/archive/skills/grilling/` and the resync row diffs that copy; NOTICES and the runbook follow.

**tdd forked and trimmed, code-review retired (skr-6, 0.31.167).** `skills/tdd/SKILL.md` and the inlined tdd blocks of both lead-programmer adapter ports (byte-identical): "Derived from" header, seams are the ones the plan or dispatch names (no "confirm with the user"), refactoring no longer points at `code-review`; the pre-change `skills/tdd` is archived under `docs/archive/skills/tdd/` and the resync rows now diff that copy; `skills/code-review` moves to `docs/archive/skills/` and `agents/reviewer.md` drops its on-demand bullet; `agents/lead-programmer.md` stops preloading `antislop:handoff` (on demand) and follows the preloaded tdd loop instead of re-invoking it; NOTICES, the runbook, the resync script and `CONTEXT.md` follow.

**version-stamp-check enforces the CHANGELOG half (skr-5, 0.31.166).** `hooks/scripts/version-stamp-check.sh` now requires, for every touching commit that bumps the version, a CHANGELOG line added in that same commit and naming that commit's own version (offender `sha:CHANGELOG.md`); `tests/version-stamp-check.test.sh` gains cases (a)-(d) and mutation control mc7 (case (d) pins the old skill's Half-2 defect); `skills/version-stamp-discipline/SKILL.md` is rewritten around the one script (no `jq`; original archived) and `agents/lead-programmer.md` stops preloading it; `agents/lead-programmer.md`, `agents/scribe.md`, `agents/reviewer.md` and `CONTEXT.md` now say `ok` clears both halves.

**to-tickets merged into pathfinder (skr-4, 0.31.165).** `skills/to-tickets` moves to `docs/archive/skills/` (the pre-change `skills/pathfinder` is archived there too); `skills/pathfinder/SKILL.md` gains a Publishing section (local files or tracker issues with native blocking links, label `ready-for-agent`, frontier, expand-contract for wide refactors) and drops the quiz, the avoid-file-paths rule and the context-window sizing; `agents/task-master.md` preloads only `antislop:pathfinder` and its precedence block collapses to one sentence; `agents/spec-master.md`, install-antislop, the resync script, NOTICES and the runbook follow.

**to-spec and fail-triage merged into spec-master (skr-3, 0.31.164).** `skills/to-spec` and `skills/fail-triage` move to `docs/archive/skills/`; `agents/spec-master.md` publishes to the tracker directly (PRD template kept as `## Appendix: PRD template`) and its debug-spec bullet carries the VERIFY, CATEGORIZE and BRIEF steps inline; `agents/task-master.md`, the plugin description, `skills/install-antislop/SKILL.md`, the resync script, NOTICES and the runbook no longer name the retired skills.

**Grill skills retired (skr-2, 0.31.163).** `skills/grill-me` and `skills/grill-with-docs` move to `docs/archive/skills/`; `agents/spec-master.md` names `grilling` with `domain-modeling` instead, `agents/milestone-auditor.md` invokes `antislop:grilling`, `skills/ubiquitous-language/SKILL.md` prose mode no longer names the retired skills (original archived); the resync script, NOTICES and runbook drop both skills (7 drift-tracked skills).

**Skills archive scaffold (skr-1).** `docs/archive/skills/` holds byte-identical originals (index: `docs/archive/skills/README.md`); the four graph-generated `.claude/skills` directories (`debug-issue`, `explore-codebase`, `refactor-safely`, `review-changes`) are moved there; `skills/install-antislop/SKILL.md` now asks the consumer whether to delete them; `CONTEXT.md` defines **Archived skill**.

**Escalation prose follow-ups (epfb-1, 0.31.162).** `templates/persona-protocol.md`: the prompt-confirmed decision write paragraph is re-flowed to 80 columns (its first line was 211). `agents/reviewer.md`: the ESCALATE-TO-HUMAN paragraph names the "Resolving a standing escalation" bullet instead of "the bullet after next". `CONTEXT.md`: the **Escalation packet** entry names the protocol heading **Durable escalation packet** as the same term. Mirrors refreshed by `node bin/cli.js --update --force-render`.

**Reviewer prose consistency and parity probes (epf-2, 0.31.161).** `agents/reviewer.md`, `templates/persona-protocol.md`, `CONTEXT.md` and both adapter ports: the skip token is spelled `examples: none - <one-line reason>` with an ASCII hyphen everywhere; the paragraph after the escalation card is a list item (`Durable escalation packet`), so it no longer renders as a loose paragraph; every layout-anchor line is 80 columns or less. `tests/adapter-protocol-parity.test.js` gains four probes (`**After:**`, the example heading, the `>` blockquote line, the `run.sh` and `view.sh` commands). Mirrors refreshed by `node bin/cli.js --update --force-render`.

**Orchestrator prints an old-format marker whole (epf-1, 0.31.160).** `agents/orchestrator.md` (escalation steps 1 and 5) and `templates/persona-protocol.md` (the prompt-confirmed decision write): a marker with no `---` fold line is printed whole with no pointer line, and Q1's description is a fixed generic question when the marker has no `decide:` line; steps 1-5 are re-wrapped to 80 columns, and the template now says the orchestrator reproduces `CHANGES.md` and `EXAMPLES.md` instead of pasting them. `CONTEXT.md` (fold line, escalation card), `.claude/wiki/architecture.md` and a new `tests/adapter-protocol-parity.test.js` check agree. Mirrors refreshed by `node bin/cli.js --update --force-render`.

**`.escalated` marker body as card, fold, record (epa-4, 0.31.159).** `agents/reviewer.md`, `templates/persona-protocol.md` and both adapter ports: below its unchanged line 1 the marker body is a fixed six-line card (`why:`, `would-be verdict:`, `look first:`, `decide:`, `run:`, `packet:`), one `---` fold line, then the record (`commit:`, inputs/outputs, criteria as identifiers with flagged exceptions, the `examples:` line, every non-blocking note under the exact `Non-blocking notes:` anchor), as one byte-identical block in all four sources and both mirrors; on approve the notes carry into the `.pass` under that anchor. `agents/orchestrator.md` step 1 prints marker lines 1 through the fold plus one pointer line to the full record (and no longer prints the viewer command a second time), step 5's Q1 description is the card's `decide:` text. `tests/adapter-protocol-parity.test.js` gains seven card probes and a block byte-identity check; `CONTEXT.md` gains **escalation card**; the wiki architecture page is updated.

**Escalation packet viewer `view.sh` (epa-3, 0.31.158).** `agents/reviewer.md`, `templates/persona-protocol.md` and both adapter ports: the reviewer writes a byte-fixed `view.sh` into every escalation packet (after the bundle copy; `chmod +x`), which renders `CHANGES.md` and `EXAMPLES.md` in colour with `glow`, else `bat`/`batcat`, else `rich`, else plain `cat`; the no-bundle and lifecycle lists name it. `agents/orchestrator.md` prints `sh .claude/human-review/<task-id>/view.sh` when the file exists and never runs `run.sh` or `view.sh`; step 3 also gains step 2's "without the Read tool's line-number prefixes". New `tests/packet-view-script.test.sh` (six-copy identity, fallback order, gate allowance) registered in `tests/validate.sh`; `view.sh` probed in `tests/adapter-protocol-parity.test.js`; `CONTEXT.md` gains **packet viewer**.

**CHANGES.md / EXAMPLES.md laid out for a terminal reader (epa-2, 0.31.157).** `agents/reviewer.md`, `templates/persona-protocol.md` and both adapter ports: `CHANGES.md` is plain markdown with one point per line, fenced code, and `## What to look at first` opening with a `>` blockquote line and a `| Where | What to check |` table; `EXAMPLES.md` examples sit under a numbered heading with `**Before:**` / `**After:**` lines. The `no new tool, no rendering` claim is gone. Content rules are unchanged; `tests/adapter-protocol-parity.test.js` gains three probes and `CONTEXT.md` the two glossary sentences. Mirrors refreshed by `node bin/cli.js --update --force-render`.

**Orchestrator pastes CHANGES.md / EXAMPLES.md as rendered message text (epa-1, 0.31.156).** `agents/orchestrator.md` (escalation steps 2 and 3) and `templates/persona-protocol.md` (the prompt-confirmed decision write): the orchestrator Reads `CHANGES.md` and `EXAMPLES.md`, then reproduces them as its own message text, outside any code fence and without the Read tool's line-number prefixes, so the chat renders the markdown. The verbatim-in-full, no-summary and never-author-the-examples rules are unchanged.

**Review routing names the `Unit:` line (rnf-4, 0.31.155).** `agents/orchestrator.md` (Review routing): the sentence after the `Implementer tier:` rule says `reviewer-route-gate.sh` reads exactly the `Unit:` line, and that a dispatch omitting the `Unit:` line leaves the marker-coupling check inert; before, "that line" and "the line" could be read as the tier line. Mirrors refreshed by `node bin/cli.js --update`.

**Reviewer-note cleanups after blf-1..8 (rnf-1, 0.31.154).** `agents/orchestrator.md`: the `Implementer tier: <t>` rule moves from Dispatch hygiene rule 3 to **Review routing**; a verdict-owning reviewer dispatch carries it as its second non-blank line, an advisory one keeps `Mode: advisory` second (the position `reviewer-route-gate.sh` reads) and moves the tier line to third; `<t>` is a tier name, and the line is omitted when the implementer dispatch passed no `model`. `templates/persona-protocol.md` and `agents/reviewer.md` say FAIL-block count where the record's count is meant. `templates/persona-protocol.md` and `templates/protocol-digest.md` add the ladder-exhaustion case of any later FAIL after a human-directed re-dispatch, as `agents/orchestrator.md` has it. `agents/task-master.md` **Range criteria** defines `<end>` as the unit's last commit. Mirrors refreshed by `node bin/cli.js --update`.

**Reviewer dispatch names the implementer tier (blf-8, 0.31.153).** `agents/orchestrator.md` (Dispatch hygiene rule 3): a reviewer dispatch's second line is `Implementer tier: <t>`, the `model` the unit's latest implementer dispatch ran on; the reviewer copies it into the `tier:` line of a FAIL block (`unknown` when the line is missing: agent-teams, manual dispatch, the ports). The Escalation ladder text now says a block's `tier:` line is for the human reader and the ladder never reads it. Mirrors refreshed by `node bin/cli.js --update`.

**FAIL blocks name the failed attempt's tier (blf-6, 0.31.152).** `agents/reviewer.md` and `templates/persona-protocol.md` (FAIL record; Continuing after a FAIL): a FAIL block's second line is `tier: <haiku|sonnet|opus|unknown>`, the tier the failed attempt ran on, copied from the reviewer dispatch's `Implementer tier:` line (`unknown` when the dispatch has none, until `agents/orchestrator.md` sends it in blf-8). `bin/fail-count.sh` counts header lines only and no hook reads block content, so the Escalation ladder never reads it. Mirrors refreshed by `node bin/cli.js --update`.

**Ladder-exhaustion wording; 0.31.148 entry corrected (blf-3, 0.31.151).** `templates/persona-protocol.md` wraps the ladder-exhaustion sentence on three lines, and it and `templates/protocol-digest.md` say "FAIL-block count" (the count of `FAIL <task-id> ` header lines in the FAIL record) instead of "FAIL count". The 0.31.148 entry is corrected to match the blc-5 contract: `agents/lead-programmer.md` and its Cursor and Codex ports commit every fix with the unit scope, with or without a contract. Mirrors refreshed by `node bin/cli.js --update`.

**Range criteria list a unit's commits by subject (blf-2, 0.31.150).** `agents/task-master.md` **Range criteria**: a unit's own commits are listed with `git log --format='%H %s'` filtered by the anchored subject pattern, never `git log --grep` (whose `^` also matches a body line of a later commit); each `.` of the unit id is written `\.` in the pattern; a criterion over a unit's commits iterates that list instead of spanning `<first>~1..<last>`, which also takes in any other unit's commit landed between them. Mirrors refreshed by `node bin/cli.js --update`.

**Digest within budget; one definition of ladder exhaustion (blc-6, 0.31.149).** `templates/protocol-digest.md` keeps all six rules in 15 non-empty body lines and `tests/protocol-doc-drift.test.js` now fails when the body grows past 15. `agents/orchestrator.md` (At the 2-FAIL cap), the digest and `templates/persona-protocol.md` define ladder exhaustion the same way: the unit's FAIL count reaching or exceeding the ladder's length, normally the second FAIL on the top tier. `agents/orchestrator.md`: the Contract-score guard paragraph now says that its "scoring is pure" claim assumes an unchanged contract of record, and `tests/writer-tier-consistency.test.js` (AC-P4) pins that paragraph. Mirrors refreshed by `node bin/cli.js --update`.

**Unit commits carry their scope (blc-5, 0.31.148).** `agents/task-master.md`: a unit's range criteria find its first and last commits with the anchored `git log --format=%H -E --grep='^[a-z]+\(<unit-id>\): '`, which no later commit that merely mentions the unit id can match, and every range contract adds an untagged-tail criterion (`exit: 1`, `stdout: 0`) so a fix-round commit outside the unit's scope is caught at review time; a fix contract's `commit-message:` carries the unit scope. `agents/lead-programmer.md` and its Cursor and Codex ports: every fix commit's subject carries `(<task-id>)`, with or without a contract. `agents/scribe.md`: without a contract, every commit of a unit, fix rounds included, carries `(<task-id>)`. No hook is added. Mirrors refreshed by `node bin/cli.js --update`.

**Contract-score guard (csg-2, 0.31.147).** `agents/orchestrator.md`: before every dispatch of a unit whose Escalation ladder starts at `haiku`, the orchestrator runs `node bin/contract-guard.js` over the unit's contract of record (the cited `docs/plans/` file, or the issue body piped in). Unless it prints a `contract-guard: haiku ` line, the unit uses the ladder that starts at `sonnet`, the user is told, and a `decision=contract-guard sonnet:` line goes to the rulings ledger. Scribe dispatches that carry a scribe dispatch contract are checked with `--shape=scribe`. `dispatchHygiene.mode` stays `warn`.

**FAIL-cap wording outside the orchestrator (hdc-2, 0.31.146).** `templates/protocol-digest.md` (re-injected on resume and compact): two FAILs per implementer tier, stop only at ladder exhaustion. `commands/start-feature-team.md` names where the team lead reads the Escalation ladder and that it passes the ladder's tier as the teammate spawn's `model` parameter. README's review-gating-off paragraph says ladder exhaustion.

**Escalation ladder edge cases (hdc-1, 0.31.145).** `agents/orchestrator.md`: ladder exhaustion is n reaching or exceeding the ladder's length, so a FAIL after a human-directed re-dispatch still stops; a unit with a FAIL block older than the haiku-default cutover starts its ladder at the more capable of `sonnet` and the default tier, so an `opus`-default project keeps its `opus` ladder; the precedence sentence says a `Suggested model` tag can only raise the ladder tier. `agents/task-master.md`: `haiku` is the default unless the project's `defaultImplementerModel` names another tier.

**Implementer tier defaults to haiku (htd-4, 0.31.144).** `agents/lead-programmer.md` frontmatter is `model: haiku` and the `defaultImplementerModel` schema default is `"haiku"` (ADR 0040, amending ADR-0026). `--update` migrates a recorded `"sonnet"` from before this version to `"haiku"` once and says so; set it back to keep a `sonnet`-first ladder. `agents/orchestrator.md` records the haiku-default cutover: FAIL blocks older than it start the unit's ladder at `sonnet`.

**Shared protocol: the 2-FAIL cap is per implementer tier (htd-5, 0.31.143).** `templates/persona-protocol.md`: "Cap at 2 FAILs per tier" — a tier's second FAIL moves the unit up the Escalation ladder; only ladder exhaustion reaches the human. Same wording in `commands/start-feature-team.md`; `agents/spec-master.md` quotes the new label. The codex and cursor ports keep their per-unit cap (no per-dispatch model routing there).

**Escalation ladder: two attempts per implementer tier (htd-3, 0.31.142).** `agents/orchestrator.md`: "Sonnet units escalate on first FAIL" is replaced by the Escalation ladder (the tiers from the default tier upward, two attempts each); a tier's second FAIL moves the unit up automatically and only ladder exhaustion asks the human; the tier is recomputed from the FAIL-block count, and an unreadable count dispatches `opus`. `agents/task-master.md`: `Suggested model: haiku|sonnet|opus`, tagged from the ladder. The default tier is unchanged (`sonnet`).

**haiku is a recognised implementer tier (htd-2, 0.31.141).** `bin/cli.js` `IMPLEMENTER_MODEL_TIERS` and the `defaultImplementerModel` schema enum gain `haiku`; any other unrecognised value still resolves to `opus`. A one-time `--update` migration of a pre-cutover `"sonnet"` to `"haiku"` is added but disabled (`IMPLEMENTER_HAIKU_DEFAULT_SINCE = null`) until the cutover unit.

**lead-programmer, scribe and spec-master close their last judgment gaps (fc-3, 0.31.140).** `agents/lead-programmer.md` and both ports: no `researcher` spawn under a dispatch contract; in the source, the contract's CHANGELOG edit is the CHANGELOG half of version-stamp discipline (a missing one is a spec gap). `agents/scribe.md`: an already-closed issue is not a failed close condition, and a version violation under a scribe dispatch contract is a spec gap. `agents/spec-master.md`: **Replay source** lists a unit's files from `<baseline>..<final_commit>` (or `git show --name-only --format=`), skips a null `final_commit`, and asks one CHK item per matching criterion against its own `mutation:` line; convergence follow-ups number findings by the milestone-auditor report, or F1, F2, … in order.

**task-master and orchestrator leave nothing to infer (fc-2, 0.31.139).** `agents/task-master.md`: spec-gap reports open with `SPEC-GAP: <unit-id> <what is missing>`; generated paths are listed with `git status --porcelain --untracked-files=no -- .claude`; a resolved gap is a umbrella-body line starting `- <ruling-id>:`; the review packet has one `criterion N: <FILL: exit and stdout>` line per criterion; the scribe contract sits under `## Dispatch contract (scribe)`; new **Range criteria.** rule (end range criteria at the unit's last commit, worktrees for red sets, read `version-stamp-check.sh` stdout, exact trailer line). `agents/orchestrator.md`: a report starting with neither `Unit:` nor `SPEC-GAP:` is a spec gap; the Gate line covers item 3 only; the scribe contract is selected by its `## Dispatch contract (scribe)` heading.

**lead-programmer and scribe decide nothing under a contract (rgh-h13b, 0.31.138).** `agents/lead-programmer.md` and its cursor and codex ports: under a contract the plan-wrong STOP is the spec-gap STOP; a fix contract carrying anything but `diagnosis: none` is a spec gap; explorer reading is off; a criterion that fails after the edits is a STOP; no memory note is written. In the source only, a version-stamp violation under a contract is a spec gap. `agents/scribe.md`: under a contract the prune duty never runs and no memory note or explorer is used; a missing `heading:`, a failing glossary test or a close condition that does not hold is a spec-gap STOP. Starter files and term routing apply only without a contract.

**Orchestrator decides nothing on a fix-contract spec gap (rgh-h13a, 0.31.137).** `agents/orchestrator.md`: the fix-contract dispatch has a fixed shape (`Unit:` line, the latest FAIL block verbatim, the original issue number, "write a fix contract or report a spec gap") and routes on a `SPEC-GAP:` report; the **At the 2-FAIL cap** options are offered before the cap, the count unchanged; the `HELD:` rule is **Dispatch hygiene** item 4; the scribe contract passed is the `~~~` block under the issue's `## Dispatch contract`; a spec gap on a fix contract goes to the user, not spec-master. Guarded text is unchanged.

**task-master cleanup: fix contracts never delegate diagnosis, literal anchors, honest mutation proofs (rgh-h12, 0.31.136).** `agents/task-master.md` **Fix contract** now always carries `diagnosis: none`: task-master diagnoses from the FAIL block and its own `explorer` lookups, and reports a spec gap when it cannot (ruling H-I). Anchors are `line matching` literals, the worked example included. Also stated now: `indent: N` is the minimum over the payload's non-empty lines; a skip-edit mutation is proven with only that edit reverted; other row shortfalls are fixed in the contract; a `precondition:` sits inside its criterion item; the packet bans empty `<FILL:>`, `FIXME` and `XXX`; wrapped phrases are counted after flattening; generated paths are read from `git status`; the intersection table has fixed columns; and a gap counts as resolved once its ruling is named on the umbrella issue. The Slice state column is renamed `dispatchable or held`.

**spec-master replay source and incumbent baseline made precise (rgh-h9, 0.31.135).** `agents/spec-master.md` **Replay source** now lists each recorded unit's files with `git show --name-only <final_commit>`, cites every matching criterion, and is answered by the plan's own `mutation:` line. **Incumbent baseline** has one row per defect in each FAIL block (the glossary term), and convergence follow-ups use the columns finding id, finding, revised criterion and prior criterion.

**scribe decides nothing under a contract (rgh-h6, 0.31.134).** `agents/scribe.md` replaces its contract-precedence paragraph with **Contract-only doc edits**: with a scribe dispatch contract (if task-master is present) scribe makes exactly the contract's Glossary edits, Doc edits and ADR body and no other doc change, skips the prune duty unless the contract says otherwise, and the four close conditions and every never-close rule still apply. The wiki/changelog duty and the prune duty now apply only to dispatches without a contract. `model: haiku` is unchanged.

**lead-programmer under contracts: fix turns, review packet, commit cadence (rgh-h5, 0.31.133).** `agents/lead-programmer.md` **Contract precedence** now says to fill only the `<FILL:` blanks of the advisory review packet template in `review-packet:`, that "no explorer spawn" holds even to verify a doubted claim (report a spec gap instead), **Fix turns** (a fix contract is a dispatch contract and always carries `diagnosis: none`; nothing under a contract re-enables judgment duties), and **Commit cadence under a contract** (the `commit-message:` lines fix the count). The cursor and codex lead-programmer ports carry the same text.

**Orchestrator routes FAILs through a fix contract and passes scribe dispatch contracts (rgh-h4, 0.31.132).** `agents/orchestrator.md` gains **Fix-contract re-dispatch**: after a FAIL verdict, if task-master is present, it writes the fix contract for the same unit before the lead-programmer re-dispatch on the ratcheted tier; if task-master reports a spec gap instead, the FAIL block and the gap go to the user with the **At the 2-FAIL cap** options (cap count unchanged); without task-master the defect-list re-dispatch is unchanged; a unit whose issue body starts with `HELD:` is never dispatched. The scribe dispatch convention now passes the scribe dispatch contract (if scribe is present), replacing `<PASS-VERDICT-LINE>` with the reviewer's verbatim PASS line under review gating off. The 2-FAIL cap, the ratchet and reviewer routing are unchanged.

**task-master fix contracts, held units and resume from slice state (rgh-h3, 0.31.131).** `agents/task-master.md` gains **Fix contract** (on a FAIL, if task-master is present, a nine-element contract for the same `Unit:` id from the latest FAIL block, with `fix-of:` or `diagnosis: required`; the tier ratchet is unchanged), **Shared file, defined** (bump files and `--update` output excluded), **Stamped-file units serialize** with an intersection table, held units filed with a `HELD: <reason>` first body line, and **Resume from slice state** (the table is posted on the umbrella issue; held units are un-held by editing, never re-filed). The fast path is spec-master's alone.

**task-master contracts: review packet, version derivation, mutation proof, literal anchors, v2 scribe shape (rgh-h2, 0.31.130).** `agents/task-master.md` element 8 now carries a `review-packet:` advisory review packet template whose only blanks are `<FILL: ...>`; new rules **Version derivation**, **Mutation proof** (a package.json bump is checked by the version-sync check, never `version-stamp-check.sh`), **Payload indentation**, **Literal anchors** and **Split or gap**; the self-check is renamed **Contract self-check** and runs `node bin/contract-score.js --rubric=v2`. The scribe contract gains `## Doc edits` ending in `prune: none`, an ADR `body:`, and `<PASS-VERDICT-LINE>` under review gating off. Both worked examples score 7/7 under v2, checked by the new `tests/contract-examples.test.js`.

**lead-programmer follows the dispatch contract over its own judgment duties (rgh-u3-4, 0.31.129).** `agents/lead-programmer.md` gains **Contract precedence**: a dispatch contract's `tdd:`, `blast-radius:`, `commit-message:` and version lines are decisions already made (no explorer spawn, no TDD re-decision, no version choice); judgment applies only where the contract is silent, and a literal step that cannot be applied exactly is a spec gap. The hand-maintained cursor and codex lead-programmer ports carry the same paragraph. No hook or gate changes.

**Scribe dispatch contract and scribe contract precedence (rgh-u3-3, 0.31.128).** `agents/task-master.md` defines a scribe dispatch contract (`## Glossary edits`, `## ADR`, `## Close conditions`, `## Do NOT touch`, `## Acceptance criteria`) with a worked example scoring 5/5 under `node bin/contract-score.js --shape=scribe`, and states that the nine-element lead contract does not apply to scribe. `agents/scribe.md` gains **Contract precedence**: when a scribe dispatch contract is present (if task-master is present), its glossary text, ADR number and close conditions apply as written. Scribe stays on its current model.

**task-master slicing rules: to-tickets precedence, shared-file siblings, contract home, partial slices, commits (rgh-u3-2, 0.31.127).** `agents/task-master.md` gains five bullets: task-master overrides to-tickets' user questions, avoid-paths rule and context-window sizing; units sharing a file get a `Depends on` edge and SHA-qualified or symbol anchors; the contract lives under `## Dispatch contract` in the issue and outranks issue prose and plan; a spec gap holds the gap unit and its dependents and the report ends with a `Slice state:` table; the stamped edit, version bump, CHANGELOG and `--update` output share one commit. `skills/to-tickets` is unchanged.

**task-master dispatch contracts are content-typed and self-checked (rgh-u3-1, 0.31.126).** `agents/task-master.md`'s dispatch-prompts bullet now types each element (R1 edit items `file:`/`anchor:`/`before:`/`after:` and command items `command:`/`expect:`; R2 version, CHANGELOG and `node bin/cli.js --update` obligations; R3 `run:`/`exit:`/`stdout:`/`mutation:`; R5 `tdd:`/`blast-radius:`/`commit-message:`; R6 path bullets; R7 `diagnosis: none`), adds a pre-dispatch self-check with `node bin/contract-score.js`, replaces the ban on pasting with "literal edit payloads required, artifact bodies banned", and carries a 7/7 worked example. Tier-neutral; no tag vocabulary change.

**Debug specs and convergence follow-ups keep the incumbent criterion as a baseline (rgh-u2-2, 0.31.125).** `agents/spec-master.md`'s debug-spec "Revised spec step(s)" item gains an **Incumbent baseline** rule: the revised step carries one table row per defect block in the escalated unit's FAIL record (block timestamp, defect, the revised criterion that detects it, the original criterion kept as a baseline). A row with no detecting criterion is a Self-check FAIL, and convergence follow-ups carry the same table for each named finding. No hook or gate changes.

**spec-master Self-check replays recorded FAIL classes (rgh-u2-1, 0.31.124).** `agents/spec-master.md`'s Self-check bullet gains a **Replay source** rule: when `docs/audits/unit-outcomes/` exists, spec-master adds one CHK item per step whose affected files appear in a recorded unit with FAIL class `vacuous` or `host`, asking whether the step's criterion still fails under the mutation recorded for that unit, and citing the unit id. An absent or empty export adds no item. No hook or gate changes.

**Planning personas get maxTurns 120 and write-early guidance (rgh-u0-4, 0.31.123).** `agents/spec-master.md` and `agents/task-master.md` raise `maxTurns` from 40 to 120; every other persona keeps its cap. Each gains a **Write early, in few large writes** bullet: spec-master writes the plan skeleton to `docs/plans/` early and fills it in a few large writes, task-master does the same for dispatch contracts, so a turn cutoff still leaves a usable artifact. No hook or gate changes.

**Journal re-read is optional in the orchestrator prose; 0.31.121 overclaim corrected (ocigf-2, 0.31.122).** `agents/orchestrator.md` now says the reviewer, if present, may check the pasted external run journal block against the journal file and its stated sha256, matching `agents/reviewer.md`'s "You may re-read" wording; the block still never counts as a met acceptance criterion. Correction to the 0.31.121 entry: the "no reviewer-verdict vocabulary" claim holds only for the formatter's own text; cells copied from the journal are neutralized to one line and pipe-free (ocigf-1) and are otherwise verbatim, so they can carry any wording the journal holds. The 0.31.121 entry is left as written. No hook or gate changes.

**External run journal shown to the reviewer as non-authoritative evidence (ocig-3, 0.31.121).** `agents/orchestrator.md` lists an external run journal block as a third non-authoritative input of a reviewer dispatch, beside the sliced issue's text and the advisory review packet. `agents/reviewer.md` gains a sibling bullet: an external run journal is evidence only, never satisfies an acceptance criterion, and the reviewer re-derives every criterion itself. The block comes from the new prototype formatter `prototype/outcomeci-series-gate/journal-evidence.sh` (not shipped; `prototype/` is excluded from the package), which prints a NON-AUTHORITATIVE banner, the journal's path and sha256, and one row per call with its policy decision copied verbatim; it never emits reviewer-verdict vocabulary. No hook or gate changes.

**Quoted payloads re-parsed by a second shell closed (qp-1, 0.31.120).** `hooks/scripts/human-decision-gate.sh` gains `glob_scan_shell_payloads()`: when an unquoted `sh`, `bash` or `dash` (bare or after a `/`) is followed by option words (any word starting with `-` or `+`, words separated by spaces or tabs, matched case-insensitively) ending in a short-option cluster holding `c`, the next word is a payload a second shell re-parses, so its globs are scanned live (quote characters deleted, as the lex-failure branch does) and can name the `human-review` directory or the `DECISION` file. The check only sets the glob flags, so it can add denials but never an allow. QP-1 (`bash -c`) and QP-2 (`sh -c ... tee`) flip to blocked; QP-3 (`sh -c` redirect, which POSIX sh does not glob) is blocked as an accepted fail-closed over-block, and now also asserts that the literal file `D*` was created (`QP-3 literal:`). New frozen family table QPF-1 to QPF-8, one row per branch, each with a real-shell reachability line and its own single-branch mutant. The differential sweep found one new denial and no new allowance, pinned as OB-14. The gate header now says the early exit counts as patterns only unquoted globs and globs in a quoted string handed to a second shell. Declared residuals: (R-QP-a) a pattern expanded by a program that is not a second shell re-parsing a string, and (R-QP-b) a second-shell invocation the rule does not recognise from the text; A3, R-4, R-5 and NL1 remain.

**F-1 predicate branches and quoted payloads pinned (esc-fu-1, 0.31.119).** No gate logic changes. `tests/human-decision-gate.test.sh` gains FP-ext-1, FP-nc-1 and FP-br-1, one `blocked` row per `glob_scan_words()` branch no row pinned alone (extglob groups, nocasematch, a comma-free brace group holding `/`), each killed by its own single-branch mutant; FP-ext-1 and FP-nc-1 carry real-bash reachability lines, while FP-br-1 writes nothing and pins a fail-closed branch. A new `TRACKED-OPEN (not accepted)` section pins QP-1 (`bash -c`) and QP-2 (`sh -c ... tee`) as genuine allowed overwrites through a quoted payload a second shell re-parses, and QP-3 (`sh -c` redirect, which POSIX sh does not glob) as allowed with no overwrite. The gate's header comment again says its residual list is not the whole enumeration and names the quoted-payload class; the N21 section label now reads R-4.

**F-1 glob spellings of the decision file closed (esc-left-3, 0.31.118).** `hooks/scripts/human-decision-gate.sh` gains `glob_names_tokens()`: an unquoted glob, extglob or brace word that could expand to the `human-review` directory or the `DECISION` file now counts as naming that token, so a command like `printf x > .claude/h*/u1/[D]ECISION` no longer passes the substring early exit. Quotedness comes from `command_skeleton()`; matching assumes `nocasematch` and `extglob` (restored afterwards) under `LC_ALL=C`; brace groups expand to their alternatives without `eval`; when the lexer fails, the raw text is scanned with every metacharacter live, except the bodies of heredocs whose delimiter is quoted. A command the predicate names fails closed: past the prompt route and `command_is_provably_benign`, only the sanctioned marker write may allow it, which also closes the comment-carried spelling. `tests/human-decision-gate.test.sh` flips F1a-F1d to blocked, adds one blocked row per frozen family example (FG-a-1 to FG-g-2, plus FG-c-6), each credited by a real-bash overwrite check, narrowing rows FN1-FN6, read and quoted controls FC1-FC6, and OB-1 to OB-13, the accepted over-blocks the differential sweep found; Q20 (`DECISIO{N,}`) is now blocked. New review tool `tests/hdg-differential-sweep.sh` (not wired into validate.sh). Residuals that remain: a cwd-relative write with `human-review` never spelled, a split variable, a backslash spelling, and a newline in the id.

**Gate and test hardening (esf-hardening-3, 0.31.117).** `is_sanctioned_marker_write` in `hooks/scripts/human-decision-gate.sh` now sets `local LC_ALL=C`: under a UTF-8 locale its `[[:space:]]` separators also matched Unicode spaces (U+3000, U+2000-U+200A, U+1680, U+205F, U+2028), which bash does not split words on, so `cat<U+3000>> .claude/reviewed/x.pass <<'EOF'` reached allow. The `MARKER-WS` guard for `\v`, `\f` and `\r` is unchanged and still load-bearing. New case PG23 in `tests/human-decision-gate.test.sh` (C.UTF-8 and C) refuses those spellings and keeps space and tab allowed; every pre-existing case keeps its verdict. `tests/adapter-protocol-parity.test.js` now anchors the pending-review flag fix in the Codex and Cursor ports (`one flag per satisfied review-join`, `leaves a tombstone`, `or subagent dispatch`) and gains an `absent` rule: `clears every such flag` must not appear in either port or the template. The `state_clear_all_pending_review` comment in `hooks/scripts/lib/state-access.sh` now says it clears all flags only on the zero-stamp bootstrap path.

**Resurrected-flag drop timing corrected in the prose (esf-flag-prose fix, 0.31.116).** The protocol template and the Codex and Cursor ports said a re-created pending-review flag is dropped on the next `Stop` or reviewer dispatch, and that under `off` the drop runs only at `Stop`. `reviewer-route-gate-core.sh` runs the resurrection guard on every subagent dispatch, before its `off` check, so the prose now says `Stop` or any subagent dispatch, under `off` too, and notes that a re-created flag never blocks the next gated dispatch (that dispatch drops it first). The ports also gain the template's tombstone sentence and the `off` exception.

**Pending-review flag prose matches the bounded clear (esf-flag-prose, 0.31.115).** The protocol template, the Codex and Cursor ports and `agents/orchestrator.md` no longer say the reviewer "clears every such flag": the stop clears one flag per satisfied review-join stamp, oldest first, all flags only on the zero-stamp bootstrap path; flags are not bound to units; a flag re-created after a hook deletion is dropped and logged as `flag-resurrected-dropped=<id>` (this drop also runs at `Stop` under review gating off, now stated beside the "ignored, not deleted" line); tombstones are never garbage-collected. The orchestrator writes the background-dispatch `defer:` only into a flag that currently exists. Also from the esc-chat-3 review: the continuation-line rule now says no non-ASCII character before the first ASCII letter or digit (leading spaces and any letter case are screened), step 6 says how to read `$CLAUDE_PROJECT_DIR` in the main session and to fall back to the terminal route if empty, and the template says the decision gate blocks every subagent (matching `agents/reviewer.md`). No hook or code change.

**In-session escalation flow in the prose (esc-chat-3, 0.31.114).** `agents/orchestrator.md`'s ESCALATE-TO-HUMAN steps now print the `.escalated` marker, `CHANGES.md` and `EXAMPLES.md` verbatim in chat, ask one `AskUserQuestion` (route `approve`/`reject`/`direct`/`decide later`; an examples question with options `reviewed` and `skipped` only when `EXAMPLES.md` exists; free text is asked again, never interpreted), then make the prompt-confirmed decision write: one Bash heredoc carrying `via: prompt`, with an absolute target whose prefix is `$CLAUDE_PROJECT_DIR` exactly, that `human-decision-gate.sh` answers with Claude Code's permission prompt. On No, a gate deny (modes other than `default`, `acceptEdits`, `auto`; `plan` because it is read-only, so there is no write approval to make) or "decide later", it falls back to the terminal `printf` template and the dashboard. The "never run `run.sh` yourself" and verbatim `examples:` relay rules are unchanged. `agents/reviewer.md`, the protocol template's "Resolving an escalation" section and the Codex and Cursor ports name the third authoring path and `via: prompt`; the ports say it exists only under Claude Code. `tests/adapter-protocol-parity.test.js` probes `via: prompt` and `prompt-confirmed decision write`. The route still ships behind the pending esc-chat-1 Bash-ask measurement.

**Prompt-route byte screen made locale-independent (esf-gate-bytes, 0.31.113).** `hooks/scripts/human-decision-gate.sh` gains `forbidden_bytes()`, which sets `local LC_ALL=C` and refuses, bytewise whatever locale the gate inherits, C0/DEL, C1 (U+009B CSI included), U+2028/9, and the zero-width and bidi characters (U+200B-U+200F, U+202A-U+202E, U+2060, U+2066-U+2069, U+FEFF, U+061C) on the `by:`, `reason:` and every continuation line of a prompt-route body; a continuation line holding a non-ASCII byte before its first ASCII letter or digit is refused too (NBSP, U+3000 and other lookalike lead-ins; a line that starts with a non-ASCII letter fails closed to the terminal route). `bin/microworld-dashboard/decision-block.js` refuses exactly the same sets (`CONTROL_RE` widened, new `LEAD_NONASCII_RE`). `is_sanctioned_marker_write` now refuses `\v`, `\f` or `\r` on the marker write's first line, which `[[:space:]]` accepted although bash does not split on them. `tests/human-decision-gate.test.sh` adds PG20 (locale matrix C, POSIX, C.UTF-8, plus PG20-gb18030: U+2028 under a localedef-built zh_CN.GB18030, the one reachable locale where `local LC_ALL=C` changes a verdict; it prints `SKIP locale (no localedef)` when localedef or the GB18030 charmap is missing), PG21 (lookalike lead-ins) and PG22 (marker separators), and PG19 now also builds every composer-refused corpus entry raw and expects the gate to block it (one frozen exemption, NUL). Every pre-existing case keeps its verdict.

**Pending-review flag resurrection closed (esf-flag-fix, 0.31.112).** A reviewer's bounded clear deletes one flag per satisfied stamp, and flags are keyed by agent id, not unit, so it can delete another unit's flag; an orchestrator `defer:` written into that path afterwards re-created it, leaving one flag more than unreviewed units and blocking the next gated dispatch. Every hook-side flag deletion (the M3 bounded clear, the bootstrap clear-all, the Stop `skip:` arm) now leaves a flag tombstone `.pending-review-cleared.<agent-id>` (new `state_tombstone_pending_review`). `state_drop_resurrected_flags` deletes any flag with a matching tombstone and logs `flag-resurrected-dropped=<id>`; it runs at the top of the main `Stop` branch and before the reviewer-route-gate flag glob (the two `# RESURRECTION-GUARD` lines). A gated agent's genuine completion re-arms: `state_write_pending_review` overwrites a tombstoned id's flag with gate content and removes the tombstone. The Stop block and grant-denied messages now say flags are not bound to units and that `defer:`/`skip:` go only into a flag that exists. The tombstone pattern is gitignored and added to `OPERATIONAL_GITIGNORE_PATTERNS`. New `tests/pending-review-resurrection.test.sh` (R1 replays the incident, R2-R7), wired into `tests/validate.sh`.

**Prompt-gated decision write hardened (esc-chat-2b, 0.31.111).** Three gaps from the esc-chat-2 review, closed in both `hooks/scripts/human-decision-gate.sh` and `bin/microworld-dashboard/decision-block.js` so the composer never emits a command the gate refuses. (1) Reason and continuation lines now ban control characters, as `by:` already did: an ESC/CR sequence could repaint the prompt into a line the file does not hold. (2) The first-line separators are `[ \t]`, a deliberate tightening of the plan's `[[:space:]]`, which also matched `\v`, `\f` and `\r`; bash does not split words on those, so `cat\v> <path>` (a vertical tab) reached ask and, once approved, created an empty target before failing with rc 127. (3) The prompt-route target must be absolute, with a prefix equal to `$CLAUDE_PROJECT_DIR`: a relative target resolved against the Bash tool's cwd, which the gate cannot see, while eligibility was checked under the project dir. The composer's `via: 'prompt'` command now requires `context.projectDir` and emits that absolute path; it also refuses an empty `by`, a reasonless reject/direct and an approve carrying a reason. Also closed: reserved-key screening on continuation lines is ASCII case-insensitive and tolerates leading and pre-colon spaces, the `.escalated` marker's id field must equal the path id, and a symlinked packet or `human-review` directory denies. New cases PG13-PG19 (PG19 is a composer/gate agreement corpus), each proven by a mutation; every pre-existing case keeps its verdict. The esc-chat-1 Bash-ask measurement is still owed before release.

**Prompt-gated in-session escalation decision write (esc-chat-2, 0.31.110).** `hooks/scripts/human-decision-gate.sh` gains one branch, `is_prompt_eligible_decision_write`: for the composer's exact decision heredoc carrying `via: prompt`, from the main session in mode `default`, `acceptEdits` or `auto` only (plan, bypassPermissions, dontAsk, empty and unknown modes deny), against a standing `.escalated` marker whose timestamp matches and a packet with no decision file yet, it emits `permissionDecision: "ask"` and logs `decision-gate-asked` before the human answers. It never allows; everything else keeps today's deny, and the Write/Edit branch is unchanged. `decision-block.js` admits `via: 'prompt'` and exports `composeHeredocCommand`. Pinned by cases PG1-PG12 plus a mutation control in `tests/human-decision-gate.test.sh`. This branch ships behind the pending esc-chat-1 Bash-ask measurement: the committed probe record and its ship gate are still owed before release.

**`version-stamp-discipline` skill (saa-u9, 0.31.109).** New `skills/version-stamp-discipline/SKILL.md` covers both P3 halves: the `version-stamp-check.sh` verdicts (including `ok touched: no`) and a runnable CHANGELOG-entry command. `lead-programmer` preloads it; `reviewer` references it on demand in the body (frontmatter unchanged). G2 declined (install-antislop decision stands).

**Reviewer on-demand `antislop:code-review` (saa-u8, 0.31.108).** `agents/reviewer.md` gains one body bullet: after the verdict is decided, and only when the unit names an originating spec/issue, the reviewer may run `antislop:code-review` as one advisory section (findings to the `.pass` notes) that never flips PASS/FAIL. Frontmatter unchanged; not added to `skills:`.

**Skill access gaps closed (saa-u7, 0.31.107).** `milestone-auditor` preloads `antislop:ubiquitous-language` (advisory, prose mode; the skill now lists it as a prose-mode consumer), `task-master` gets an on-demand `antislop:handoff` cutoff bullet, `scribe` references `antislop:codebase-design` on demand (not preloaded), and `spec-master` references `antislop:diagnosing-bugs` on demand, replacing the stale "no new mattpocock slot" sentence.

**Agent-audit script relocated to `hooks/scripts/` (saa-u3, 0.31.106).** `scripts/agent-audit.sh` moved to `hooks/scripts/agent-audit.sh` so it ships, installs and updates with the existing hook-script mechanism and the `agent-auditor` persona works in adapted projects (`bash .claude/hooks/scripts/agent-audit.sh`). The script now resolves the project dir in both the repo and `.claude/` layouts and sources its lib from its own directory. Not hook-registered.

**YAML-valid MCP placeholder (saa-u2, 0.31.105).** The `mcpServers` placeholder line in `agents/explorer.md` and `templates/researcher.md.tmpl` is now a YAML comment (token unchanged), so the shipped frontmatter parses and `antislop:explorer` gets its tool allowlist. `applyMcpPlaceholder` renders both the comment and legacy bare forms; `tests/validate.sh` no longer exempts explorer and also YAML-checks templates.

**Inlined skills in Codex/Cursor ports (saa-u5).** The `lead-programmer` and `reviewer` ports now inline the `coding-discipline`, `tdd` and `roast-work` SKILL.md bodies between `inlined-skill` sentinels; `tests/adapter-skill-parity.test.js` (wired into `tests/validate.sh`) enforces byte-parity.

**Stale skill name fixed (saa-u6).** `skills/pathfinder/SKILL.md` and the task-master entry in `CONTEXT.md` now say `to-tickets` instead of `to-issues`. No version bump.

**Direction-aware plugin-version message (saa-u4).** `hooks/scripts/session-start.sh` now tells the user to run `claude plugin update antislop@antislop-marketplace --scope <scope>` when the installed plugin is older than the adapted project version, instead of pointing at `/antislop:update-antislop` (which refuses a downgrade). No version bump.

**CI fetches full history (192624f).** `.github/workflows/validate.yml` now sets `fetch-depth: 0` on checkout so history-dependent tests can resolve historical shas. No version bump.

### Changed
- **`.github/workflows/validate.yml`**: `actions/checkout` uses `fetch-depth: 0`.
- **`tests/validate.sh`**: new section FAILs when a `.claude/skills/<d>` mirror diverges from `skills/<d>` (saa-u1).

**0.31.104 — fold in the non-blocking reviewer notes from rgo-6 (rgo-7).** Enforce-mode behaviour is unchanged.

### Changed
- **README.md** "Review gating off": the still-armed and inert lists now match `commands/gate.md`, the banner, `CONTEXT.md` and ADR-0038 ("review-join verdict check", adds "privileged-name").
- **ADR-0038**: the inert item reads "review-join verdict check in `stop-gate.sh`" (the stamp is written by `reviewer-route-gate.sh`).
- **`templates/persona-protocol.md`**: FAIL-record "(both modes)" becomes "(both orchestration modes)"; inlined copies re-rendered.
- **`tests/review-gating-off.test.sh`**: case (l2) pins the banner's still-armed list.

**0.31.103 — fold in the non-blocking reviewer advisories from rgo-1..rgo-5 (rgo-6, cleanup for docs/plans/2026-09-29-gateless-mode.md).** Enforce-mode behaviour is unchanged.

### Changed
- **One "still armed under review gating off" list**: `commands/gate.md`, the `session-start.sh` banner, `CONTEXT.md` and ADR-0038 now all name `protected-paths.sh`, `harness-integrity-gate.sh` and config-drift detection, `reviewed-path-gate.sh`, the reviewer-dispatch identity and privileged-name guards, and the stop-gate test+lint check.
- **`adapters/codex/agents-md-fragment.md`**, **`adapters/cursor/rules/persona-protocol.mdc`**: name only the privileged-name guard as still armed (the ports leave the lead-programmer-spawns-reviewer half to instructions).
- **`agents/orchestrator.md`** and its Codex/Cursor ports: under `off`, quote the reviewer's PASS line verbatim in the scribe dispatch.
- **`agents/orchestrator.md`**, **`agents/reviewer.md`**: read the mode key with the `Read` tool (Bash naming the protected config is refused).
- **`agents/reviewer.md`**: "(both modes)" bullet headings become "(both orchestration modes)".
- **`commands/gate.md`**: `disable-model-invocation: true`.
- **`hooks/scripts/human-decision-gate.sh`**: the `reviewGating.mode` read now runs only after a Write/Edit path or Bash text has hit a DECISION, not on every call.
- **`tests/review-gating-off.test.sh`**: (k) Write-tool DECISION case, (m) string `reviewGating` shows no banner, (n) `commands/gate.md` names no CLI or Bash-redirect route.
- **`docs/harness-glossary.md`**: junk values resolve to `enforce` at the consuming gates (`bin/harness-integrity.sh` shows them as drift); ADR-0038 says "review-join stamp".
- **`.claude/`** mirrors and the project config's `fileHashes`: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.102 -> 0.31.103.

**0.31.102 — describe review gating off in the persona prose and every hand-synced port (rgo-4, Step 4 of docs/plans/2026-09-29-gateless-mode.md).** Each surface gains one conditional paragraph opening `When reviewGating.mode is off (review gating off)` that restates the exact-`off` rule, makes the reviewer's verdict advisory (no `.pass`/`.fail`/`.blocked`/`.escalated` marker, no ESCALATE-TO-HUMAN), and names the inert and still-armed gates. Enforce-mode prose is unchanged.

### Changed
- **`templates/persona-protocol.md`**: paragraph at the end of "Review ownership" (no new section, so no protocol-matrix change); covers the loss of `.fail` history under `off`.
- **`agents/orchestrator.md`**: advisory fix loop; at a unit's second advisory FAIL, list the rest under `Unresolved advisory findings` and move on, no human stop.
- **`agents/reviewer.md`**: no marker writes, never ESCALATE-TO-HUMAN, INSUFFICIENT-CONTEXT advisory only.
- **`agents/scribe.md`**: close on a verbatim reviewer PASS line, comment labelled `advisory PASS (review gating off)`.
- **`adapters/codex/agents-md-fragment.md`**, **`adapters/cursor/rules/persona-protocol.mdc`**, **`adapters/{codex,cursor}` reviewer and orchestrator ports**: same content in each port's format, listing only the gates the port ships.
- **`tests/adapter-protocol-parity.test.js`**: `reviewGating.mode is off` probe on the Review-ownership row for both ports.
- **`.claude/agents/`**, **`.claude/persona-protocol*.md`**, **`.claude/protocol-digest.md`** and the project config's `fileHashes`: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.101 -> 0.31.102.

**0.31.101 — add the review-gating operator surfaces: `session-start.sh` banner, `/antislop:gate` command, installer question and README section (rgo-3, Step 3 of docs/plans/2026-09-29-gateless-mode.md).** Under `reviewGating.mode` `off` (same canonical read: only the exact string `off`), `session-start.sh` adds one `additionalContext` line containing `review gating: off`; absent, `enforce` and junk print nothing. The new `commands/gate.md` changes the protected project config through the main session's `Edit` tool only (human-confirmation prompt, no CLI or Bash write route), lists standing pending-review flags and undecided escalation packets, warns rather than refuses, warns that stale flags and join stamps left by off mode apply again when flipping back to `enforce`, and explains the config-drift block until the human commits and starts a new session.

### Changed
- **`hooks/scripts/session-start.sh`**: `review gating: off` banner.
- **`commands/gate.md`** (new), **`skills/install-antislop/SKILL.md`** (step 6 question; key written only for `off`), **`README.md`** ("Review gating off (gateless mode)").
- **`tests/review-gating-off.test.sh`**: new case (l) across `off`, `enforce`, absent and junk.
- **`.claude/hooks/scripts/`** mirror and the project config's `fileHashes`: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.100 -> 0.31.101.

**0.31.100 — make `task-gate.sh`, `dispatch-hygiene.sh`'s H3 check and `human-decision-gate.sh` inert under `reviewGating.mode` `off` (rgo-2, Step 2 of docs/plans/2026-09-29-gateless-mode.md).** Each reads the key with the same canonical expression as rgo-1 — only the exact string `off` disables; an absent key, missing or unreadable config, and any other value resolve to `enforce`, whose behaviour is unchanged. Under `off`: `task-gate.sh` exits 0 after its harness-arm and config-existence guards (no PASS marker is owed); `dispatch-hygiene.sh` skips only H3 (the re-dispatch-of-a-passed-unit check), while H1, H2, H4 and the dispatch-audit.log lines still run; `human-decision-gate.sh` exits 0 right after reading its input — its first and only config read, since under `off` there is no escalation and hence no human decision file to protect.

### Changed
- **`hooks/scripts/task-gate.sh`**, **`hooks/scripts/dispatch-hygiene.sh`**, **`hooks/scripts/human-decision-gate.sh`**: `reviewGating.mode` read, `off` makes the review-enforcement part inert.
- **`tests/review-gating-off.test.sh`**: new cases (h)-(k) across `off`, `enforce`, absent and junk.
- **`.claude/hooks/scripts/`** mirrors and the project config's `fileHashes`: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.99 → 0.31.100.

**0.31.99 — add the `reviewGating.mode` config key (`enforce|off`, absent ⇒ `enforce`) and make stop-gate's and reviewer-route-gate's review-enforcement branches inert under `off` (rgo-1, Step 1 of docs/plans/2026-09-29-gateless-mode.md).** Reuses spec 6's reserved key (already a disarm-surface field in `bin/harness-integrity.sh`, so a flip stays visible as config-drift). Every consumer reads it with one canonical expression — only the exact string `off` disables; an absent key, missing or unreadable config, and any other value (junk such as `"OFF "` included) resolve to `enforce`. Under `off`: the reviewer SubagentStop's review-join verdict check allows, the main-session Stop pending-review block is skipped, a gated SubagentStop writes no pending-review flag, and reviewer-route-gate's unit-exclusivity block and `.review-join.*` stamping (including the advisory stamp) are skipped. Unchanged in both modes: the microworld deferred-result block, the WIP sentinel, the config-drift block, test+lint, the Claude entry script's identity guards, the reviewer `name:` check and the privileged-name guard. This repo's own config gains no key and stays `enforce`.

### Added
- **`templates/persona-config.schema.json`**: new optional `reviewGating` object with `mode` enum `["enforce","off"]`, default `"enforce"`.
- **`tests/review-gating-off.test.sh`** (new, registered in `tests/validate.sh`): fixture matrix asserting the `off` cases are inert and that `enforce`, absent and junk all keep today's blocking, plus identity-guard and test+lint retention under `off`.

### Changed
- **`hooks/scripts/lib/stop-gate-core.sh`**, **`hooks/scripts/lib/reviewer-route-gate-core.sh`**: `reviewGating.mode` read inside the governed branches only.
- **`.claude/hooks/scripts/lib/*`**, **`adapters/{codex,cursor}/hooks/scripts/lib/{stop-gate-core,reviewer-route-gate-core}.sh`**, and the project config's `fileHashes`: regenerated via `node bin/cli.js --update --force-render`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.98 → 0.31.99.

**Record the agent-memory-dirt-blocks-pass narrowing as ADR-0037, amend ADR-0015, and add its harness-glossary entries (memdirt-3, Step 3 of docs/plans/2026-09-27-agent-memory-dirt-blocks-pass.md).** Closes the spec: ADR-0037 records why memdirt-1/memdirt-2's narrowing of the v3 clean-tree precondition is sound — quoting ADR-0015's originating whole-tree rationale verbatim, explaining why the unit-exclusivity invariant it rests on never covered a persona's own memory-scope writes, restating the conditional exception (a memory path that is itself a unit's deliverable still gets the unexcluded whole-tree check), and recording the rejection of both gitignoring `.claude/agent-memory/` entirely (the harness-injected "shared … via version control" instruction is the deciding ground) and having the reviewer auto-commit stray memory dirt (an ADR-0002 custody breach and the measured shared-worktree stash race). ADR-0015 gains an `**Amended by**` pointer to ADR-0037, amending only the whole-tree check's rationale's reach, not its commit-anchoring mechanism. `docs/harness-glossary.md` gains two new entries, **clean-tree precondition** and **ambient dirt**, and folds **memory-scope write** into the existing **agent-memory write** entry as a synonym, updating that entry's closing parenthetical from a live problem statement to a historical one citing ADR-0037. `CONTEXT.md` is deliberately untouched — all three terms are harness mechanics per its own `:498-510` routing note. No version bump: none of `docs/adr/`, `docs/harness-glossary.md`, or `CHANGELOG.md` is a version-stamped path.

### Added
- **`docs/adr/0037-agent-memory-excluded-from-clean-tree-precondition.md`** (new): records the narrowing decision, its rejected alternatives, and the conditional exception.
- **`docs/harness-glossary.md`**: new **clean-tree precondition** and **ambient dirt** entries; **agent-memory write** entry gains a **memory-scope write** synonym and an updated, now-historical closing parenthetical citing ADR-0037.

### Changed
- **`docs/adr/0015-commit-anchored-pass-markers.md`**: adds an `**Amended by**` pointer to ADR-0037 (rationale's reach only; mechanism unchanged).

**0.31.98 — fix a vacuous grep in memdirt-1's own acceptance criterion 6 (memdirt-1-fix, FAIL-fix round on Step 1 of docs/plans/2026-09-27-agent-memory-dirt-blocks-pass.md).** Independent review found the literal substring `the exclusion` did not actually occur in `agents/reviewer.md`: the only near-miss was capitalized as a sentence-opener ("The exclusion is deliberate and narrow"), which `git grep -F`'s case-sensitive exact-substring match cannot see. Rejoined that sentence to the preceding one with a semicolon so the clause now reads "...uncommitted change; the exclusion is deliberate and narrow: ...", preserving meaning while making the lowercase literal appear. No other criterion's counts changed.

### Changed
- **`agents/reviewer.md`**: reworded the On-PASS bullet's exclusion-rationale sentence so `the exclusion` occurs as a literal, lowercase substring.
- **`.claude/agents/*.md`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.97 → 0.31.98.

**0.31.97 — narrow the v3 clean-tree PASS-marker precondition to exclude `.claude/agent-memory/**`, and add a memory-commit discipline rule to both protocol sources (memdirt-1, Step 1 of docs/plans/2026-09-27-agent-memory-dirt-blocks-pass.md).** The reviewer's whole-tree `git diff --quiet HEAD` check let a stray uncommitted memory note from an unrelated persona's session block an otherwise-correct unit's PASS — measured at least 5 times in one orchestration session, and already diagnosed unactioned in a unit #257 PASS-note ~7 weeks ago. The check now runs `git diff --quiet HEAD -- ':/' ':(exclude,top).claude/agent-memory'` (root-anchored on both sides; the CWD-dependent `-- . ':(exclude)…'` form silently reports a clean tree from a subdirectory and must not be used), except when the unit's own affected files name a path under `.claude/agent-memory/`, in which case the unexcluded whole-tree form still applies because the memory file is then the deliverable. Both protocol sources (`templates/persona-protocol.md`, `templates/persona-protocol-slim.md` — the slim source is needed because `scribe` is slim-tier and also memory-granted) gain a byte-identical sentinel sentence instructing every memory-granted persona to commit its own memory-scope writes, in their own commit, before ending its turn, phrased without naming another protocol section header so `assertNoDanglingCrossReferences` cannot throw for a matrix row that drops one.

### Changed
- **`agents/reviewer.md`**: narrowed the clean-tree precondition's summary bullet and On-PASS command to exclude `.claude/agent-memory/**`, conditionally, per above.
- **`templates/persona-protocol.md`**, **`templates/persona-protocol-slim.md`**: appended the memory-commit discipline rule to the existing "A note on `memory`" section.
- **`.claude/agents/*.md`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.96 → 0.31.97.

**0.31.96 — correct the `ok`-verdict gloss added to `agents/lead-programmer.md` and `agents/scribe.md` by item17-3 (item17-3-fix-fail, FAIL-fix round on docs/plans/2026-09-25-item17-constitution-p3-rescope.md's Step 3).** Independent review found item17-3's new bullets overstated `hooks/scripts/version-stamp-check.sh`'s coverage: they read `ok` as clearing all of **version-stamp discipline**, but the script has no CHANGELOG logic at all (`grep -c CHANGELOG hooks/scripts/version-stamp-check.sh` → 0) — it checks only the version-bump half, exactly as `CONTEXT.md:147-148` already records honestly. `agents/scribe.md` additionally claimed `violation` could fire on a missing CHANGELOG entry, which the script cannot do. Both bullets now say `ok` clears only the version-bump half, name the CHANGELOG-entry half as unmechanized, attribute `violation` to the bump alone, and tell the reader to treat `unknown` as unverified and note it in their report (rather than merely warning not to read it as `ok`).

### Changed
- **`agents/lead-programmer.md`**, **`agents/scribe.md`**: corrected the `ok`/`violation`/`unknown` gloss to match the script's actual (bump-only) coverage.
- **`.claude/agents/lead-programmer.md`**, **`.claude/agents/scribe.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.95 → 0.31.96.

**Make a `version-stamp-check.sh` `violation` verdict name the offending commit(s) and path(s) (item17-4-name-p3-offenders, Step 4 of docs/plans/2026-09-25-item17-constitution-p3-rescope.md).** Closes the one Step 2 criterion the shipped script did not meet: a `violation` over a multi-commit range previously said only `touched: yes`, leaving the caller to hand-write a `rev-list` loop to find which commit and which file actually violated. The output line gains a trailing `offenders:` field — `<short-sha>:<path>` pairs, comma-separated when multiple, computed inside the existing per-commit loop from the commits it already finds to have `cold == cnew` — while the five existing fields keep their positions unchanged. `offenders:` reads `-` for every `ok` and `unknown` verdict. `tests/version-stamp-check.test.sh`'s `run_case` regex was widened to admit the new trailing field *before* the script was touched, confirming all 14 pre-existing behavioural cases still passed against the old (five-field) output first; all 5 pre-existing mutation controls (`mc1`-`mc5`) were then re-verified individually against their actual output lines, not just the suite's exit code, per `mc1`'s documented silent-degradation risk. A new mutation control (`mc6`) disables the offender-append statement alone and confirms the real-history check (`61ff35a~1..e9f07c2`, which touches `agents/spec-master.md` and `agents/milestone-auditor.md`) stops naming `61ff35a` while the verdict itself stays `violation` — proving the field is computed, not hardcoded. No version bump: neither `hooks/scripts/` nor `tests/` is a version-stamped path, per the precedent this same script's own 0.31.76 entry already states.

### Changed
- **`hooks/scripts/version-stamp-check.sh`**: adds a trailing `offenders:` field to all seven output lines; collects `<short-sha>:<path>` pairs for per-commit violations inside the existing loop.
- **`tests/version-stamp-check.test.sh`**: widened `run_case`'s regex to admit the new field; added mutation control `mc6` (offender-collection disabled, checked against real history).
- **`.claude/hooks/scripts/version-stamp-check.sh`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.

**0.31.95 — wire the shipped version-stamp check into the two personas that commit version-stamped changes (item17-3-wire-p3-check, Step 3 of docs/plans/2026-09-25-item17-constitution-p3-rescope.md).** `hooks/scripts/version-stamp-check.sh` shipped 2026-09-23 but no persona instruction named it, so the detector never ran before review — the reviewer kept adjudicating the missing-bump class by hand (`reviewer-changes-examples-lean-1`, `-lean-2`). `agents/lead-programmer.md`'s ready-for-review bullet now tells the lead-programmer to run `bash hooks/scripts/version-stamp-check.sh baseline..HEAD` (reusing its packet's own range) before reporting whenever the range touched a **version-stamped file**, and to read `ok`/`violation`/`unknown` correctly (`unknown` is never `ok`). `agents/scribe.md` gains the equivalent conditional instruction, phrased so it does not depend on the `lead-programmer` persona existing (constitution P4). No new detector, no hook registration, and `agents/reviewer.md`/`templates/persona-protocol.md` are deliberately untouched — a reviewer-side check would recreate the exact FAIL cost this item removes.

### Changed
- **`agents/lead-programmer.md`**: ready-for-review bullet now instructs running `version-stamp-check.sh baseline..HEAD` before reporting when a version-stamped file was touched.
- **`agents/scribe.md`**: new conditional bullet with the equivalent instruction, self-contained (no dependency on `lead-programmer`).
- **`.claude/agents/lead-programmer.md`**, **`.claude/agents/scribe.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.94 → 0.31.95.

**0.31.94 — state the `Agent`-naming vs `SendMessage`-addressing distinction in the orchestrator's reviewer re-tasking discipline (item14-1-naming-vs-addressing, Step 1 of docs/plans/2026-09-25-item14-gh304-roster-check.md).** A 2026-09-25 adversarial review proposed reverting `agents/orchestrator.md`'s "check the roster before resuming" paragraph, on the premise that the existing unnamed-`Agent`-dispatch default already covers the gh-304 incident. That premise is false: the default governs `Agent` dispatch, where `name:` is an omittable parameter, while `SendMessage` addresses an existing agent by name by construction and has no "unnamed" option — so the default cannot apply to the `SendMessage` path the gh-304 incident actually occurred on. The revert is rejected; instead `agents/orchestrator.md` gains one explicit sentence stating the distinction, directly ahead of the "Reviewer re-tasking discipline" / "Check the roster before resuming" paragraph, which is otherwise unchanged (including its name-collision auto-suffix residual note). `CONTEXT.md` gains distinct **dispatch naming** and **resume addressing** entries, cross-referencing the existing **roster** entry and the gh-304 incident. Adapter ports (`adapters/codex/agents/orchestrator.toml`, `adapters/cursor/agents/orchestrator.md`) do not restate this passage and are left untouched.

### Changed
- **`agents/orchestrator.md`**: new sentence contrasting `Agent`-dispatch naming with `SendMessage` resume addressing, ahead of the unchanged "Reviewer re-tasking discipline" / roster-check paragraph.
- **`CONTEXT.md`**: new **dispatch naming** and **resume addressing** entries.
- **`.claude/agents/orchestrator.md`**: regenerated via `node bin/cli.js --update --force-render`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.93 → 0.31.94.

**0.31.93 — correct the prose that still claimed a `.fail` overwrite (item12-3-correct-overwrite-prose, Step 3 of docs/plans/2026-09-25-item12-fail-marker-append.md, as amended by Amendment A).** item12-1 and item12-4 made the `.fail` record append rather than truncate end-to-end, but three prose surfaces still described the old truncating behaviour: `agents/spec-master.md`'s "Debug spec on 2-FAIL-cap escalation" bullet said "a second FAIL overwrites the first … no append/rotation mechanism exists", and `skills/fail-triage/SKILL.md`'s VERIFY step repeated the same claim. Both now describe the record as append-only. Per Amendment A's A3.1, `templates/persona-protocol.md`'s § "FAIL record" — which never made the overwrite claim, so this is a pure addition — now states explicitly that the record appends a block per FAIL verdict rather than overwriting the previous one, so the FAIL count is readable across sessions; propagated via `node bin/cli.js --update --force-render` to the regenerated `.claude/persona-protocol.md` and the four persona mirrors whose `PROTOCOL_SECTIONS_BY_PERSONA` row includes the FAIL-record section (`orchestrator`, `reviewer`, `spec-master`, `task-master` — `lead-programmer` and `milestone-auditor` drop that section and carry nothing to update). The two adapter protocol ports (`adapters/codex/agents-md-fragment.md`, `adapters/cursor/rules/persona-protocol.mdc`) are deliberately untouched, per the plan's own note that their wording is a purpose statement, not an overwrite claim. `CONTEXT.md` gains distinct **FAIL record** (the file, now multi-block) and **FAIL block** (one attempt) entries.

### Changed
- **`agents/spec-master.md`**: "Debug spec on 2-FAIL-cap escalation" bullet now describes the `.fail` record as append-only.
- **`skills/fail-triage/SKILL.md`**: VERIFY step corrected to match.
- **`templates/persona-protocol.md`**: § "FAIL record" gains a sentence stating the append behaviour and cross-session readability (A3.1).
- **`CONTEXT.md`**: new **FAIL record** and **FAIL block** entries.
- **`.claude/agents/orchestrator.md`**, **`.claude/agents/spec-master.md`**, **`.claude/agents/task-master.md`**, **`.claude/agents/reviewer.md`**, **`.claude/persona-protocol.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.92 → 0.31.93.

**0.31.92 — repoint the reviewer's documented `.fail` write at the appending template (item12-4-reviewer-append-shape, Amendment A Step 4 of docs/plans/2026-09-25-item12-fail-marker-append.md).** item12-1 taught `state_append_unit_marker()` to append instead of truncate, but that helper was never on the reviewer's documented write path: `agents/reviewer.md`'s "On FAIL" bullet named no command literal at all, only a content spec, so a reviewer following it verbatim inferred the truncating `cat >` shape from the nearest examples (the PASS printf template and the glossary's sanctioned-template entry). `agents/reviewer.md`, `adapters/cursor/agents/reviewer.md`, and `adapters/codex/agents/reviewer.toml` now document the appending `cat >>` heredoc literal, each with its own dot-dir, plus an explicit "exactly once per verdict" instruction so a retry cannot double-count. `docs/harness-glossary.md`'s **sanctioned marker-write template** entry no longer under-states `is_sanctioned_marker_write()`: it now documents both the truncating and appending redirect forms, which the gate has permitted since the template's introduction — no gate change was needed or made. New test coverage: `tests/reviewed-path-gate.test.sh` (cases 13c/13d, the documented literal is reviewer-granted and lead-programmer-blocked), `tests/human-decision-gate.test.sh` (N4b/N18b, the literal is recognized as sanctioned and a non-`cat` variant targeting the same file is not), and a new `tests/fail-marker-format-parity.test.sh` proving the heredoc and `marker-write.sh` paths produce byte-shape-compatible, `bin/fail-count.sh`-countable records. Both directions of the fix's non-vacuity were proven by mutation and reverted. `hooks/scripts/lib/state-access.sh`, `hooks/scripts/marker-write.sh`, `bin/fail-count.sh`, and `templates/persona-protocol.md` are untouched — this unit corrects only the reviewer's documented literal and the glossary entry describing it.

### Changed
- **`agents/reviewer.md`**: "On FAIL" bullet now documents the appending `cat >>` heredoc literal and an "exactly once per verdict" instruction.
- **`adapters/cursor/agents/reviewer.md`**, **`adapters/codex/agents/reviewer.toml`**: same appending literal, each with its own dot-dir (hand-maintained, not rendered by `bin/cli.js`).
- **`docs/harness-glossary.md`**: **sanctioned marker-write template** entry now documents both redirect forms and that `.fail` uses the appending one.
- **`tests/reviewed-path-gate.test.sh`**, **`tests/human-decision-gate.test.sh`**: new cases pinning the documented literal's gate behavior.
- **`tests/fail-marker-format-parity.test.sh`** (new): format parity between the heredoc and `marker-write.sh` `.fail` write paths; registered in `tests/validate.sh`.
- **`.claude/agents/reviewer.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.91 → 0.31.92.

**0.31.91 — name the unit-exclusivity and advisory-reviewer axes (item10-1-name-the-two-axes, Step 1 of docs/plans/2026-09-25-item10-review-join-stack.md).** A 2026-09-25 adversarial review misread the protocol as claiming both "one unit at a time" and building concurrency machinery on the assumption it's violated — a false conflation, since the two statements govern different axes (how many units are mid-review, vs. how many reviewers sit on one unit) that the docs never named explicitly. `templates/persona-protocol.md`'s "Review ownership" section now states both axes by name, citing [ADR-0016](docs/adr/0016-per-unit-review-join.md) for the advisory-second-reviewer liveness trap the second axis closes, and clarifying that [ADR-0028](docs/adr/0028-scoped-marker-relevance-leaked-stamp-asymmetry.md)'s scoped-marker-relevance fix was caused by `tests/marker-write.test.sh` leaking fixture markers, not by concurrent reviewers. `CONTEXT.md` gains distinct **unit-exclusivity axis** and **advisory-reviewer axis** entries. No rule changes; `stop-gate-core.sh` and both ADRs are untouched. Item 10 absorbs item 8 per the spec's own header — there is no separate item08 document.

### Changed
- **`templates/persona-protocol.md`**: "Review ownership" section names both axes, citing ADR-0016 and ADR-0028.
- **`CONTEXT.md`**: new **unit-exclusivity axis** and **advisory-reviewer axis** entries.
- **`.claude/agents/*.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.90 → 0.31.91.

**0.31.90 — agent-memory completion-record pruning policy and a non-blocking size warning (item05-3-pruning-policy, Step 3 of docs/plans/2026-09-25-item05-agent-memory-dedup.md).** Per-unit completion records ("unit X passed") accumulate in `memory: project` personas' notes indefinitely — they are changelog material, derivable from the `.pass` marker and `CHANGELOG.md`, not memory. `agents/lead-programmer.md`, `agents/spec-master.md`, and `agents/task-master.md` now each name completion records as out-of-scope for their memory notes; `agents/scribe.md` gains an explicit prune-on-release duty (hand-review only, never bulk-delete — retroactive deletion of existing entries remains a human decision per the spec's Open Question 1). A new `bin/agent-memory-size-check.sh` warns on stderr, per-namespace, when a `.claude/agent-memory/<persona>/` directory exceeds 512K, but always exits 0 — memory hygiene is advisory, never a gate; it degrades gracefully (exits 0, silent) when `.claude/agent-memory/` is absent. `tests/validate.sh` runs its regression test (`tests/agent-memory-size-check.test.sh`) and the check itself (informational only, ignored for `fail`) against the real repo. This unit is independent of item05-1/item05-2 (the namespace-merge units); item05-1 found the merge unsafe (a stale user-scope plugin install keeps both dispatch-name forms live), so item05-2 stays parked — this unit does not touch that decision or any existing memory file content.

### Changed
- **`agents/lead-programmer.md`**: "Keep memory bounded" bullet now names completion records as out-of-scope.
- **`agents/spec-master.md`**, **`agents/task-master.md`**: new "Keep memory bounded" bullets, same policy.
- **`agents/scribe.md`**: new prune-on-release duty over all `memory: project` personas' namespaces; "Never modify source code" bullet's allowed-paths list extended to `.claude/agent-memory/` for that duty only.
- **`bin/agent-memory-size-check.sh`** (new): warn-only, always-exit-0 size check over `.claude/agent-memory/<persona>/` namespaces.
- **`tests/agent-memory-size-check.test.sh`** (new): over-threshold warns, absent-directory (P4) and under-threshold cases.
- **`tests/validate.sh`**: runs the new regression test and the check itself (informational).
- **`.claude/agents/*.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.89 → 0.31.90.

**0.31.89 — consolidated catch-up on glossary and documentation debt from item03/item04 reviewer findings (scribe-consolidated-catch-up, cross-unit dispatch consolidating non-blocking findings across item03-1/2/3 and item04-1/2/3).** Per multiple reviewers across the completed item03 (CONTEXT.md/harness-glossary split) and item04 (protocol matrix trimming) units, ten items of accumulated glossary/documentation work were batched and addressed: (1) added **domain glossary** and **harness glossary** entries to `CONTEXT.md` naming what belongs in each and scribe ownership; (2) added **dangling link** glossary entry (term used by item03-2's guard test); (3) rewrote `docs/design.md:50-58` in past tense, removing deleted grace-period audit token; (4) fixed `templates/persona-protocol.md:409-410` wording to "domain glossary (`CONTEXT.md`) terms" (matching agents/reviewer.md correction); (5) added **candidate-for-drop** and **achievable reduction** entries to `docs/harness-glossary.md` with explicit test documentation; (6) added **dead-but-available text** entry (new pattern from item04-2); (7) fixed `.claude/wiki/protocol-delivery-tiers.md` on three staleness points (added agent-auditor, corrected line counts 83→90 and 300→685); (8) resolved "Protocol tier" terminology fragmentation via cross-reference in CONTEXT.md; (9) added **UNIVERSAL_PROTOCOL_CORE** entry to `docs/harness-glossary.md`; (10) reworded `CONTEXT.md:279-281` to be factually precise about slim template (six sections + memory note, hand-maintained not derived). The template change (item 4) is isolated to the "Fourth verdict: escalate-to-human" section, which no persona includes (`drop` list across all six full-tier personas), so no mirror regeneration is required.

### Changed
- **`CONTEXT.md`**: added domain glossary, harness glossary, and dangling link entries; updated Protocol tier entry with "also called protocol delivery tier" cross-reference and factually correct slim-tier composition.
- **`docs/design.md`**: rewritten grace-period prose in past tense.
- **`templates/persona-protocol.md`**: fixed "What this change is for" wording at line 409-410.
- **`docs/harness-glossary.md`**: added candidate-for-drop, achievable reduction, dead-but-available text, and UNIVERSAL_PROTOCOL_CORE entries.
- **`.claude/wiki/protocol-delivery-tiers.md`**: added agent-auditor to slim-tier list, corrected slim (83→90) and full (300→685) line counts.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.88 → 0.31.89.

**0.31.88 — apply item04-1's justified protocol-matrix drops (item04-2-apply-drops, Step 2 of docs/plans/2026-09-25-item04-protocol-matrix-trimming.md).** `PROTOCOL_SECTIONS_BY_PERSONA` in `bin/cli.js` drops four sections that item04-1's (twice-corrected) classification found each persona doesn't need: `reviewer` no longer carries "Retrieval contract" (it never fetches sliced issues itself) or "Third verdict: insufficient-context" (its own body already substantively restates the paragraphs that are its concern, and the one it doesn't — the pending-review flag staying standing — is stated inline in the kept "Review ownership" section instead); `task-master` no longer carries "Running acceptance-criteria commands" (it copies commands into dispatch prompts but never runs them); `milestone-auditor` no longer carries "Teammate Write/Edit fallback and gate rephrasing doctrine", "FAIL record", or "Continuing after a FAIL verdict" (no Write/Edit/memory grant ever, and its body disclaims routing back to `lead-programmer` or handling `.fail` records). No `UNIVERSAL_PROTOCOL_CORE` section moved, and `assertNoDanglingCrossReferences` confirmed none of the four dropped headers is named by a section any of these three personas still keeps. Dropping "Third verdict: insufficient-context" leaves it unincluded by every persona row — same as "Fourth verdict: escalate-to-human" already was — so it is kept in `templates/persona-protocol.md` as dead-but-available text rather than deleted, consistent with that existing precedent and avoiding a wider edit across every row's `drop` list. `orchestrator`, `lead-programmer`, and `spec-master` rows are untouched, per item04-1's classification.

### Changed
- **`bin/cli.js`**: `PROTOCOL_SECTIONS_BY_PERSONA`'s `reviewer`, `task-master`, and `milestone-auditor` rows move four sections (see above) from `include` to `drop`, each with an inline comment naming the justification.
- **`.claude/agents/reviewer.md`**, **`.claude/agents/task-master.md`**, **`.claude/agents/milestone-auditor.md`**: regenerated via `node bin/cli.js --update`, each strictly shorter (29, 20, and 60 lines dropped respectively).
- **`.claude/agents/*.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: re-stamped via `node bin/cli.js --update` (version bump invalidates every mirror's stamp).
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.87 → 0.31.88.

**0.31.87 — repoint glossary consumers at the domain glossary (item03-3-repoint-consumers, Step 3 of docs/plans/2026-09-25-item03-context-glossary-split.md).** After item03-1 split `CONTEXT.md` into a domain glossary and `docs/harness-glossary.md` (harness-mechanics vocabulary), four surfaces still named `CONTEXT.md` as *the* glossary without acknowledging the split: `skills/ubiquitous-language/SKILL.md`'s "canonical glossary" line, and one glossary mention each in `agents/scribe.md`, `agents/spec-master.md` (three mentions), and `agents/reviewer.md`. Each now says "domain glossary" explicitly. `agents/scribe.md` additionally gains explicit custody of `docs/harness-glossary.md` alongside `CONTEXT.md`, plus the domain/harness routing rule from the spec's Clarifications, in both its ownership bullet and its never-modify-source-code bullet. `skills/ubiquitous-language/SKILL.md` is not actually vendored from `mattpocock/skills` (confirmed via `git log --follow`, created in-repo by #302) despite the spec's R2 listing it alongside `domain-modeling` — no ADR-0012 declared deviation applies, so none was added; `domain-modeling/SKILL.md` (genuinely vendored, and not in this unit's affected-files list) is untouched.

### Changed
- **`skills/ubiquitous-language/SKILL.md`**: names the domain glossary explicitly and notes harness vocabulary is out of scope.
- **`agents/scribe.md`**: owns `docs/harness-glossary.md` alongside `CONTEXT.md`; states the domain/harness routing rule.
- **`agents/spec-master.md`**, **`agents/reviewer.md`**: their glossary mentions now say "domain glossary".
- **`.claude/agents/*.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.86 → 0.31.87.

**0.31.86 — correct the `defaultImplementerModel` fallback rule on the path that actually runs (item18-1-add-config-field, FAIL fix, Step 1 of docs/plans/2026-09-25-item18-default-implementer-model-config.md).** 0.31.85's orchestrator prose stated that an unrecognised value falls back to the frontmatter default and then claimed that "fails toward **more** capability, never less" — the opposite of what falling back to `sonnet` does, and of what `resolveDefaultImplementerModel` and the schema both specify. Since `resolveDefaultImplementerModel` has no production caller (the orchestrator prose *is* the resolution path — it says "read the raw value yourself"), the correct rule existed only in an uncalled function while the live path documented its inverse. `agents/orchestrator.md` now says only an **absent** key resolves to the frontmatter default and any present-but-unrecognised value resolves to `opus`, defining the recognised set by reference to `templates/persona-config.schema.json`'s enum rather than restating the tier list. `tests/default-implementer-model.test.js` gains an assertion pinning that fallback sentence (the previous one checked only the precedence chain, so this regression was unguarded), plus one pinning `resolveDefaultImplementerModel`'s now-explicit treatment of a nullish value as absent — which also closes a latent hole where a missing config object resolved to `opus` instead of the frontmatter default.

### Changed
- **`agents/orchestrator.md`**: the `defaultImplementerModel` fallback rule now escalates an unrecognised value to `opus` instead of degrading it to the frontmatter default.
- **`bin/cli.js`**: `resolveDefaultImplementerModel` treats a nullish value (no config object, no key, or an explicit `null`) as absent; the `IMPLEMENTER_MODEL_TIERS` comment now cites the schema enum and `CONTEXT.md`'s **Writer tier** entry as the evidence that only two tiers exist, instead of a single-value frontmatter line.
- **`tests/default-implementer-model.test.js`**: two new checks (orchestrator fallback prose, nullish-as-absent).
- **`CHANGELOG.md`**: 0.31.85's entry corrected — it restated the same false rule, and claimed the prose avoided inline tier values when it did not.
- **`.claude/agents/*.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update`.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.85 → 0.31.86.

**0.31.85 — add `defaultImplementerModel` as a `persona-config.json` field (item18-1-add-config-field, Step 1 of docs/plans/2026-09-25-item18-default-implementer-model-config.md).** A future implementer-tier reversal (like ADR-0026's `haiku` → `sonnet` one) no longer requires an ADR plus scattered prose edits to take effect: `bin/cli.js` now ships a `defaultImplementerModel: "sonnet"` field in a fresh scaffold's `persona-config.json` skeleton, matching `agents/lead-programmer.md`'s frontmatter default (asserted programmatically against that frontmatter, not hardcoded on both sides). A new pure function, `resolveDefaultImplementerModel(config, frontmatterDefault)`, encodes the fallback rule — only an absent key resolves to the frontmatter default, while any value present but outside the recognised set resolves to `opus`, failing toward **more** capability, never less (mirroring `humanReviewMode`'s own fail-toward-escalation direction) — and is exported for direct unit testing. `agents/orchestrator.md`'s "Per-unit model routing" section documents the full precedence: per-dispatch `Suggested model` tag > `defaultImplementerModel` config field > frontmatter default, citing `CONTEXT.md`'s **Writer tier** entry for the default and `templates/persona-config.schema.json`'s enum for the recognised set (the escalation target `opus` is named inline, since that is the rule's content). Per the inert-key defect this item's spec calls out (`runUpdate` returns before the settings fragment merges), nothing backfills this key into an already-adapted project yet — that is a separate, not-yet-dispatched unit (item18-2); until it lands, the orchestrator's absent-key fallback is how such a project effectively gets the default, same as `humanReviewMode`.

### Added
- **`tests/default-implementer-model.test.js`**: new suite covering fresh-scaffold emission (agreement with frontmatter, asserted dynamically), `resolveDefaultImplementerModel`'s absent-key/recognised/unrecognised-value resolution, and the orchestrator precedence prose.

### Changed
- **`bin/cli.js`**: emits `defaultImplementerModel: "sonnet"` in the fresh persona-config skeleton; adds and exports `resolveDefaultImplementerModel`.
- **`agents/orchestrator.md`**: "Per-unit model routing" section documents the `defaultImplementerModel` config-field precedence and its absent/unrecognised-value fallback.
- **`tests/validate.sh`**: registers `tests/default-implementer-model.test.js`.
- **`.claude/agents/*.md`** (all ten), **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update` to pick up the corrected prose and version stamp.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.84 → 0.31.85.

**0.31.84 — retire the last two vacuous `haiku` claims in `agents/orchestrator.md` and `agents/spec-master.md`, guarded by AC-D9 (item06-2-writer-tier-f3-merge, merging Step 2 of docs/plans/2026-09-25-item06-model-routing-prose.md with the previously-undispatched F3 step of docs/plans/2026-09-04-persona-system-adversarial-audit-remediation.md).** `agents/task-master.md` never emits `haiku` as a `Suggested model` tag value, so `orchestrator.md`'s `Suggested model: haiku|sonnet|opus` tag-vocabulary line and its "never dispatch on `haiku`" post-FAIL clause were both vacuous — the former is now `sonnet|opus`, and the latter now points at the **Implementer-tier ratchet**, citing `CONTEXT.md`'s **Writer tier** and **Implementer-tier ratchet** glossary entries by name instead of restating a tier value inline (per the item06-1 reviewer's Lens-2 finding). `spec-master.md`'s matching "`task-master` never tags the re-scoped step `haiku`" clause is reworded the same way. `tests/writer-tier-consistency.test.js` gains `AC-D9`, asserting neither file names `haiku` as a default, tag value, or ladder rung, so this class of drift cannot silently regress again. One legitimate historical mention of `haiku` survives at `agents/orchestrator.md:322` (the ADR-0026 "reversed the prior `haiku` default" citation) — left untouched, as it is not a live claim.

### Changed
- **`agents/orchestrator.md`**: `Suggested model` tag vocabulary narrowed to `sonnet|opus`; the prior-`.fail` clause now cites the Implementer-tier ratchet instead of the vacuous `haiku` token.
- **`agents/spec-master.md`**: the `.fail`-record-check bullet reworded to cite the Implementer-tier ratchet instead of tagging `haiku`.
- **`tests/writer-tier-consistency.test.js`**: new `AC-D9` regression checks.
- **`.claude/agents/{orchestrator,spec-master}.md`**, **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**, remaining **`.claude/agents/*.md`**: regenerated via `node bin/cli.js --update` to pick up the corrected prose and version stamp.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.83 → 0.31.84.

**0.31.83 — fix stale haiku-default model-routing prose in `agents/orchestrator.md` (item06-1-fix-routing-prose, Step 1 of docs/plans/2026-09-25-item06-model-routing-prose.md).** The "Per-unit model routing" section claimed `lead-programmer`'s frontmatter default was `model: haiku` and described the 2-FAIL-cap escalation chain as `(haiku → FAIL → sonnet → FAIL)`; both were stale since [ADR-0026](docs/adr/0026-writer-tier-reversed-to-sonnet.md) reversed the default to `sonnet` on 2026-08-25, and contradicted the file's own correct "Sonnet units escalate on first FAIL… on `opus`" rule a few paragraphs below. Both claims now read `model: sonnet` and `(sonnet → FAIL → opus → FAIL)`, with an inline citation of ADR-0026; the bare `haiku` token remains elsewhere as a legitimate `Suggested model: haiku|sonnet|opus` tag value and in the "never dispatch on `haiku`" post-FAIL rule — this fix retargets the frontmatter-default claim, not the vocabulary. No adapter port restates this chain, so none needed a matching edit.

### Changed
- **`agents/orchestrator.md`**: corrected default-model claim and escalation-chain prose, citing ADR-0026.
- **`.claude/agents/orchestrator.md`**: regenerated via `node bin/cli.js --update` to pick up the corrected prose and version stamp.
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.82 → 0.31.83.
- **`.claude/persona-config.json`**: `fileHashes` entry for `.claude/agents/orchestrator.md` updated by the regeneration above.

**0.31.82 — bump version and changelog for the human-confirmation branch merge gate (hcb-release, LAST unit of docs/plans/2026-09-23-harness-integrity-gate-human-confirmation.md).** Closes out the 9-unit slice that added a human-confirmation branch to `hooks/scripts/harness-integrity-gate.sh`: instead of the gate outright denying every write, five paths now route through this branch — the harness persona-selection config file (Set A's one ask-eligible member) and Set B's four registration-surface literals, `hooks/hooks.json`, `.claude/settings.json`, `hooks/scripts/harness-integrity-gate.sh`, and `.claude/hooks/scripts/harness-integrity-gate.sh` (the gate's mirror is now Set B's fourth literal). The two tiers ask on different `permission_mode` sets: Set A asks in `default`, `plan`, `acceptEdits`, and `auto`; Set B asks in `default`, `plan`, and `auto` only, excluding `acceptEdits`. Every other mode — including an absent, empty, or unrecognised `permission_mode` — denies, for both sets. The gate never gains an `allow` branch, and never emits `ask` when a subagent identity is present, for either set. A new `PostToolUse (Edit|Write)` completion record logs that a human-confirmable write completed; its `hook_event_name` check runs as the first action in the script, ahead of the deny path, since a PostToolUse payload carries no `.tool_input.command` and would otherwise fall through to a false deny. The Set B `asked`/`completed` audit pair is ambiguous by design — an approved Set B write can suppress its own completion record — and that ambiguity is reconciled out of band, by the registration-presence assertion, not by the audit pair itself. The Bash branch is unchanged: it keeps today's unconditional deny, as do the four audit logs (`review`, `dispatch`, `microworld`, `wip`) and their `.seal` sidecars. Step 5's operator-side work removed the `.claude/settings.local.json` `permissions.allow` entry for the persona-selection config and recorded a live characterization of all 6 documented `permission_mode` values plus a headless run in `docs/experiments/2026-09-23-probe-permission-mode-ask.md`, confirming `ask` still renders a prompt over an `allow` entry — the precondition Set B's half of this slice shipped on.

### Changed
- **`package.json`**, **`.claude-plugin/plugin.json`**: version bump 0.31.81 → 0.31.82.
- **`.claude/agents/*.md`** (all ten), **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update` to pick up the version stamp only. `.claude/hooks/scripts/**` was already byte-identical to `hooks/scripts/**` from earlier units in this slice, so `--update` made no change there.

**0.31.81 — fix two non-blocking review findings in the Effort-tier policy prose (orchestrator-effort-policy-prose-fix, follow-up to cost-governance-step5-effort-policy).** `agents/orchestrator.md`'s "Effort-tier policy" subsection no longer contradicts itself: the "may raise" paragraph now states explicitly that raising means **editing a persona's definition file** (`agents/<persona>.md`'s frontmatter — a guarded change, not a per-dispatch flag), not a live per-dispatch override, matching the "not settable per dispatch" paragraph above it and `docs/adr/0033-effort-tiers-frontmatter-only-override.md:51-54`. The stated value list is corrected from `low|medium|high` to `low|medium|high|xhigh|max`, or an integer, matching `CONTEXT.md`'s "effort override / effort tier" entry and `tests/effort-tier-consistency.test.js`. Also adds the missing explorer half-case (declared `low` must never silently rise under a hot ambient session) alongside the existing reviewer half-case, per ADR-0033:29-32.

### Changed
- **`agents/orchestrator.md`**: Effort-tier policy prose fixes (contradiction, value list, explorer half-case).
- **`.claude-plugin/plugin.json`**: version bump 0.31.80 → 0.31.81.
- **`package.json`**: version bump 0.31.80 → 0.31.81.
- **`.claude/agents/orchestrator.md`**: regenerated via `node bin/cli.js --update` to pick up the version stamp and corrected prose.

**0.31.80 — document the effort-tier policy and resolve both Codex `model_reasoning_effort` TODOs (cost-governance-step5-effort-policy, Step 5 of the cost-governance-output-cap-and-effort-tiers plan).** `agents/orchestrator.md` gains a new "Effort-tier policy" subsection, adjacent to "Reviewer gate model selection": effort is declared per persona in frontmatter and has no dispatch-time knob (the `Agent` tool's schema exposes only `description`, `prompt`, `subagent_type`, `model`, `isolation`); the one-way rule runs the same direction as the `sonnet` → `opus` model-tier escalation — judgment may raise a persona's effort above its declared value, never lower it; and `reviewer` is a hard exclusion whose `high` effort is pinned (an override, not a floor — see `docs/adr/0033-effort-tiers-frontmatter-only-override.md`), mirroring the file's existing "Fable is never valid on the gate" pattern. Both long-deferred Codex TODOs are resolved with Step 4's decided values: `adapters/codex/agents/reviewer.toml` now sets `model_reasoning_effort = "high"` and `adapters/codex/agents/explorer.toml` sets `"low"`. Cursor's equivalent ports gain the matching `model: inherit[effort=high]` / `model: inherit[effort=low]` annotation, per `docs/specs/codex-cursor-plugin.md` row 8's documented `[effort=...]` suffix syntax — UNVERIFIED against a real Cursor build, same caveat as the pre-existing `model: inherit` model-id mapping note in those same files. `tests/adapter-protocol-parity.test.js` gains a standalone probe (not a `codexMap`/`cursorMap` row, since the new orchestrator clause has no `templates/persona-protocol.md` mirror to key off of) asserting the orchestrator heading, its never-lower and hard-exclusion language, and all four resolved adapter values.

### Added
- **`tests/adapter-protocol-parity.test.js`**: new standalone probe covering the orchestrator's Effort-tier policy clause and the four resolved Codex/Cursor adapter values.

### Changed
- **`agents/orchestrator.md`**: new "Effort-tier policy" subsection.
- **`adapters/codex/agents/reviewer.toml`**: resolved TODO, `model_reasoning_effort = "high"`.
- **`adapters/codex/agents/explorer.toml`**: resolved TODO, `model_reasoning_effort = "low"`.
- **`adapters/cursor/agents/reviewer.md`**: `model: inherit` → `model: inherit[effort=high]`, plus a port-note line.
- **`adapters/cursor/agents/explorer.md`**: `model: inherit` → `model: inherit[effort=low]`, plus a port-note line.
- **`.claude-plugin/plugin.json`**: version bump 0.31.79 → 0.31.80.
- **`package.json`**: version bump 0.31.79 → 0.31.80.
- **`.claude/agents/*.md`** (all ten), **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update` to pick up the version stamp (content unchanged for the mirrors other than `orchestrator.md`, which carries the new clause).

**0.31.79 — declare `effort:` frontmatter tiers on three Claude personas (cost-governance-step4-effort-tiers, Step 4 of the cost-governance-output-cap-and-effort-tiers plan).** `explorer` now declares `effort: low` (mechanical traversal), `task-master` declares `effort: medium` (mechanical slicing against an already-finalized spec), and `reviewer` declares `effort: high` as an override that supersedes ambient session effort — preventing both the inheritance of weaker effort from the main session and capping unintended elevation to stronger tiers. `milestone-auditor` deliberately carries no `effort:` key at all, per the user's settled 2026-09-23 decision (its adversarial judgment is per-persona, not per-phase, so its one mechanical phase can't be priced separately) — `tests/effort-tier-consistency.test.js` asserts this absence positively, not just by omission. The same test asserts every declared value is a member of `["low","medium","high","xhigh","max"]` or an integer, and pins `reviewer`'s `high` with a dedicated mutation-proof assertion (changing it to `low` fails that assertion specifically, not just a generic membership check). Empirical pin for the effort-inheritance claim: `strings`-scanned all four locally installed Claude Code binaries (2.1.277, 2.1.278, 2.1.280, 2.1.281 — the only versions present under `~/.local/share/claude/versions/`); all four contain the identical validator string `has invalid effort '<value>'. Valid options: <list> or an integer` and the literal valid-set array `["low","medium","high","xhigh","max"]`, confirming the key is recognized and the chosen tier values are all valid. A live dispatch of `explorer` under its new `effort: low` frontmatter also completed a trivial subagent turn with no dispatch failure and no "has invalid effort" warning — together this confirms the key is *declared* and *loads* correctly, though R7's stronger claim (that effort is silently inherited end-to-end when absent) remains unproven past that point. `effort:`'s true introduction version could not be established: only 2.1.277-2.1.281 are present locally, so there is nothing earlier to bisect against — same limitation as the sibling `bashOutputMaxChars` and `experimental.cacheTtl` keys (see the 0.31.76 and 0.31.77 entries). The plugin's declared compatibility floor (`>=2.1.248`) is therefore left unchanged rather than guessed at; a project on an older, untested version degrades silently (an unrecognized frontmatter key is dropped, not fatal), per Claude Code's own strict-schema behavior confirmed for other keys in this same file's history.

### Added
- **`tests/effort-tier-consistency.test.js`** (new): asserts source+mirror `effort:` parity for `explorer`/`task-master`/`reviewer`, valid-tier-or-integer membership repo-wide (scoped to `agents/` and `.claude/agents/`, the only dirs using this frontmatter shape), a mutation-proof pin on `reviewer`'s `high`, and a positive assertion that `milestone-auditor` and its mirror both lack `effort:`.

### Changed
- **`agents/explorer.md`**: new top-level `effort: low` frontmatter key.
- **`agents/task-master.md`**: new top-level `effort: medium` frontmatter key, placed immediately after the `experimental:`/`cacheTtl: 1h` block.
- **`agents/reviewer.md`**: new top-level `effort: high` frontmatter key, same placement.
- **`tests/validate.sh`**: registers the new suite.
- **`.claude-plugin/plugin.json`**: version bump 0.31.78 → 0.31.79.
- **`package.json`**: version bump 0.31.78 → 0.31.79.
- **`.claude/agents/explorer.md`**, **`.claude/agents/task-master.md`**, **`.claude/agents/reviewer.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update` to pick up the new frontmatter key and the version stamp.

**0.31.78 — teach the shared persona protocol about the mechanical `bashOutputMaxChars` backstop (cost-governance-step3-protocol-prose, Step 3 of the cost-governance-output-cap-and-effort-tiers plan).** The "Scope Bash output before it enters context" section previously read as though self-discipline were the only control. It now also states that a configured `bashOutputMaxChars` cap bounds Bash output mechanically, that overflow past the cap is saved to a file with a short preview plus the path, and — the load-bearing addition — that the correct response on seeing overflow is a narrower re-query, never `Read`ing the persisted overflow file whole, which would re-incur the entire cost the cap just saved. The cap's numeric value (12,000, set in Step 2) is deliberately not repeated here, so the two never need to be kept in sync by hand.

### Changed
- **`templates/persona-protocol.md`**, **`templates/persona-protocol-slim.md`**, **`adapters/cursor/rules/persona-protocol.mdc`**, **`adapters/codex/agents-md-fragment.md`**: identical new paragraph appended to "Scope Bash output before it enters context".
- **`tests/adapter-protocol-parity.test.js`**: the section's probe in both `codexMap` and `cursorMap` is now an array (original probe plus the new clause), matching the existing array-of-probes pattern.
- **`.claude-plugin/plugin.json`**: version bump 0.31.77 → 0.31.78.
- **`package.json`**: version bump 0.31.77 → 0.31.78.
- **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**, **`.claude/agents/*.md`** (all ten): regenerated via `node bin/cli.js --update` to pick up the new clause and the version stamp.

**0.31.77 — explicit `bashOutputMaxChars: 12000` cap, backfilled into already-adapted projects (cost-governance-step2-cap-backfill, Step 2 of the cost-governance-output-cap-and-effort-tiers plan).** `templates/settings-fragment.json` now sets `bashOutputMaxChars: 12000` (the user-locked value: just above the measured p99 of Bash-output overflow). The fragment alone is inert for a project already adapted before this key existed, so `runUpdate` gained a new backfill block (modeled on the existing hook-registration backfill) that adds the key to `.claude/settings.json` only when missing — `deepMerge`'s additive-only semantics mean a project that already set its own value is never overwritten. Also corrects `settings-fragment.json`'s `_comment`, which still stated the plugin's version pin as the stale `>=2.1.178` (now `>=2.1.248`, matching `.claude-plugin/plugin.json`). `bashOutputMaxChars`'s own introduction version could not be established: only Claude Code 2.1.277-2.1.281 are present locally under `~/.local/share/claude/versions/` (empty version-marker directories, not bisectable binaries), so there is nothing earlier to check against — same limitation as the sibling `effort:` frontmatter key (see 0.31.76's entry and R10 in the plan doc). This is a negative result, not a blocker.

### Added
- **`templates/settings-fragment.json`**: new top-level `"bashOutputMaxChars": 12000` key.
- **`tests/cli-settings-backfill.test.js`** (new): fixture-project tests proving the backfill (a project whose `.claude/settings.json` lacks the key gets `12000`) and non-clobbering (a project that already set `4000` keeps it).

### Changed
- **`bin/cli.js`**: `runUpdate` backfills `bashOutputMaxChars` into `.claude/settings.json` when missing. Also fixes a latent bug the new backfill would otherwise have re-triggered: the `--dedupe-hooks` write path removed standalone hook registrations from disk but left the in-memory `settings` variable stale, which the new backfill (reading `settings` directly) would have silently resurrected on its own write — the dedupe branch now keeps `settings` in sync with what it just wrote.
- **`.claude-plugin/plugin.json`**: version bump 0.31.76 → 0.31.77.
- **`package.json`**: version bump 0.31.76 → 0.31.77.
- **`.claude/settings.json`**: backfilled with `bashOutputMaxChars: 12000` via `node bin/cli.js --update` (this repo dogfoods its own backfill).

**0.31.76 — `experimental.cacheTtl: 1h` frontmatter for the two personas dispatched across long human-review gaps (cache-ttl-gapped-personas).** Claude Code's subagent/Task-tool dispatches default to a 5-minute prompt-cache TTL (vs. 1 hour for the main conversation, per https://code.claude.com/docs/en/prompt-caching's "Subagents and the cache" section). `task-master` and `reviewer` are the two personas this project's own workflow routinely leaves waiting across genuine multi-minute gaps — a human-confirmation pause or an INSUFFICIENT-CONTEXT resume for `reviewer`, a spec-gap resolution round-trip for `task-master` — so both now declare `cacheTtl: 1h` nested under `experimental:`, alongside their existing `model:` field. No other persona gained the field. Resubmitted after a FAIL: the 0.31.75 attempt placed `cacheTtl` at the frontmatter top level, which Claude Code's strict agent-frontmatter schema silently drops (no error, no effect — confirmed against the installed 2.1.281 binary's schema, which accepts `cacheTtl` only under `experimental:`); this entry corrects the nesting and raises the plugin's declared compatibility floor to the version that introduced `experimental.cacheTtl` (2.1.248).

### Changed
- **`agents/task-master.md`**, **`agents/reviewer.md`**: frontmatter now reads
  ```
  experimental:
    cacheTtl: 1h
  ```
  immediately below `model:`.
- **`.claude-plugin/plugin.json`**: version bump 0.31.75 → 0.31.76; compatibility floor raised 2.1.178 → 2.1.248.
- **`package.json`**: version bump 0.31.75 → 0.31.76.
- **`.claude/agents/task-master.md`**, **`.claude/agents/reviewer.md`**: `experimental.cacheTtl: 1h` propagated to the project-side mirrors.
- **`.claude/agents/*.md`** (all ten), **`.claude/persona-config.json`**, **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**: regenerated via `node bin/cli.js --update` to pick up the version stamp.

**New `version-stamp-check.sh`: mechanizes constitution P3's version-stamp-discipline check (version-stamp-guard-1, enhanced version-stamp-check-roast-1).** A reviewer-invoked helper, matching the `heavy-trigger.sh`/`reviewer-tier.sh` precedent — takes a `<commit-range>` argument, is deliberately **not** registered in `hooks/hooks.json`, and always exits 0 while printing `version-stamp-check: <ok|violation|unknown> touched: <yes|no|-> old: <ver|-> new: <ver|->`. The script implements **per-commit semantics**: for every commit within the range that touches `agents/*.md` or anything under `templates/`, `.claude-plugin/plugin.json`'s `version` must have changed compared to that commit's immediate parent, or the verdict is `violation`. This catches version-bump violations that endpoint-only comparison could mask (e.g., a later unrelated commit bumps the version, hiding an earlier omission). The endpoint `old`/`new` fields remain informational only. A standalone script (rather than folding the check into `tests/validate.sh`) was chosen specifically because CI's shallow clone (`actions/checkout@v4`'s default `fetch-depth: 1`, per `.github/workflows/validate.yml`) makes a self-deriving `HEAD~1`-based check unreliable there; an explicit range supplied by the reviewer, who already has the unit's commits locally, sidesteps that entirely. (Superseded: validate.yml sets `fetch-depth: 0` since 192624f; the explicit-range design stands because a self-derived `HEAD~1` sees only a unit's last commit.) Confined to `hooks/scripts/`, `tests/`, and `docs/`, so per constitution P3's own literal scope (`agents/*.md`, `templates/`) this unit needs no version bump itself — confirmed against CHANGELOG precedent (`harness-integrity-gate.sh`, `dispatch-hygiene.sh`, and other hooks/scripts-only additions land without a bump).

### Changed
- **`hooks/scripts/version-stamp-check.sh`** (new): the check script.
- **`tests/version-stamp-check.test.sh`** (new): fixture-repo suite covering touched/untouched, bump/no-bump, and unmeasurable-range cases, plus two mutation controls.
- **`tests/validate.sh`**: registers the new suite.
- **`docs/trust-model.md`**: new row 25 for the script (`self-reported`, matching `heavy-trigger.sh`/`reviewer-tier.sh`'s classification).
- **`tests/trust-model-bijection.test.js`**: `EXPECTED_SELF_REPORTED_COUNT` 9 → 10.
- **`.claude/hooks/scripts/version-stamp-check.sh`** (new), **`.claude/persona-config.json`**: regenerated mirror and `fileHashes` entry via `node bin/cli.js --update`.
- Known side effect (not fixed in this unit, per project convention — a different unit's file): landing this 18th `hooks/scripts/*.sh` file makes `scripts/rollout-preflight.sh`'s hardcoded A24 script-count baseline (17) stale; `tests/rollout-preflight.test.sh` FAILs until a separate, scoped commit bumps it to 18.

**0.31.74 — Leaner escalation-packet authoring instructions across all four hand-synced copies (reviewer-changes-examples-lean-1, reviewer-changes-examples-lean-2).** Tightens the `CHANGES.md` / `EXAMPLES.md` authoring instructions in the `## Fourth verdict: escalate-to-human` section for leaner packets — shorter sentences, no filler, no restating — while keeping every load-bearing rule verbatim: the `Comprehension material only — the .escalated marker is the authoritative record.` first line, authored-after-verdict / never-gates, 3-5 worked examples at 2-4 lines each, never graded / never a gate, the `examples:` skip line, the fixed four-section shape, and the packet lifecycle. Unit -1 (`1a20c7d`) edited `templates/persona-protocol.md`; unit -2 (`c6c2476`) propagated the same tightening to the three independently hand-authored copies — `agents/reviewer.md` (the copy the reviewer persona actually executes, since `PROTOCOL_SECTIONS_BY_PERSONA.reviewer` drops the Fourth-verdict section from its inlined protocol block) and the two condensed adapter ports — and rescoped unit -1's closing line "Address what needs review; say nothing else." to "Within each section, say only what the human needs to review the change; nothing else.", in all four copies, so it cannot be read as licence to drop `## Background` or `## What this change is for`. Neither unit's commit bumped the version; this entry and the bump close constitution §3 / version-stamp discipline for the pair, since `bin/cli.js --update` early-exits on a stamped persona mirror by version comparison alone and an already-adapted project would otherwise never receive the change.

### Changed
- **`templates/persona-protocol.md`**: `## Fourth verdict: escalate-to-human` — `CHANGES.md` / `EXAMPLES.md` bullets tightened (unit -1); closing line rescoped to per-section (unit -2).
- **`agents/reviewer.md`**: "`CHANGES.md` — the literate change summary you owe the human" and "`EXAMPLES.md` — the worked examples you write but never grade" bullets tightened to match the template; closing line rescoped.
- **`adapters/codex/agents-md-fragment.md`**, **`adapters/cursor/rules/persona-protocol.mdc`**: the condensed `CHANGES.md` / `EXAMPLES.md` paragraphs tightened proportionally; closing line rescoped.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.73 → 0.31.74.
- **`.claude/agents/reviewer.md`**, **`.claude/persona-protocol.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`; every other `.claude/agents/*.md` mirror (nine files) and `.claude/persona-protocol-slim.md`, `.claude/protocol-digest.md` also picked up the version stamp from the same regeneration.

**0.31.73 — Address three non-blocking advisory notes left on the rulings-ledger unit (orch-rulings-followup-1).** Adds `.claude/orchestrator-rulings.log` to `.gitignore`, matching the existing pattern for sibling runtime logs (`wip-audit.log`, `review-audit.log`, `dispatch-audit.log`, `microworld-audit.log`). Corrects the 0.31.72 CHANGELOG entry's regeneration bullet, which had named only `.claude/agents/orchestrator.md` and `.claude/persona-config.json`, to also disclose the nine other persona mirrors and three protocol/digest files that picked up the version-stamp ripple. Rewords the background-dispatch polling paragraph in `agents/orchestrator.md` so the ~5-10 minute polling gap is framed as a minimum-gap heuristic to apply across natural turn boundaries rather than implying a literal blocking wait, which the orchestrator has no primitive for; the bounded-gap and multi-dispatch-reconcile substance is unchanged.

### Changed
- **`.gitignore`**: new entry for `.claude/orchestrator-rulings.log`.
- **`CHANGELOG.md`**: corrected the 0.31.72 entry's regeneration bullet to name the full set of regenerated files.
- **`agents/orchestrator.md`**: reworded the bounded-wait polling sentence in "Managing a long-running background dispatch" to name an actionable mechanism (natural turn boundaries) instead of an implied timed wait.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.72 → 0.31.73.
- **`.claude/agents/orchestrator.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`; every other `.claude/agents/*.md` mirror (nine files) and `.claude/persona-protocol.md`, `.claude/persona-protocol-slim.md`, `.claude/protocol-digest.md` also picked up the version stamp from the same regeneration.

**0.31.72 — Orchestrator gets a rulings ledger and a bounded-wait heuristic for polling background dispatches (orch-rulings-wait-heuristic).** Adds a "Rulings ledger" section to `agents/orchestrator.md`: a lightweight, append-only `.claude/orchestrator-rulings.log` line (`RULING <UTC ISO-8601 timestamp> unit=<task-id|n/a> decision=<short summary>`) for judgment calls the orchestrator was already authorized to make on its own (e.g. a downgrade-only reviewer-tier override) — explicitly not a gate, not hook-checked, and never a substitute for the `AskUserQuestion` / `ESCALATE-TO-HUMAN` paths documented elsewhere in the file. Also amends the existing background-dispatch polling guidance to wait in bounded ~5-10 minute stretches between `TaskOutput` polls (rather than polling rapidly or waiting indefinitely) and to reconcile against other outstanding live dispatches at the same time, rather than checking each one in isolation. Resubmitted after a FAIL that flagged a missing version bump/CHANGELOG entry and an internal contradiction in the ledger's own example list (two of its three examples named human-gated decisions); the version-bump/CHANGELOG gap is closed by this entry, and the example list is corrected to keep only the one example that is genuinely self-authorized.

### Changed
- **`agents/orchestrator.md`**: new "Rulings ledger" section; background-dispatch polling guidance amended with a bounded-wait/reconcile heuristic.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.71 → 0.31.72.
- **`.claude/agents/orchestrator.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`; every other `.claude/agents/*.md` mirror (nine files) and `.claude/persona-protocol.md`, `.claude/persona-protocol-slim.md`, `.claude/protocol-digest.md` also picked up the version stamp from the same regeneration.

**0.31.71 — Vendor `grill-with-docs`, pivot `spec-master` onto it, and record the reversal of ADR-0012 (gwd-1..4, docs/plans/2026-09-11-grill-with-docs-vendoring-and-spec-master-pivot.md, all four units).** Vendors upstream `grill-with-docs` as a `fm-noflag` declared deviation, converts the existing `grill-me` from byte-verbatim `fm` to `fm-noflag`, and extends `scripts/resync-vendored-skills.sh` to drift-check both (gwd-1). Records ADR-0031, the reversal of ADR-0012's "`grill-me` is the control" decision, with a reciprocal `Amended by ADR-0031` marker on ADR-0012 (gwd-2). Brings the runbook, README credit line, and `CONTEXT.md` glossary (new `grill-with-docs` entry) back into agreement with `gwd-1`'s vendoring (gwd-3). Pivots `agents/spec-master.md`'s interrogation step from bare `grill-me`/`grilling` to `grill-with-docs`, adds `domain-modeling` and `grill-with-docs` to its `skills:` preload line, mirrors the same rewording into `skills/ubiquitous-language/SKILL.md`, and adds a `tests/validate.sh` check that every `agents/*.md` `skills:` frontmatter token resolves to a `skills/<x>/SKILL.md` — the merge-gate guard that makes the wiring claim checkable, closing the gap `grilling-fix-1.fail` identified (gwd-4). This entry, the version bump, and a full `node bin/cli.js --update --force-render` mirror regeneration land in gwd-4's own commit, per constitution §3, so the spec-master mirror's `fileHashes` entry and the re-stamp of every `.claude/agents/*.md` to v0.31.71 in that commit is expected `--force-render` output, not a hand-edit.

### Changed
- **`skills/grill-with-docs/`** (new, vendored `fm-noflag`), **`skills/grill-me/SKILL.md`** (converted `fm` → `fm-noflag`), **`scripts/resync-vendored-skills.sh`**: drift-checks both skills.
- **`docs/adr/0031-grill-with-docs-model-invocable.md`** (new), **`docs/adr/0012-*.md`**: reciprocal `Amended by ADR-0031` marker.
- **`docs/runbooks/`**, **`README.md`**, **`CONTEXT.md`**: vendoring table/counts, credit line, and new `grill-with-docs` glossary entry brought back into agreement with `gwd-1`.
- **`agents/spec-master.md`**: `skills:` line gains `antislop:grill-with-docs` and `antislop:domain-modeling`; `grill-me`/`grilling` prose repointed to `grill-with-docs` throughout (6 occurrences); new sentence on `domain-modeling`'s glossary/ADR-drafting duty.
- **`skills/ubiquitous-language/SKILL.md`**: matching `grill-me` → `grill-with-docs` rewording.
- **`tests/validate.sh`**: new check — every `agents/*.md` `skills:` frontmatter `antislop:<x>` token must resolve to `skills/<x>/SKILL.md`.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.70 → 0.31.71.
- **`.claude/agents/*.md`** (all ten), **`.claude/persona-protocol.md`**, **`.claude/persona-protocol-slim.md`**, **`.claude/protocol-digest.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`.

**0.31.70 — Close out the microworld silo plan: ADR, glossary entry, and version bump (gh332, Step 6 of docs/plans/2026-08-11-microworld-silo.md, final step).** Records why the silo layout exists in `docs/adr/0029-microworld-silo-namespaced-directories.md` (namespaced silo plus canonical index — code stays in `bin/microworld-dashboard/`, tests in `tests/microworld/`, the hook stays in `hooks/scripts/`, docs/ADRs stay put, all tied together by `docs/microworld/README.md`; rejects both a full physical silo — hooks are located by `hooks.json` registration, moving them would desynchronise the hook's mirrors — and leaving everything flat — a `microworld` grep misses `bin/dashboard/` entirely). Mints the **Microworld silo** glossary entry in `CONTEXT.md`, cross-linked to **Microworld dashboard**, **Microworld bundle**, and **Reporter**. Closes the plan; two follow-up issues (#426, #427) are filed but deliberately out of this unit's scope.

### Changed
- **`docs/adr/0029-microworld-silo-namespaced-directories.md`** (new): decision, rejected alternatives, and the explicit non-rewrite consequence for historical path citations in `CHANGELOG.md`, `.claude/wiki/changelog.md`, `docs/plans/`, and `docs/adr/`.
- **`CONTEXT.md`**: new **Microworld silo** glossary entry.
- **`.claude/wiki/changelog.md`**: entry for the silo reorg.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.69 → 0.31.70.

**0.31.69 — Wire the measured heavy-unit surface into the protocol and the reviewer (gh374, Step 13 of docs/plans/2026-07-28-microworlds-ubiquitous-language-human-review.md).** Amends the existing `## Fourth verdict: escalate-to-human` section of `templates/persona-protocol.md`, `agents/reviewer.md`'s ESCALATE-TO-HUMAN bullet, and both adapter ports to document that the reviewer runs `hooks/scripts/heavy-trigger.sh` (Step 12, #373) once per unit over its own review range before settling a verdict. `surface: heavy` is sufficient, never necessary, for the heavy-unit trigger — it mechanizes ADR-0004 criterion 1 only; `surface: light` means just that criterion 1 is unmet, criteria 2/3 remain reviewer judgment; `surface: unknown` is treated as `heavy`. A `heavy` reading the reviewer PASSes through anyway is recorded as `heavy-surface override: <reason>` appended to the `.pass` marker's notes, never its required first line. No new top-level `## ` heading; pointer discipline preserved (ADR-0004's thresholds are never restated). Adds a `measured heavy-unit surface` glossary entry to `CONTEXT.md`, cross-linked with `Measured reviewer tier`.

### Changed
- **`templates/persona-protocol.md`**: `## Fourth verdict: escalate-to-human` section — new `Measured heavy-unit surface` paragraph added after the existing Trigger paragraph.
- **`agents/reviewer.md`**: "On ESCALATE-TO-HUMAN" bullet extended with the same script-invocation and override-recording rules.
- **`adapters/cursor/rules/persona-protocol.mdc`**, **`adapters/codex/agents-md-fragment.md`**: independently worded condensed ports of the same three points.
- **`CONTEXT.md`**: new `measured heavy-unit surface` glossary entry, cross-linked with `Measured reviewer tier`.
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.68 → 0.31.69.
- **`.claude/agents/*.md`**, **`.claude/persona-protocol.md`**, **`.claude/protocol-digest.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.

**0.31.68 — Non-blocking notes channel: glossary entry, version bump, and render fixed point (gh295-3, Step 3 of docs/plans/2026-09-01-advisory-note-channel-gh295.md).** Adds a `## Language` glossary entry to `CONTEXT.md` defining the **non-blocking note** channel: the two tags (`NOTE[spec]:`/`NOTE[code]:`), the required `Non-blocking notes:` anchor, the deterministic sweep (`marker-verify.sh --notes` / `marker-audit.sh --notes`) as the read side, the gitignored best-effort store, and cross-links to the **state-artifact species** entry where `.pass` markers are already listed. Extends the AC2.1 branch-agreement check in `tests/marker-verify.test.sh` to include `CONTEXT.md` as a third file (AC3.3), ensuring all three literals stay synchronized across the parser (`marker-verify.sh`), reviewer duty (`agents/reviewer.md`), and glossary definition (`CONTEXT.md`). Final unit of the #295 plan (Steps 1, 1b, and 2 already PASSed); closes #295.

### Changed
- **`.claude-plugin/plugin.json`**, **`package.json`**: version bump 0.31.67 → 0.31.68.
- **`CHANGELOG.md`**: entry for 0.31.68.
- **`CONTEXT.md`**: new `## Language` entry defining **non-blocking note** channel with tags, anchor, sweep contract, gitignored store, and marker cross-link.
- **`tests/marker-verify.test.sh`**: AC2.1 branch-agreement check extended to include `CONTEXT.md` as a third file (AC3.3); mutation proof added to the suite.
- **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update --force-render`.

**Scoped marker relevance closes jammed-reviewer incident (gh425-1/-2/-3/-4, docs/plans/2026-09-02-blocked-marker-scoping-gh425.md).** A stray `.blocked` marker in `.claude/reviewed/` silently jammed every reviewer's pending-review flag-clearing, project-wide. Root cause: `stop-gate.sh` checked for `.blocked`/`.escalated` markers directory-wide rather than scoped to the stopping reviewer's own units. The fix (`gh425-3`) scopes the marker check to the reviewer's review-join stamps, falling back to the directory-wide check when no scoping information is available (zero stamps or all malformed). A stray marker for an unrelated unit is now logged as `marker-out-of-scope=<unit>` instead of silently blocking. Test-suite isolation is hardened (`gh425-2`) to prevent fixture-marker leaks; a standing guard asserts `.claude/reviewed/` entry list is unchanged across a `validate.sh` run. Leaked fixtures are removed and the corrupted marker is rewritten (`gh425-1`). See [ADR-0028](docs/adr/0028-scoped-marker-relevance-leaked-stamp-asymmetry.md) for the analysis (including the asymmetry between inert leaked stamps and absorbing leaked markers) and [gh425 plan](docs/plans/2026-09-02-blocked-marker-scoping-gh425.md) for implementation details.

### Changed
- **`hooks/scripts/stop-gate.sh`** (step 0.5 comment): scoped marker check described; no longer claims directory-wide glob.
- **`hooks/scripts/lib/stop-gate-core.sh`**, **`adapters/codex/hooks/scripts/lib/stop-gate-core.sh`**, **`adapters/cursor/hooks/scripts/lib/stop-gate-core.sh`**: review-join state consulted before marker check; scoped unit set gates marker relevance; `marker-out-of-scope` logged per skipped marker.
- **`hooks/scripts/reviewer-route-gate.sh`**, **adapter ports**: review-join stamps bound to scoped-set building (no logic change, mirrored parity maintained).
- **`tests/marker-write.test.sh`**, **`hooks/scripts/marker-write.sh`**, **`.claude/hooks/scripts/marker-write.sh`**: `CLAUDE_PROJECT_DIR` pinned on all helper invocations; `.dot` override-friendly per state-access.sh pattern.
- **`tests/validate.sh`**: standing guard registered asserting `.claude/reviewed/` entry list unchanged across suite run.
- **`CONTEXT.md`**: new glossary entries for `scoped unit set`, `marker relevance scoping`, and `marker-out-of-scope` audit token.
- **`templates/persona-protocol.md`**: one-unit-at-a-time invariant now documented as complemented (not solely depended upon) by scoped-relevance mechanism; reference to ADR-0028 added.
- **`.claude/persona-config.json`**, **`.claude/hooks/scripts/`** mirrors: regenerated via `node bin/cli.js --update --force-render`.

**0.31.67 — Propagate the `via:` transcription duty to the reviewer persona and the Codex port (gh377-6a, Addendum A → Step 8 of docs/plans/2026-08-15-dashboard-decision-run-and-pill-controls.md).** Step 6 landed the `via:` transcription duty (and the dashboard-as-second-authoring-path text) in `templates/persona-protocol.md` and the Cursor port, but `agents/reviewer.md` has no `ANTISLOP:BEGIN` markers, so it was never reached, and the Codex port was skipped for both halves. This unit edits `agents/reviewer.md`'s approve route directly, ports both halves to `adapters/codex/agents-md-fragment.md`, and adds `'Microworld dashboard'`, `'via: terminal'`, `'via: dashboard'` to `tests/adapter-protocol-parity.test.js`'s `ESCALATION_PROBES` so this drift class fails the merge gate going forward. No behaviour change — a propagation fix for an already-landed protocol amendment.

**Protocol amendment: Dashboard-confirmed DECISION routing and `via:` attribution (gh383, Step 6 of docs/plans/2026-08-15-dashboard-decision-run-and-pill-controls.md).** The DECISION file resolution now documents a second authoring path: the human may confirm the write via the Microworld dashboard using a confirmation code delivered to the terminal, alongside the existing terminal copy/heredoc path. An optional `via:` body line records the delivery method (absent by default, `via: terminal` for the terminal path, or `via: dashboard` for the dashboard path). When present in the DECISION file, the reviewer appends ` via: <value>` to the `human:` attestation line so an auditor can see which path was used.

### Changed
- **`templates/persona-protocol.md`**: amended "in their own terminal" sentence to name dashboard confirm-write as a second path; added `via:` line documentation; extended approve row to show ` via: <value>` appended to attestation when present.
- **`adapters/cursor/rules/persona-protocol.mdc`**: ported the same substance in the same commit.
- **`.claude-plugin/plugin.json`**: version bump 0.31.65 → 0.31.66.
- **`.claude/persona-protocol.md`**, **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update`.

**New `harness-integrity-gate.sh`: configless write-deny for the harness's own control surface (gh418, Step 2 of docs/plans/2026-08-25-harness-trust-gaps.md).** Registered on both `PreToolUse (Write|Edit)` and `PreToolUse (Bash)` in `hooks/hooks.json`, this new gate hardcodes a deny — no config, no grant branch, no identity exemption — on writes to Set A (the harness's persona-selection config file, plus `.claude/{review,dispatch,microworld,wip}-audit.log` and each `.seal` sidecar, checked on both branches) and Set B (`hooks/hooks.json`, `.claude/settings.json`, and the gate script itself, checked on the Write/Edit branch only — a ratified ADR-0025 gap, since a Bash text-scan for these paths would fire on ordinary prose in this repo's own test suites). The persona-config path is never spelled as one contiguous literal in the gate's own source (built by string concatenation) so a grep for the literal filename over the script proves it is never read as a config or precondition. Self-protecting rather than `protectedPaths`-listed, since its own Set B already denies writes to itself; `tests/protected-paths-coverage.test.js` gains a reasoned exemption entry for it.

### Changed
- **`hooks/scripts/harness-integrity-gate.sh`** (new): the gate script.
- **`hooks/hooks.json`**: registers the new gate on both the `Write|Edit` and `Bash` `PreToolUse` matchers.
- **`tests/harness-integrity-gate.test.sh`** (new): Set A/Set B coverage, Bash GUARD carve-outs, hot-path line-number ordering assertion, and two mutation controls (branch-disjointness, Set-B-on-Bash asymmetry regression).
- **`tests/protected-paths-coverage.test.js`**: adds a reasoned exemption entry for the new, self-protecting gate script.
- **`.claude/hooks/scripts/harness-integrity-gate.sh`** (new), **`.claude/persona-config.json`**: regenerated mirror and `fileHashes` entry via `node bin/cli.js --update`.

**Append-only audit-log seals: `audit_append`/`audit_seal_verify`/`audit_rotate` (gh415, Step 3 of docs/plans/2026-08-25-harness-trust-gaps.md, complete — all 23 append sites converted).** New `hooks/scripts/lib/audit-log.sh` makes erasing an audit log detectable: `audit_append` appends then rewrites a `<log>.seal` sidecar (`lines=<N> sha256=<hash>`); `audit_seal_verify` reports `ok|truncated|missing-seal|absent|unverifiable`; `audit_rotate` archives a log to `<dot>/audit-archive/` and reseals a fresh one. New `bin/harness-integrity.sh` (always exit 0) reports `harness-integrity=<ok|drift|tampered|unverifiable> config=<ok|drift|missing> logs=<ok|LIST>`, with a `--rotate` mode. `bin/human-review-cleanup.sh`'s pre-existing log-rotation sweep now reseals via the same library after preserving its tail line (for `stop-gate.sh`'s defer-dedup), so a legitimate `--apply` rotation never reads as tampering to `audit_seal_verify`. Every gate and shared library that appended to an audit log (`dispatch-hygiene.sh`, `human-decision-gate.sh`, `reviewed-path-gate.sh`, `task-gate.sh`, `lib/stop-gate-core.sh`, `lib/microworld-rerun-core.sh`, `lib/reviewer-route-gate-core.sh`, `lib/agent-identity.sh`, `lib/microworld-queue.sh`) now calls `audit_append` instead of a raw `>>` redirection; the written log-line format is unchanged. `hooks/scripts/lib/audit-log.sh` is documented as detecting accidental truncation/deletion, not an adversary who truncates and reseals. `.gitignore` gains `.claude/*.log.seal` and `.claude/audit-archive/`. `.claude/persona-config.json`'s `protectedPaths` is unchanged in scope by Step 3 (the 5 existing entries for the converted `lib/*.sh` files are retained per spec 2 Unit E's coverage policy — being a critical/shared hook library, not the append-append style, is what earns protectedPaths coverage); one new entry is added for the new `hooks/scripts/lib/audit-log.sh` file itself.

### Changed
- **`hooks/scripts/lib/audit-log.sh`** (new), **`bin/harness-integrity.sh`** (new): the seal library and its read-only reporter/rotator CLI.
- **`bin/human-review-cleanup.sh`**: sources `lib/audit-log.sh`; `rotate_log()` reseals the fresh (tail-preserved) log after archiving.
- **`bin/cli.js`**: `SHARED_HOOK_LIB_FILES` gains `'audit-log.sh'`.
- **`hooks/scripts/dispatch-hygiene.sh`**, **`hooks/scripts/human-decision-gate.sh`**, **`hooks/scripts/reviewed-path-gate.sh`**, **`hooks/scripts/task-gate.sh`**, **`hooks/scripts/lib/stop-gate-core.sh`**, **`hooks/scripts/lib/microworld-rerun-core.sh`**, **`hooks/scripts/lib/reviewer-route-gate-core.sh`**, **`hooks/scripts/lib/agent-identity.sh`**, **`hooks/scripts/lib/microworld-queue.sh`**: raw `>>` appends replaced with `audit_append`.
- **`hooks/scripts/stop-gate.sh`**, **`hooks/scripts/microworld-rerun.sh`**, **`hooks/scripts/reviewer-route-gate.sh`**: now source `lib/audit-log.sh` before their extracted core/queue logic.
- **`tests/audit-seal.test.sh`** (new), **`tests/fixtures/seed-truncated-log.sh`** (new): C3.3/C3.4 coverage.
- **`tests/stop-gate-deferred-microworld.test.sh`**, **`tests/stop-gate-microworld-skip.test.sh`**: isolated-fixture mutation harnesses now also copy `lib/audit-log.sh` alongside `lib/agent-identity.sh`, matching `stop-gate.sh`'s new dependency.
- **`tests/human-review-cleanup.test.sh`**: archive-detection globs now exclude `*.seal` so the new sidecar isn't mistaken for a rotated archive.
- **`.gitignore`**: `.claude/*.log.seal`, `.claude/audit-archive/`.
- **`.claude/persona-config.json`**: `protectedPaths` unchanged for the 5 existing entries (`hooks/scripts/lib/{agent-identity,microworld-rerun-core,microworld-queue,stop-gate-core,reviewer-route-gate-core}.sh` remain covered); one new entry added for `hooks/scripts/lib/audit-log.sh`.
- **`adapters/codex/hooks/scripts/lib/audit-log.sh`**, **`adapters/cursor/hooks/scripts/lib/audit-log.sh`** (new): adapter mirrors, plus regenerated `.claude/hooks/scripts/*` mirrors and `.claude/persona-config.json`'s `fileHashes` via `node bin/cli.js --update`.

## [0.31.65] - 2026-08-25

**Writer-tier re-pricing to `sonnet`, reversing ADR-0010 (spec unit D, agent-throughput-performance-dampeners).** Lead-programmer default model changes from `haiku` to `sonnet` based on measured FAIL-rate doubling post-ADR-0010 (16.7% pre → 32.5% post) and measured cost concentration in re-verification rather than writer tier (opus 58.6% vs haiku 4.6% of total spend). The reversal is ratified (user, 2026-08-25) with explicit forward-verification rule: after ≥60 units on `sonnet` default, FAIL rate must fall below 32.5%, else the amendment must be revisited. A new cost-accounting script (`scripts/spend-accounting.sh`, --until cutoff required) records the decision basis and serves as the standing tool for forward verification. The escalation ladder starts one rung higher (sonnet → opus on FAIL, rather than haiku → sonnet → opus). No pre-emptive tier prediction is reintroduced; `task-master` tagging remains reactive. The reviewer-gate ratchet and ADR-0009 measurement remain untouched.

### Changed
- **`agents/lead-programmer.md`**: `model: haiku` → `model: sonnet` frontmatter change (triggers constitution P3).
- **`agents/orchestrator.md`**: "Haiku units escalate on first FAIL" → "Sonnet units escalate on first FAIL… on `sonnet` (not sonnet again)" with escalation to `opus` (not `sonnet`).
- **`agents/task-master.md`**: per-unit model tag default value `haiku` → `sonnet` in both the reactive escalation section and the documentation.
- **`README.md`**: persona table, lead-programmer row: `model` column changed `haiku` → `sonnet`.
- **`CONTEXT.md`**: Writer-tier glossary entry and any references to the default changed from `haiku` to `sonnet`.
- **`docs/adr/0010-implementer-haiku-default.md`**: status line amended to mark ADR as superseded by ADR-0026, forward link added.
- **`docs/adr/0026-writer-tier-reversed-to-sonnet.md`** (new): decision, ratification, measured basis (§B4 figures), acknowledged confounds, forward-verification rule, cost-accounting script commitment.
- **`scripts/spend-accounting.sh`** (new): read-only cost-accounting script accepting --until <ISO-8601> cutoff, emits per-model spend and per-period FAIL rate in stable JSON, based on transcript corpus and `.claude/reviewed/` markers.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.64 → 0.31.65 (constitution P3).
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/protocol-digest.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update --force-render` (G1/G2).

**Fix `_memo_setup`'s suite memo defeating mutation-proof microworld bundles (memo-key-1, 2026-08-26).** The suite-level memoizing `bash` wrapper in `hooks/scripts/lib/microworld-queue.sh` keyed its cache on the test file path alone, so a bundle invoking the same suite twice under a differing environment (e.g. `GATE_UNDER_TEST=...`, the pattern `microworlds/rpg-canon-2` and `microworlds/hdg-anchor-1` both use) was served the first call's cached exit code instead of re-executing — a false-negative mutation proof, already flagged as an unresolved carried-forward finding in `spec2-unitA.pass` note N6. The cache key now includes a `cksum` digest over the full argv and `env | sort`, plus a per-shell `<key>.$$.seen` guard so a same-environment in-tree mutation is never served a stale hit either; an existing `.rc` file is never overwritten. `_drain_loop` also flushes the memo's `results/` directory at the top of every outer pass, so a second drain pass (triggered by a fresh edit) never reuses a first-pass result. AC-A4 suite-level dedup (one execution shared across bundles invoking the same unmutated suite) is unregressed. No version bump (P3 not triggered — no version-stamped files touched).

### Changed
- **`hooks/scripts/lib/microworld-queue.sh`**: `_memo_setup`'s cache key composition and `.seen` guard; `_drain_loop`'s per-pass memo flush.
- **`tests/microworld-rerun.test.sh`**: two new regression cases, `(k)` (mutation-proof: differing env prefix yields a different exit code even with the cache pre-populated) and `(l)` (per-pass flush: a bundle re-enqueued mid-run is re-executed in drain pass 2, not served pass 1's result). Both mutation-proved in both directions.
- **`.claude/hooks/scripts/lib/microworld-queue.sh`** / **`adapters/codex/hooks/scripts/lib/microworld-queue.sh`** / **`adapters/cursor/hooks/scripts/lib/microworld-queue.sh`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update --force-render` (G1/G2).

**Fix `rollout-preflight.sh`'s staleness gate reporting a false, permanent `unmet-on-staleness` for every spec without a `--reverify` implementation (rollout-reverify-gap, 2026-08-26).** `wave_staleness_check` compared each owning spec's plan-doc mtime against a `--reverify` stamp file that only `reverify_spec6` can ever write, so specs 1-4 (owning W1, W4, W5, W6, W7, W10) reported `unmet-on-staleness` unconditionally and indistinguishably from a real staleness finding. A new `REVERIFY_IMPLEMENTED` table names which specs have a real `--reverify` implementation; `wave_staleness_check` now prints a distinct `no-reverify-support` line for specs without one instead of the misleading `unmet-on-staleness`, and does not count it toward the stale return value. `reverify_spec` dispatches off the same table instead of a separate hardcoded case, so the two never drift. Spec 6's staleness reporting (W0, W8, W9) is unchanged (confirmed byte-identical before/after). No version bump (P3 not triggered — no version-stamped files touched).

### Changed
- **`scripts/rollout-preflight.sh`**: `REVERIFY_IMPLEMENTED` table (new), `reverify_supported()` helper (new), `wave_staleness_check`'s no-reverify-support branch, `reverify_spec`'s dispatch now reads `REVERIFY_IMPLEMENTED` instead of a separate case list.
- **`tests/rollout-preflight.test.sh`**: two new mutation-proved assertions -- W1 (spec 3, no support) reports `no-reverify-support` and never `unmet-on-staleness`; W9 (spec 6, has support) keeps its `unmet-on-staleness` wording unchanged.

## [0.31.64] - 2026-08-25

**Reviewer authors and stamps the escalation manifest (mw-step3, Step 3 of the 2026-08-25 microworlds-workflow-redesign plan).** At escalation time, the reviewer now verifies each `functions[]` entry's `location` against the escalation commit, corrects stale line ranges in the **packet copy only** (never the working bundle), authors `functions[]` when the unit has none, and stamps a `verifiedBy` block into the packet's `manifest.json` with agent, timestamp, commit SHA, authorship provenance (reviewer or implementer-verified), location checks, and corrections. The lead-programmer no longer authors `functions[]` at implementation time — authorship moves to the reviewer at escalation so it is coupled to the commit and party that the human actually trusts. The bundle-presence check accepts tier A units covered by `tests/watch-map.json` as a valid state. The dashboard's escalation view renders a provenance line when `verifiedBy` is present ("Verified by reviewer at commit: <sha>") and an explicit "unverified — carried over from implementation" marker when absent. Per constitution §3, both working bundles and watch-map entries remain gitignored/uncommitted (no diff bloat); only the packet copy carries `verifiedBy` (no reviewer-authored field enters the working bundle).

### Changed
- **`agents/reviewer.md`** / **`templates/persona-protocol.md`**: bundle-presence check accepts tier A (watch-map entry); escalation section adds `verifiedBy` verification and stamping logic (verify locations, correct in packet, author functions when needed, stamp block with authorship provenance).
- **`agents/lead-programmer.md`** / **`adapters/cursor/rules/persona-protocol.mdc`**: removed the `functions[]` authoring requirement for heavy-unit bundles (D7).
- **`adapters/codex/agents-md-fragment.md`** / **`adapters/cursor/agents/reviewer.md`**: hand-ported the bundle-presence and escalation language into both house styles (D8, D6 via adapter parity).
- **`bin/microworld-dashboard/discover.js`**: packet bundles now expose `verifiedBy` from `manifest.json` (AC3.4).
- **`bin/microworld-dashboard/decisions.js`**: escalation entries now read and expose `verifiedBy` from packet manifest (AC3.4).
- **`bin/microworld-dashboard/index.html`**: escalation view renders provenance line — "Verified by <agent> at <commit>" when `verifiedBy` present, "unverified — carried over from implementation" when absent (AC3.5).
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.63 → 0.31.64 (constitution P3).
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/protocol-digest.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update --force-render` (G1/G2).

## [0.31.63] - 2026-08-25

**Propagate the packet-brevity tightening from the mirrors to the generator sources (packet-brevity-1 fix-forward, completing what 87bc9a4 started).** 87bc9a4 lowered `CHANGES.md`'s soft cap from 400 to 120 lines (plus a terseness instruction for its four sections) and added `EXAMPLES.md`'s 2-to-4-line per-example brevity cap, but applied the edit only to the generated mirrors (`.claude/persona-protocol.md`, `.claude/agents/reviewer.md`) rather than the sources they are rendered from, breaking `bin/cli.js --update`'s byte-equality invariant and failing `tests/validate.sh`. The prose itself was already correct and unchanged here — only its location moves.

### Changed
- **`templates/persona-protocol.md`** / **`agents/reviewer.md`**: same soft-cap (400 → 120) and terseness/brevity wording the mirrors already carried, now in the actual generator sources.
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/protocol-digest.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update` (G1/G2) — content was already byte-identical, so this run only healed stale hashes and refreshed version stamps.
- **`adapters/codex/agents-md-fragment.md`** / **`adapters/cursor/rules/persona-protocol.mdc`**: same cap and brevity wording hand-ported into both house styles for consistency (not test-gated, but the same hand-duplicated instruction text).
- **`CONTEXT.md`**: **literate change summary** glossary entry's stale "soft cap 400 lines" corrected to 120.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.62 → 0.31.63 (constitution P3).

## [0.31.62] - 2026-08-20

**Replace the escalation packet's comprehension quiz with worked examples in the three normative sources (examples-1, Step 1 of the 2026-08-20 quiz-to-worked-examples plan).** `QUIZ.md` + `QUIZ-ANSWERS.md` — 3 to 5 self-administered questions with a separate answer key — are retired in favor of a single `EXAMPLES.md`: 3 to 5 worked examples, each a behavioural before/after grounded in `CHANGES.md` and the bundle, about consequence rather than recall. Examples are written whenever the change has an observable behavioural consequence and skipped for pure docs/formatting/comment/rename changes; a skip is now auditable — the `.escalated` marker body gains an `examples: <count>` or `examples: none — <reason>` line, which `PACKET.md` inherits automatically as a byte-identical copy. The reviewer's non-adjudication constraint (never grade, never gate) is retained and stated explicitly, now structurally trivial with no answer key but written down so a later editor cannot reintroduce grading. The approve-route attestation's `quiz:` token is renamed to `examples:`, with the token vocabulary changing from `passed-self-check | skipped | none-offered` to `reviewed | skipped | none-offered`; every existing rule carries over verbatim under the new name (first-class legitimate skip, approve-route only, absent-line fallback, marker-format safety). Landed in four units under one version, since only the first bumped the plugin version: examples-1 (protocol sources + mirrors, this paragraph), examples-2 (hand-maintained adapter ports + parity probes), examples-3 (dashboard composer/server/reader/client + tests), and examples-4 (this glossary/README/changelog documentation pass). No migration was needed for historical `.pass` markers or in-flight packets: `.claude/human-review/` was empty throughout (zero escalations mid-flight), and `task-gate.sh`'s `marker_valid()` reads a marker's required first line only, so pre-existing markers carrying an old appended `quiz:` line remain valid untouched.

### Changed
- **`templates/persona-protocol.md`**: "Fourth verdict: escalate-to-human" section — packet-creation bullet writes `EXAMPLES.md` in place of the quiz pair, with the when-needed rule and the `.escalated` marker's auditable-skip line; the approve-route attestation and its token-rules subsection renamed `quiz:` → `examples:` (`reviewed | skipped | none-offered`); all deletion/lifecycle bullets updated to name `EXAMPLES.md`.
- **`agents/reviewer.md`**: same substance ported into the reviewer's first-person voice — packet-creation, the `EXAMPLES.md` bullet, the approve-route transcription rules, and the packet-deletion list.
- **`agents/orchestrator.md`**: surfaces `EXAMPLES.md` in place of the quiz; the never-answer-the-quiz rule becomes never author/extend examples on the human's behalf; the `DECISION` template's approve-route third line becomes `examples: <token>`.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.61 → 0.31.62 (constitution P3).
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/protocol-digest.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update --force-render` (content) then `node bin/cli.js --update` (version-stamp refresh across all managed mirrors) (G1/G2).
- **`adapters/codex/agents-md-fragment.md`** / **`adapters/cursor/rules/persona-protocol.mdc`** (examples-2): hand-ported the same protocol change into both house styles.
- **`tests/adapter-protocol-parity.test.js`** (examples-2): `ESCALATION_PROBES` swapped the quiz literals for `EXAMPLES.md` / `examples: reviewed` / `examples: skipped` / `examples: none-offered`, with a mutation proof confirming the probe array actually gates on the new concept.
- **`bin/microworld-dashboard/decision-block.js`** / **`server.js`** / **`decisions.js`** / **`index.html`** (examples-3): `QUIZ_TOKENS` → `EXAMPLES_TOKENS` (`reviewed | skipped | none-offered`), the `quiz` context/form field renamed `examples` throughout, `EXAMPLES.md` read in place of `QUIZ.md`, and the answer-key reveal button, its container, and its lazy `/api/source` fetch deleted (the endpoint itself and its other two consumers are untouched).
- **`tests/dashboard-decision-block.test.js`** / **`dashboard-decision-run.test.js`** / **`dashboard-decisions.test.js`** / **`dashboard-decisions-client.test.js`** (examples-3): retargeted to the new vocabulary, one-for-one with each existing check's intent.
- **`CONTEXT.md`** (examples-4): **comprehension quiz** entry marked `[Retired in 0.31.62; see worked example below.]`, historical body kept; new **worked example** entry added as a subtype of **comprehension material**; **Escalation packet** entry names `EXAMPLES.md`; **Document pane** entry's enumeration drops the two retired quiz panes and gains `EXAMPLES.md`, six document panes renumbered to five.
- **`README.md`** (examples-4): "What's in the packet" and the following paragraph rewritten for `EXAMPLES.md` and the `examples:` token vocabulary, keeping the reader-facing reassurance that the material is theirs and a skip is legitimate.

## [0.31.61] - 2026-08-16

**Turn off `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` by default and document the confirmed roster/dispatch mitigations from the agent-teams research report.** A prior investigation (confirmed against Anthropic's own docs at https://code.claude.com/docs/en/agent-teams) established two facts this project had not yet acted on: **Fact A** — a teammate roster row that disappears after sitting idle "has been hidden, not stopped" (rows hide ~30s after the whole panel goes idle, more than 3 idle teammates collapse into a single `N idle agents` row, and a hidden row reappears on the teammate's next turn), so an absent row is never by itself proof a teammate terminated; **Fact B** — while `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` is enabled, *any* named subagent dispatch launches as a teammate whose completion surfaces only as a content-free idle notification unless it explicitly `SendMessage`s back, and per the docs verbatim, "An orchestration flow that waits on subagent results can stall." Since this project's own default dispatch style is unnamed specifically to avoid that stall, and the flag was nonetheless shipping `"1"` in both `.claude/settings.json` and `templates/settings-fragment.json`, every fresh install and this repo's own dev session carried the exact failure mode the "prefer unnamed dispatch" rule exists to avoid. The flag now defaults to `"0"`; agent-teams mode remains available as a deliberate per-task opt-in via `/antislop:start-feature-team`. Re-fetching the docs also settled an open question about the re-enable mechanism: Claude Code "reapplies settings-file `env` values to the running session when you save, and rereads the variable each time Claude spawns a subagent" — so flipping the value back to `"1"` in `.claude/settings.json` and saving takes effect on a live session without a restart; this is now documented as the verified mechanism rather than assumed.

### Changed
- **`.claude/settings.json`**: `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` changed `"1"` → `"0"`.
- **`templates/settings-fragment.json`**: same value change for new installs; `_comment` rewritten to state the off-by-default rationale (Fact B, cited with the doc URL and quote), point at `/antislop:start-feature-team` as the opt-in, and note the verified live-reapply re-enable mechanism, while keeping the existing default-teammate-model caveat intact.
- **`commands/start-feature-team.md`**: new precondition note near the top stating the flag now defaults off and documenting the verified toggle-without-restart mechanism (edit `.claude/settings.json`, save, no restart needed).
- **`agents/orchestrator.md`**: "Default dispatch naming: unnamed vs. named" section gains a paragraph citing Fact B as the now-confirmed mechanism behind the unnamed-dispatch default and cross-referencing the flag's new off-by-default shipped setting; "Managing a long-running background dispatch" section gains a new "A missing roster row is not proof a teammate is dead" subsection documenting Fact A, the `SendMessage`-first diagnostic before assuming a teammate is dead, and the escalation condition for filing a bug against `anthropics/claude-code` (a `SendMessage` failure while `~/.claude/teams/session-*/config.json` still lists the member as active, with that config snapshot attached).
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.60 → 0.31.61 (constitution P3).
- **`.claude/agents/*.md`**: regenerated via `node bin/cli.js --update` (G2).
- **`agents/spec-master.md`**: replaced the fixed "at most 5 questions total" interrogation cap with a per-round batch limit of ≤4 questions (`AskUserQuestion`'s own per-call schema limit) plus an explicit convergence-based stopping rule — keep returning Open Questions rounds until every taxonomy category is Clear or explicitly deferred as a named assumption, rather than stopping once a question budget is spent.
- **`agents/milestone-auditor.md`**: fixed a stale `grill-me`-as-invocation-target reference (`grill-me` is a disabled, non-invocable pointer; the actually invocable skill is `grilling`), using the same disambiguation parenthetical already used in `agents/spec-master.md`.

## [0.31.60] - 2026-08-16

**Reconcile the shared 2-FAIL-cap paragraph and fix a stale publish-threshold branch (adhoc-2026-08-16-cap-paragraph-reconcile, Step 1 of the 2026-08-16 ceremony-reduction-followups plan).** `templates/persona-protocol.md`'s "Cap at 2 FAILs per unit" paragraph still described the automatic `spec-master` debug-spec spawn that 0.31.59 removed in favor of a human `AskUserQuestion` gate; it now states that the human is asked how to proceed and points at `agents/orchestrator.md`'s own "At the 2-FAIL cap" section as the single source of truth, rather than restating (and drifting from) it. Separately, `agents/spec-master.md`'s publish-optional branch still read `<3 units`, leaving 3-, 4-, and 5-unit specs matching neither it nor the `≥6 units` publish branch; it is now `≤5 units`, making the two branches complementary and exhaustive.

### Changed
- **`templates/persona-protocol.md`**: rewrote the "Cap at 2 FAILs per unit" paragraph to defer to `agents/orchestrator.md`'s "At the 2-FAIL cap" section instead of restating the removed automatic-spawn behavior.
- **`agents/spec-master.md`**: fixed the stale `<3 units` publish-optional branch to `≤5 units`.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.59 → 0.31.60 (constitution P3).
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update --force-render` (G2). The Codex/Cursor/prototype ports already carried the correct wording and were not touched.

## [0.31.59] - 2026-08-16

**Ceremony reduction for the solo-operator posture (gh405, Step 5 of the 2026-08-15 ceremony-reduction-solo-operator plan).** Cuts the per-unit ceremony cost of this repo's own persona workflow along four axes, without deleting any load-bearing rule: (1) solo-operator posture — `.claude/persona-config.json` now sets `humanReviewMode: "off"` and `dispatchHygiene.mode: "warn"`, so heavy units no longer force a human escalation pause and dispatch-hygiene violations are logged (`.claude/dispatch-audit.log`) rather than blocked; (2) the `milestone-auditor` gate is now on-demand (explicit operator request) rather than unconditional at every milestone boundary; (3) `spec-master`'s fast path widens from ≤2 to ≤5 dispatchable units, with the `to-spec` tracker-publish threshold moving in lockstep to ≥6 units; (4) the 2-FAIL cap no longer auto-spawns an `opus` debug-spec cycle — the orchestrator now asks the human via `AskUserQuestion` with three discrete options (debug spec, direct `lead-programmer` dispatch, or park the unit) before proceeding. **Two risks are accepted plainly, not softened:** **R1** — with `humanReviewMode: "off"`, units meeting ADR-0004's heavy-unit trigger (security-sensitive surface, structural change, large diff) now ship on reviewer PASS with no forced human comprehension pause; this is the single largest safety reduction in this plan. **R3** — `dispatchHygiene: "warn"` de-fangs H3, the re-dispatch guard that blocks respawning a unit already holding a `.pass` marker; warn mode keeps the audit-log record but nothing stops the dispatch, so H3's protection against duplicate work is lost as an active gate and survives only as a trail. Both are accepted as a local, solo-operator posture; the shipped plugin defaults are unchanged (ADR-0018's decision is not reversed).

### Changed
- **`.claude/persona-config.json`**: `humanReviewMode` set to `"off"`, `dispatchHygiene.mode` set to `"warn"` (Step 1).
- **`agents/orchestrator.md`**: milestone audit gate now on-demand; 2-FAIL cap now routes through `AskUserQuestion` with three options before a debug-spec cycle (Steps 2 and 4).
- **`agents/spec-master.md`**: fast path raised to ≤5 dispatchable units; `to-spec` tracker-publish threshold raised to ≥6 units (Step 3).
- New ADR at `docs/adr/0024-ceremony-reduction-solo-operator.md`, an inline annotation to `docs/adr/0018-human-in-the-loop-review-on-by-default.md`, and glossary entries in `CONTEXT.md` / `.claude/wiki/**`: authored separately by `scribe` (Dispatch B of this unit), not part of this commit's diff.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.58 → 0.31.59 (constitution P3).
- **`.claude/agents/*.md`** / **`.claude/persona-protocol*.md`** / **`.claude/persona-config.json`**'s `fileHashes`: regenerated via `node bin/cli.js --update` (G2).

## [0.31.58] - 2026-08-16

**Version bump and mirror regeneration (gh385-8, final step of the 2026-08-15 marker-commit-attribution milestone).** All functional changes from gh385-1 through gh385-7 (new `marker-commit-check` script and configuration key, updated hooks and personas) have already landed; this unit completes the milestone with version/mirror bookkeeping. Regenerates all script-driven mirrors (`.claude/agents/*.md`, `.claude/hooks/scripts/**`, `.claude/persona-config.json`'s `fileHashes` and `pluginVersion`) to ensure the tree is consistent and idempotent.

### Changed
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.57 → 0.31.58 (constitution P3).
- **`CHANGELOG.md`**: added this entry documenting the version bump and `marker-commit-check`.
- **`.claude/agents/*.md`** / **`.claude/hooks/scripts/**`** / **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update` (G2); all mirrors now reflect prior units' functional changes.

## [0.31.57] - 2026-08-15

**Add `heavy-trigger.sh`, a deterministic measured heavy-unit surface script (gh373, Step 12 of the 2026-07-28 microworlds/ubiquitous-language/human-review spec).** Measures ADR-0004 criterion 1 only (file count ≥ 8 or line count ≥ 400) and classifies a git range as heavy/light/unknown. Deliberately does NOT measure criteria 2 (structural/cross-cutting) or 3 (security-sensitive); the three-criterion rule and its application live in Step 13 (the reviewer wiring). Not registered in `hooks.json` per spec — the absence is the design. Hardened against path escaping via git `core.quotepath=false`, `diff.relative=false`, and leading-dash rejection, reused verbatim from `reviewer-tier.sh`'s pattern.

### Changed
- **`hooks/scripts/heavy-trigger.sh`**: new executable script, deterministic, exit 0 always, prints one line `surface: <heavy|light|unknown> files: <n|-> lines: <n|->`, measures ADR-0004 criterion 1 only.
- **`tests/heavy-trigger.test.sh`**: new test suite with boundary-sweep cases pinned on both sides (`8f-1L` ↔ `7f-1L`, `400L` ↔ `399L`), unmeasurable-range case (`empty-range`), real-world regression shapes (`gh137-18f-116L`, `gh299-24f-328L`), ADR drift guard, and mutation controls.
- **`tests/validate.sh`**: registration block for new suite (parallel to `reviewer-tier.test.sh` block).
- **`.claude/hooks/scripts/heavy-trigger.sh`**: mirror regenerated via `node bin/cli.js --update` (G2).
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.56 → 0.31.57 (constitution P3).
- **`.claude/persona-config.json`**: `pluginVersion` and `fileHashes` updated via `node bin/cli.js --update` (G2).

## [0.31.56] - 2026-08-15

**Add a comprehension quiz to the escalation packet's approve route (gh300, Step 11 of the 2026-08-09 human-review convergence follow-ups).** Of the DECISION channel's three terminal routes, approve was the only one a human could complete without demonstrating engagement: reject needs a reason, direct needs a directive, approve needed only a name. The reviewer now writes `QUIZ.md` and `QUIZ-ANSWERS.md` into the escalation packet directory in the same action that writes the `.escalated` marker, `PACKET.md`, and `CHANGES.md`. `QUIZ.md` holds 3 to 5 questions, each answerable from `CHANGES.md` and the bundle alone and each about **consequence rather than recall** ("what happens to X when Y is absent?", never "what is the new function called?" — a recall question is answerable by skimming); `QUIZ-ANSWERS.md` holds the answer key in a separate file so the human can attempt first and self-check after. It is a *speed regulator*, not a test. **Self-administered, recorded, and never graded by the reviewer — and never a gate.** The reviewer sets the questions and the key and stops there: it never reads the human's answers, never marks them, and never conditions a verdict, marker, or route on them, because a reviewer that could mark a human wrong and withhold approval would re-adjudicate the human (R6), destroying the property the escalation exists to create. What is recorded is one required `quiz:` token on the `.pass` marker's appended `human:` attestation line — exactly one of `quiz: passed-self-check`, `quiz: skipped`, or `quiz: none-offered` (that last only when no `QUIZ.md` was written) — stated by the human as a `quiz: <token>` body line in their decision file and transcribed by the reviewer. **`quiz: skipped` is a first-class legitimate outcome**: it must not block, warn, or be retried, and an absent `quiz:` line transcribes as a skip rather than stalling — naming only the success token would have built a gate by omission. The token rides on the *appended* attestation line, never the marker's required first line, so it cannot affect `task-gate.sh`'s `marker_valid()` (PASS marker format v3). Offered on the **approve route only**. Both files are deleted with the rest of the packet in all three terminal routes. Extends the existing `## Fourth verdict: escalate-to-human` section and its "Resolving an escalation" subsection — **no new top-level protocol section**, so the per-persona section matrix is untouched.

### Changed
- **`templates/persona-protocol.md`**: `## Fourth verdict: escalate-to-human` gains the `QUIZ.md` / `QUIZ-ANSWERS.md` creation bullet (question shape, separate answer key, the never-graded/never-a-gate authority rule, after-the-verdict ordering); the packet-lifecycle bullet names both files. "Resolving an escalation" gains the approve-row `quiz: <token>` on the attestation line, the three token values, the approve-route decision-file template with its `quiz:` body line, the first-class-skip rule (including the absent-line fallback), the approve-route-only rule, and the marker-format-safety note; the three-route deletion rule now names both files.
- **`adapters/codex/agents-md-fragment.md`** / **`adapters/cursor/rules/persona-protocol.mdc`**: hand-adapted condensed ports of the same creation, token, and deletion rules.
- **`agents/reviewer.md`**: authorship bullet (question shape, separate key, never-graded), the approve-route transcription rule (required token, verbatim from the decision body, absent-line fallback, no token on reject/direct), and the three-route deletion rule now naming both files.
- **`agents/orchestrator.md`**: new surfacing step in the `ESCALATE-TO-HUMAN` list — surface `QUIZ.md` **(if present)** and **must not answer the quiz** on the human's behalf, the exact analogue of the existing never-run-`run.sh`-and-pre-digest rule; the decision-template step gains the approve-route `quiz: <token>` line and the relay-verbatim / never-nag-a-skip rule; subsequent steps renumbered.
- **`README.md`**: "What's in the packet" names both files, plus a reader-facing paragraph on the three token values and the quiz being theirs rather than a test to pass.
- **`CONTEXT.md`**: glossary entry **comprehension quiz** (recorded, never graded, never gating, approve route only, the three tokens, marker-format safety, `_Avoid_` synonyms); the **Escalation packet** entry now names both files.
- **`tests/adapter-protocol-parity.test.js`**: the escalate-to-human parity row now takes an **array** of probes rather than a single header string, asserting both ports actually carry `QUIZ.md`, `QUIZ-ANSWERS.md`, all three `quiz:` tokens, `never graded by the reviewer`, and gh299's `Comprehension material only` sentinel. Closes the gap gh299's reviewer flagged: a header-only probe passed on a port that had silently dropped the packet's human-facing artifacts.
- Regenerated the six full-protocol `.claude/agents/*.md` copies and `fileHashes` via `node bin/cli.js --update` (G2).

## [0.31.54] - 2026-08-15

**Add `CHANGES.md`, a literate change summary, to the escalation packet (gh299, Step 10 of the 2026-08-09 human-review convergence follow-ups).** At escalation the human previously received a run command, a one-line inputs/expected description, the reviewer's would-be verdict and notes, and the bundle's `README.md` describing *the piece* — nothing describing *the change*, so forming an opinion meant reading a raw, alphabetically ordered diff. The reviewer now writes `CHANGES.md` into `.claude/human-review/<task-id>/` in the same action that writes the `.escalated` marker and `PACKET.md`: no new tool, no rendering pipeline, no HTML, just the reading of the diff that already produced the would-be verdict, written down. Fixed four-section shape so it cannot decay into a restated diff — `## Background`, `## What this change is for`, `## Walkthrough` (conceptual order, one subsection per idea, explicitly **not one subsection per file** and not alphabetical), `## What to look at first`. It quotes the diff rather than reproducing it, soft cap 400 lines, and its first line is byte-exact `Comprehension material only — the .escalated marker is the authoritative record.` — the same authority rule `PACKET.md` carries, applied to a second derived artifact. Authored *after* the would-be verdict is reached; it never gates or influences that verdict. A unit with `microworld: none` still gets one, and there it carries the entire human-facing payload. Deleted with the rest of the packet in all three of the DECISION channel's terminal routes, in the same reviewer action. Extends the existing `## Fourth verdict: escalate-to-human` section and its "Resolving an escalation" subsection — **no new top-level protocol section**, so the per-persona section matrix and the adapter parity map are untouched.

### Changed
- **`templates/persona-protocol.md`**: `## Fourth verdict: escalate-to-human` gains the `CHANGES.md` creation bullet (four-section shape, authority first line, quote-don't-reproduce, 400-line soft cap); the no-bundle bullet and the packet-lifecycle bullet now name it; the "Resolving an escalation" subsection states its deletion alongside `PACKET.md` and the bundle copy in all three routes.
- **`adapters/codex/agents-md-fragment.md`** / **`adapters/cursor/rules/persona-protocol.mdc`**: hand-adapted condensed ports of the same creation and deletion rules.
- **`agents/reviewer.md`**: authorship bullet (shape, authority line, after-the-verdict ordering, no-bundle case); the three-route deletion rule now names `CHANGES.md`.
- **`agents/orchestrator.md`**: new surfacing step in the `ESCALATE-TO-HUMAN` list — point the human at `CHANGES.md` **(if present)** and tell them to read it *before* the diff; subsequent steps renumbered.
- **`README.md`**: "What's in the packet" paragraph under `humanReviewMode`, naming `CHANGES.md`.
- **`CONTEXT.md`**: glossary entry **literate change summary**, contrasted with `PACKET.md` (explanation of the change vs. copy of the decision record; neither authoritative — the marker is); the **Escalation packet** entry now lists it.
- **`.claude/agents/*.md`** / **`.claude/persona-config.json`**: regenerated via `node bin/cli.js --update` (G2).
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.52 → 0.31.54 (constitution P3).

## [0.31.55] - 2026-08-15

**Document `humanReviewMode`'s on-by-default posture, the microworld bundle format, and three known limitations in `README.md` (gh137, Step 8a of the microworlds/ubiquitous-language/human-review spec).** README-only documentation unit. States plainly, without softening: `humanReviewMode` defaults to `critical`, not `off` — a real, intentional behaviour change for every already-adapted project on its next plugin update, chosen deliberately to counteract hyperscaling slop (this section already existed from Step 6's unit; unchanged here). Adds a new "Microworld bundles" section documenting the `microworlds/<unit-slug>/` layout (`manifest.json`, `run.sh`, `inputs/`, `expected/`, `README.md`) and its gitignored-scratch storage, including that a bundle is expected to be absent in a fresh clone and is never part of a reviewed diff. Extends the `antislop:ubiquitous-language` skill's Credits description (added by an earlier unit) rather than duplicating the skills-list line. Adds a "Reviewer and escalation limitations" subsection under "Known limitations" recording three items as documentation, not fixes: (a) R5 — a stale `.escalated` marker survives `skip:`, shared with the existing `.blocked` marker's pre-existing shape; (b) `package.json`'s `files` array shipping only 2 of the `skills/` directory's 17 skills is a recorded decision (skills reach users via git/marketplace, not npm), not a bug; (c) R10 — escalation packets at `.claude/human-review/<task-id>/` are untracked and do not survive `git clean -fdx`, a fresh clone, or a discarded worktree, an accepted consequence of keeping review scratch out of project history.

### Changed
- **`README.md`**: added "Microworld bundles" section (format + gitignored-scratch storage); extended the `antislop:ubiquitous-language` Credits bullet; added a "Reviewer and escalation limitations" subsection under "Known limitations" documenting R5, the `package.json` `files`-array gap, and R10.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.54 → 0.31.55 (constitution P3).
- **`.claude/persona-config.json`**: `pluginVersion` bump to match.

## [0.31.52] - 2026-08-15

**Correct `agents/agent-auditor.md`'s A1/A2/A3 interpretation prose to match what Steps 12 and 13 actually shipped (gh344, round 3 of the agent-auditor persona spec).** A1 now names both the `executed` and `refused` statuses and states plainly that a refused call means the tool was attempted and blocked, never invoked. A2 replaces the stale two-benign-class prose (which described `teammate-name`/`foreign-type` as "unclassified noise" and claimed "no calibration bound") with the shipped three-class output, stating the residual is the only real signal. A3 states that a nested `explorer` is protocol-sanctioned and suppressed, that the suppressed count is printed, and that a nested `reviewer` in the residual is a candidate review-ownership violation. Source and mirror change together in one commit, per the persona-doc convention.

### Changed
- **`agents/agent-auditor.md`**: rewrote the A1, A2, A3 interpretation blocks to describe the executed/refused split, the three-class A2 output, and the A3 explorer-suppression/nested-reviewer distinction.
- **`.claude/agents/agent-auditor.md`**: mirror regenerated via `node bin/cli.js --update --check`.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.51 → 0.31.52 (constitution P3).

## [0.31.51] - 2026-08-14

**Close the root cause behind executable-bit loss on hook scripts (gh273-2, Step 2 of #273 spec).** When the protocol's prescribed heredoc-fallback technique (used when Write/Edit are unavailable, e.g. in a teammate dispatch) recreates a file, it silently drops executable bits because shell redirection creates files at umask default (644). Step 2 adds mode-preservation guidance at the exact point the protocol prescribes that technique, closing the fail-open scenario in consumer projects where a lost `+x` on a directly-invoked hook script silently disables that gate. This is paired with Step 1 (gh273-1, merged earlier), which adds a merge-gate mode assertion; together they make the regression mechanically detectable at merge time and prevent it at the technique level.

### Changed
- **`templates/persona-protocol.md`**: added mode-preservation guidance to the `## Teammate Write/Edit fallback and gate rephrasing doctrine` section, immediately after the "fall back immediately to `Bash`" bullet, with guidance on capturing/restoring mode and a note that hook scripts are invoked directly, so a lost `+x` disables that gate outright.
- **`.claude/agents/*.md`** (lead-programmer, reviewer, spec-master, task-master, milestone-auditor): regenerated to include the new mode-preservation bullet; researcher omitted because it uses the slim protocol tier (`persona-protocol-slim.md`), which is designed to carry only role-agnostic content and does not include this section (out of scope per design).
- **`.claude/persona-protocol.md`** / **`.claude/protocol-digest.md`**: mirrors regenerated via `node bin/cli.js --update`.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.50 → 0.31.51 (constitution P3).

## [0.31.50] - 2026-08-14

**Give `bin/cli.js --update` an additive `--personas=` flag and an honest write/no-write flag split (#289, #291).** Two defects in the `--update` CLI surface, closed together because they touch adjacent argument-parsing code. `--personas=<a,b,c>` (#289) adds newly-registered optional personas to an already-adapted project by unioning them into the recorded `personaSelection` — never replacing it, unlike the fresh-scaffold path's `--personas=`, which does replace. `--check` (#291) is renamed to `--force-render`, its honest name for a control that forces the render loop and still writes; `--check` remains a deprecated alias that prints a stderr warning before any write. A genuine no-write `--dry-run` is added, covering all twelve write sites on the `--update` path and exiting `0`/`3`/`1` based on whether a live run would actually mutate the tree, closing a verification gap `--check`'s self-healing behaviour could not: `--check` silently repairs drift and exits `0` after writing, while `--dry-run`'s exit code is a direct, provable promise about the tree.

### Added
- **`bin/cli.js`**: `--update --personas=<a,b,c>` additive-union persona selection; `--dry-run`, a genuine no-write investigation mode for `--update` covering all twelve write sites with a mutation-based exit-code contract (`0`/`3`/`1`); `--force-render` as the new canonical name for the old `--check` force-the-loop control.
- **`tests/cli-backfill.test.js`**: coverage for the additive union (unknown/empty/legacy/core-persona tokens, atomicity), the `--dry-run` no-write proof with a mutation control, report-vocabulary and exit-code assertions, and a mode-/directory-aware `snapshotTree` helper.

### Changed
- **`bin/cli.js`**: `--check` is now a deprecated alias for `--force-render`; it still writes and now warns on stderr before doing so.
- **`CONTEXT.md`**: rewrote the `--update` semantics glossary entry to name `--force-render`, `--dry-run`, and the deprecated `--check` alias; added glossary entries for `--update --dry-run` and `--update --personas=` additive-union semantics.
- **`commands/update-antislop.md`**: documented `--dry-run` as the safe way to investigate an update before applying it.
- **`.claude-plugin/plugin.json`** / **`package.json`**: version bump 0.31.49 → 0.31.50 (constitution P3).

## [0.31.49] - 2026-08-14

**Add A7 (hook-block events) and A8 (agent-memory writes) informational report sections to `agent-audit.sh` (gh288-1, Step 1 of #288 spec).** These sections surface two classes of events the audit currently misses entirely — hook blocks on gate refusals and agent-memory writes — as informational observations (never blocking or gating). A7 parses `is_error: true` tool_result entries matching the `PreToolUse:* hook error: * BLOCKED:` pattern, grouping by (hook, tool) to show which gates blocked which operations per dispatch. A8 counts `Write`/`Edit` tool_use entries under `.claude/agent-memory/` or `.claude/projects/*/memory/`, surfacing where institutional memory is being written without interpreting content. Both are read-only, diagnostic surfaces — no new enforcement, no new false-positive cost. This closes the detection gap reported in issue #288's direction (b): institutional memory hardening via observability rather than content scanning.

### Added
- **`scripts/agent-audit.sh`**: new `# --- A7 ---` and `# --- A8 ---` sections, parsing hook blocks and agent-memory writes per dispatch and emitting findings-shaped JSON for consumption by the auditor persona and plain-text output.
- **`tests/agent-auditor.test.sh`**: new fixture sessions `s7` and `s8` (each with good/bad pair), privacy canary tests for both new sections, format-change tolerance test (C1.10), mutation proofs proving non-vacuity, detailed assertions on tool/hook distinction for A7 and A1-survivability check for A8.
- **`agents/agent-auditor.md`**: updated anomaly-check count and descriptions; added explicit statement that A7 and A8 are informational, never defects, following the A5 precedent.

### Changed
- **`.claude-plugin/plugin.json`**: version bump 0.31.48 → 0.31.49 (constitution P3).

## [0.31.48] - 2026-08-14

**Correct 6 stale doc/comment references left over from #348's protocol cleanup (adhoc-2026-08-14-fill-348-advisory-gaps).** #348's reviewers flagged these as out-of-scope-at-the-time advisory notes; this unit closes them out with no code-behavior changes.

### Fixed
- **`adapters/cursor/agents/orchestrator.md`**: ported the staleness-triggered `## Graph freshness (backstop duty)` wording (landed for the canonical persona in gh348-16) into the cursor adapter, which still had the old unconditional-per-unit rule.
- **`docs/adr/0003-hivemind-split-spec-master-task-master.md`**: appended a dated correction noting the "task-master mandatory for any debug-spec re-derivation" claim is superseded by gh348-9's ≤2-unit fast path routing for debug specs.
- **`docs/adr/0009-reviewer-tier-measured-eligibility.md`**: appended a dated correction noting the `.fail` disqualifier is no longer "enforced twice" — the orchestrator's separate pre-dispatch check was deleted in gh348-13.
- **`CONTEXT.md`**: repointed the "default-unnamed dispatch rule" glossary entry's deferred-backstop pointer to `docs/adr/0021-mechanical-report-loss-backstop-deferred.md`; updated the "FAIL routing (post-reviewer)" glossary entry to describe the ≤2-unit fast path instead of unconditional `task-master` routing for debug specs.
- **`docs/persona-design-notes.md`**: repointed the stale "Opus|Fable routing for spec-master and milestone-auditor" section citation to the current "Dispatch-model routing for spec-master, milestone-auditor, and task-master" section, and updated the fable-eligibility description to reflect fable's full removal (gh348-14).
- **`bin/microworld-dashboard/index.html`**: reworded the `renderBriefingView` comment and heading, which framed the view as specifically the removed milestone pre-audit checkpoint (gh348-15); the view itself is unchanged and still works as a general plan-doc-excerpt browser.

## [0.31.47] - 2026-08-14

**Make the graph-freshness backstop staleness-triggered (gh348-16, Step 16 of #348 spec).** Operator ruling accepts finding 3.6's second variant: the orchestrator's manual graph-update step is no longer an unconditional per-unit duty — it now runs only when the explorer's own report signals staleness (its existing fallback behavior at `agents/explorer.md:34-36`), which removes the per-unit cost while keeping the backstop reachable. The two automatic updaters (`PostToolUse` hook, pre-commit hook) remain the primary, always-on mechanism and are unchanged. This is the final unit of the 18-unit persona-efficiency-audit spec (#348), which is now complete.

### Changed
- **`agents/orchestrator.md`**: rewrote the `## Graph freshness (backstop duty)` section to gate the manual incremental-update command on the explorer's staleness report instead of running it unconditionally before every reviewer dispatch.
- **`.claude/agents/orchestrator.md`**: mirror regenerated via `node bin/cli.js --update`.

## [0.31.46] - 2026-08-14

**Drop the milestone pre-audit human-confirm checkpoint, reversing a thrice-affirmed prior rejection (gh348-15, Step 15 of #348 spec).** Operator ruling R9.5 accepts finding 3.3 and explicitly re-opens it after being shown the prior rejection verbatim: operator OQ4 originally said "keep it as-is"; Pass 3 Step 12 rejected the idea "on assessment, not deferred"; a 2026-08-06 re-affirmation said "recorded so a Pass 4 does not re-open it." This spec *is* that Pass 4, and the operator chose to override the anti-re-litigation marker. **What is NOT reversed**: Pass 3's F10 proposed making the milestone audit itself opt-in — this step does not do that. The milestone-auditor's dispatch remains completely unconditional and mandatory (`docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md:28`'s "the gate is not optional" claim survives unmodified).

### Changed
- **`agents/orchestrator.md`**: deleted the `## Milestone audit gate` section's numbered pre-audit checkpoint (fetch spec assumptions, `AskUserQuestion` confirm/challenge pass, stop-if-challenged); the milestone-auditor dispatch is now unconditional. Re-homed the surviving re-plan-on-challenged-premise rule ("a materially challenged premise routes back to `spec-master`, not an audit finding to log and move on") into the existing findings-relay paragraph, per the finding's own suggested fix.
- **`README.md`**: fixed a stale reference to the removed checkpoint in the `milestone-auditor` persona table row, found during this unit's downstream sweep.
- **`.claude/agents/*.md`, `.claude/persona-protocol{,-slim}.md`, `.claude/protocol-digest.md`**: mirrors regenerated via `node bin/cli.js --update`.

## [0.31.45] - 2026-08-14

**Collapse spec-master / milestone-auditor / task-master dispatch routing (gh348-14, Step 14 of #348 spec).** Operator ruling R9.4 accepted finding 3.4, and OQ-N1 resolved to option (a): `spec-master` and `milestone-auditor` now always dispatch on their `opus` frontmatter default — their `sonnet`/`fable` downgrade tiers are removed entirely; `task-master` is unchanged, still dispatching on its `sonnet` frontmatter default. This partially reverses operator OQ5 (which had rejected more-aggressive compression of this routing prose) and, per a gap found during this revision, makes `docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md:22`'s `milestone-auditor` fable-tier caveat false — annotated in the same unit. `### Reviewer gate model selection` and `hooks/scripts/reviewer-tier.sh` are untouched (operator OQ3's protection, verified byte-identical).

### Changed
- **`agents/orchestrator.md`**: collapsed `### Dispatch-model routing for spec-master and milestone-auditor` (40 lines) and `### task-master model routing` (11 lines) into one compact subsection; dropped the now-vestigial `Escalation symmetry` paragraph (no cheaper tier exists for either persona to escalate from anymore); trimmed the `fable` exclusion for `task-master` to a single guard line (kept deliberately per Pass 3 Step 6's precedent, to block accidental re-introduction); dropped the routing section's "step-9 pre-audit checkpoint" citation, which Step 15 removes wholesale.
- **`docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md`**: annotated the `milestone-auditor` fable-tier caveat as superseded by #348 (additive only, no body text deleted).
- **`.claude/agents/*.md`, `.claude/persona-protocol{,-slim}.md`, `.claude/protocol-digest.md`**: mirrors regenerated via `node bin/cli.js --update`.

## [0.31.44] - 2026-08-14

**Delete the redundant reviewer-gate `.fail` disqualifier paragraph, overriding a Pass-3 byte pin (gh348-13, Step 13 of #348 spec).** Operator ruling R9.2 accepted finding 1.6: the `` `.fail` disqualifier `` paragraph in § "Reviewer gate model selection" is pure prose redundant with `hooks/scripts/reviewer-tier.sh:73-75`'s mechanical, fail-closed enforcement of the same rule ("The script checks this too, but you check it as a belt-and-suspenders backstop"). This explicitly overrides Pass 3 Step 4 criterion 6c's byte-pin of that paragraph (`docs/plans/2026-08-03-efficiency-audit-remediation-pass3.md:1088-1100`) — the other two pinned paragraphs (`Downgrade-only asymmetry`, `Escalation.`) stay pinned, unmodified in content.

### Changed
- **`agents/orchestrator.md`**: deleted the `` `.fail` disqualifier. `` paragraph; repointed the surviving `Escalation.` paragraph's dangling "...via the `.fail` disqualifier above..." back-reference to name `hooks/scripts/reviewer-tier.sh` (the reviewer-gate ratchet) directly, since the paragraph it pointed to no longer exists.
- **`.claude/agents/orchestrator.md`**: mirror regenerated via `node bin/cli.js --update`.

### Fixed
- **C13.2's anti-regression byte-pin baseline re-anchored** (discovered mid-implementation): the criterion's original `e5b908f` byte-pin on the `Downgrade-only asymmetry` paragraph had been silently invalidated by `697541e` (2026-08-06, issue #236) reflowing the paragraph's line wraps (content unchanged, wrap points moved) — making the literal byte-pin unsatisfiable since that date, independent of this step. Re-anchored to `22a3bef` (this step's own pre-step baseline, matching the relative-pin idiom the rest of this document already uses) and switched from raw byte-equality to a whitespace-normalized content diff, since only wrap position may legitimately drift.

## [0.31.43] - 2026-08-14

**Route debug specs through the ≤2-unit fast path (gh348-9, Step 9 of #348 spec).** Reverses Pass 3 Step 9's carve-out (R9.3, operator ruling): a debug spec produced on 2-FAIL-cap escalation no longer mandatorily routes through `task-master` — it follows the same ≤2-unit fast-path rule as any other spec, saving a full `task-master` dispatch for the common case where the debug spec resolves to one or two units.

### Changed
- **`agents/orchestrator.md`**: removed the "any debug-spec re-derivation" carve-out from the opening routing bullet and the "Default feature pipeline" section (both previously mandated `task-master` for any debug spec regardless of unit count); rewrote the "At the 2-FAIL cap" escalation paragraph so a debug spec resolving to ≥3 units still goes to `task-master`, while one resolving to ≤2 units re-dispatches to `lead-programmer` directly.
- **`agents/task-master.md`**: removed the same carve-out from both of its "you are mandatory when..." statements (frontmatter-adjacent intro paragraph and the `Input` bullet).
- **`agents/spec-master.md`**: dropped "debug spec" from the `Standard path (≥3 units, ...)` parenthetical; rewrote the debug-spec section's "Revised spec step(s)" part to state explicitly that a debug spec resolving to ≤2 units emits the nine-element dispatch contract directly (skipping `task-master`), while one resolving to ≥3 units still routes through `task-master`.
- **`templates/persona-protocol.md`**: rewrote the "Cap at 2 FAILs per unit" paragraph (canonical, `include`d by orchestrator/lead-programmer/spec-master/milestone-auditor) to say the debug spec "routes through the same ≤2-unit fast path spec-master already owns" instead of unconditionally naming `task-master`.
- **`.claude/agents/orchestrator.md`, `.claude/agents/task-master.md`, `.claude/agents/spec-master.md`, `.claude/persona-protocol.md`, `.claude/agents/lead-programmer.md`, `.claude/agents/milestone-auditor.md`, `.claude/persona-config.json` (`fileHashes`)**: mirrors regenerated via `node bin/cli.js --update`.

### Notes
- `## Convergence follow-ups` routing is untouched and stays mandatory-through-`task-master` in all four locations — verified by occurrence count (line-join, wrap-immune), not raw `grep -c`: a plain line-based `grep -rc "Convergence follow-ups"` count shifts from 8 to 9 purely because one of this step's own edits (the orchestrator's "Default feature pipeline" paragraph) incidentally un-wrapped a pre-existing line break that had been hiding one occurrence from that naive count; the true occurrence count (`tr '\n' ' ' | grep -o ... | wc -l`) is unchanged at 3/4/3/0 across the four files before and after.
- ADR-0003's "spec-master never runs `to-tickets`" prohibition (`agents/spec-master.md`) is untouched — confirmed present.
- Neither `adapters/codex/agents-md-fragment.md` nor `adapters/cursor/rules/persona-protocol.mdc` carries the debug-spec carve-out or the "≥3 units, debug spec" phrase, so neither adapter port needed an edit.

## [0.31.42] - 2026-08-14

**Orchestrator body corrections and deletions (gh348-5, Step 5 of #348 spec, findings 1.5, 1.9, 2.4, 2.7).** Four independent findings in `agents/orchestrator.md`'s body.

### Changed
- **`agents/orchestrator.md`** (finding 1.5): relocated the "Deferred: mechanical report-loss backstop" section — including its investigation notes — to a new ADR, `docs/adr/0021-mechanical-report-loss-backstop-deferred.md`, and removed it from the persona body entirely.
- **`agents/orchestrator.md`, `agents/reviewer.md`** (finding 2.4): the dispatch-naming warning falsely claimed a mis-named reviewer dispatch "persists in no durable record" — in fact `reviewer-route-gate.sh` refuses an explicitly bad name outright at dispatch time, with a message. Rewrote both the orchestrator's paragraph and the reviewer's mirror-image paragraph to name the actual, unobserved residual: `reviewer-route-gate.sh` only inspects the *requested* `tool_input.name`, never the harness's post-spawn `agent_type`, so a correctly-named `reviewer` dispatch can still run under a harness name-collision auto-suffix that the gate cannot see (verified against `hooks/scripts/reviewer-route-gate.sh`, both the naming-refusal block and the `agent_type`/`tool_input.name` distinction its own header comments document).
- **`agents/orchestrator.md`, `agents/task-master.md`** (finding 1.9): the `## Dispatch hygiene` rules (including the `Unit: <id>` grammar) were stated verbatim in both files. Consolidated to `agents/orchestrator.md` as the canonical location; `agents/task-master.md` now points to it, noting that element 1 of its own nine-element dispatch contract already encodes rule 3.
- **`agents/orchestrator.md`** (finding 2.7): rephrased "You have no Write/Edit tool — anything requiring a file change routes to the lead-programmer, however trivial it looks" (read as an absolute prohibition) to reconcile it with the orchestrator's two already-documented, narrow Bash-based sentinel writes (`.claude/.dispatch-override`, the `defer:`/`skip:` pending-review flag content) — no Write/Edit *tool*, but specific sanctioned bookkeeping writes remain fine.
- **`agents/orchestrator.md`** (gh-304 consolidation, C5.6): merged the three-paragraph gh-304 restatement (naming rule, re-tasking discipline, roster check) into two paragraphs — the corrected naming-rule paragraph above, and a combined re-tasking-discipline-plus-roster-check paragraph — with all three rules still independently statable.
- **`.claude/agents/orchestrator.md`, `.claude/agents/reviewer.md`, `.claude/agents/task-master.md`, `.claude/persona-config.json` (`fileHashes`)**: mirrors regenerated via `node bin/cli.js --update`.

### Notes
- Finding 1.6 (reversing a byte-pinned anti-regression control) is explicitly excluded from this step and lands separately.
- Left untouched: the three byte-pinned "Reviewer gate model selection" safety paragraphs (`Downgrade-only asymmetry`, `` `.fail` disqualifier ``, `Escalation.`), `hooks/scripts/reviewer-tier.sh`, and the `## Milestone audit gate` / `## Graph freshness` / `## Per-unit model routing` sections (owned by not-yet-dispatched steps).

## [0.31.41] - 2026-08-14

**Correct the false `reviewed-path-gate.sh` "blocks any non-read-only Bash command" description (gh348-3, Step 3 of #348 spec, finding 2.1).** The corpus claimed the gate blocks non-read-only commands and allows read-only ones; live verification during the spec's authoring showed this is false — a purely read-only `head -1 <marker> ... 2>&1` was blocked (a redirect disqualifies it) and `sed`/`awk`/`git`/`rg` are never allowlisted at any subcommand. The gate's actual predicate is `command_is_provably_benign()`, an allowlist of specific inspection programs with no redirect/substitution/unlexable-construct tolerance, independent of whether the command is conceptually read-only.

### Changed
- **`agents/reviewer.md`, `templates/persona-protocol.md`** (the two locations the spec named that actually carried the false claim): replaced the "read-only ones included" sentence with wording naming `command_is_provably_benign()` and its allowlist/no-tolerance mechanism, preserving the surviving conclusion — an escalation packet must not be sited under `.claude/reviewed/` because a `run.sh` there is never on the allowlist.
- **`adapters/codex/agents-md-fragment.md`, `adapters/cursor/rules/persona-protocol.mdc`**: the spec's dispatch packet listed `agents/orchestrator.md` as the third location, but that file was verified (full read, all 547 lines) to carry no such claim at all — it never discusses why the escalation packet avoids `.claude/reviewed/`, only that the reviewer already placed it under `.claude/human-review/`. A repo-wide grep for the false sentence found two hand-authored adapter sources carrying it instead: this Codex adapter fragment (not auto-regenerated by `--update`, since no `.codex/` mirror exists in this repo) and the Cursor adapter's `persona-protocol.mdc` (likewise hand-authored, not auto-regenerated — no `.cursor/` mirror exists in this repo either). Both were corrected the same way, each matching its own file's plain-ASCII-hyphen style. The false claim existed in four locations total across the corpus, not three; all four are now corrected.
- **`.claude/agents/reviewer.md`, `.claude/persona-protocol.md`, `.claude/persona-config.json` (`fileHashes`)**: mirrors regenerated via `node bin/cli.js --update`.

### Notes
- `hooks/scripts/reviewed-path-gate.sh` and `hooks/scripts/lib/benign-command.sh` are untouched — this step is prose-only, documenting the gate's real behavior, never changing it.

## [0.31.40] - 2026-08-14

**Correct the protocol-excerpt documentation drift and add a mechanical check for it (gh348-10, Step 10 of #348 spec, finding N1).** `CONTEXT.md`'s "Protocol excerpt" entry and `.claude/wiki/protocol-delivery-tiers.md` had fallen out of sync with the live templates after gh348 Steps 4, 11, and 17 added/renamed sections: both docs still said `templates/persona-protocol.md` carried 16 canonical sections (live: 19) and `templates/persona-protocol-slim.md` carried 6 (live: 7).

### Changed
- **`CONTEXT.md`, `.claude/wiki/protocol-delivery-tiers.md`** (scribe, `d41ebd7`): Re-measured live counts and corrected both docs — 16 -> 19 full-tier, 6 -> 7 slim-tier. Re-enumerated the wiki's full-tier section list in template order, dropping "Reviewer roast-work advisory pass trigger" (no longer exists) and adding "Teammate Write/Edit fallback and gate rephrasing doctrine", "Blocked by a gate you do not own", "Fourth verdict: escalate-to-human", and "Microworld bundles"; added "Blocked by a gate you do not own" to the slim-tier list; corrected the orchestrator description, which now carries a real 5-section drop list (14 of 19) rather than the full untrimmed set.
- **`tests/protocol-doc-drift.test.js`** (new, this step): Extracts the documented section counts from both `CONTEXT.md` and the wiki and asserts they equal the live `grep -c "^## "` count of `templates/persona-protocol.md` and `templates/persona-protocol-slim.md`, so this drift class cannot silently recur. Registered in `tests/validate.sh`.

### Notes
- Out of scope, flagged for a future cleanup: the wiki's stale line counts (says 300/83 lines, actual 529/84) and a "Three fail-closed behaviours" heading that actually enumerates 4 items.

## [0.31.39] - 2026-08-14

**Compress the two-gate rephrasing doctrine to a pointer (gh348-17, Step 17 of #348 spec).** `reviewed-path-gate.sh` and `human-decision-gate.sh` already print their complete remediation — the sanctioned heredoc template, its rules, and which gate a path-rephrasing workaround is (and isn't) sanctioned for — in their own refusal text, which is the only moment that doctrine is actionable. The full-tier `## Teammate Write/Edit fallback and gate rephrasing doctrine` section (added by Step 11, `ba1ad48`) reproduced that doctrine a second time across ten always-loaded persona copies; this step replaces the two rephrasing bullets with a single pointer sentence.

### Changed
- **`templates/persona-protocol.md`:** Replaced the `reviewed-path-gate.sh` command-text-constraint bullet and the "That rephrasing move is sanctioned for `reviewed-path-gate.sh` only" bullet in `## Teammate Write/Edit fallback and gate rephrasing doctrine` with one sentence: both gates print their complete remediation in their own refusal text, and rewording a command to dodge `human-decision-gate.sh`'s scan is always a self-authorized bypass, never a sanctioned workaround. The call-time-rejection bullet, the Bash-heredoc fallback idiom, and the grant-independence note are untouched. Section count unchanged at 19; the section retains its own header (still carries the Write/Edit rejection, the heredoc idiom, and the grant-independence note, ~19 lines including header).
- **`hooks/scripts/human-decision-gate.sh`, `hooks/scripts/reviewed-path-gate.sh`:** Untouched — this step's premise is that their refusal text already carries the full doctrine; confirmed unchanged (`git diff --exit-code` on both) and `tests/human-decision-gate.test.sh` still passes.
- **`.claude/agents/*.md`, `.claude/persona-protocol.md`, `.claude/persona-config.json` (`fileHashes`):** Mirrors regenerated via `node bin/cli.js --update`.

### Notes
- `tests/adapter-protocol-parity.test.js` needed no change: the section header text is unchanged, only its body content was compressed.
- Kept untouched per the step's scope: `templates/persona-protocol-slim.md` (Step 12 already removed the slim copy of this doctrine); `## Blocked by a gate you do not own` (the pointer's natural home, already stated the general rule).

## [0.31.38] - 2026-08-14

**Re-home the slim-tier Write/Edit fallback doctrine to scribe only (gh348-12, Step 12 of #348 spec).** The slim protocol template has no per-persona trimming seam (`selectProtocolSections` throws for the slim tier by design), so the Write/Edit-fallback bullets in `## Agent-teams mode` were reaching all four slim personas (explorer, researcher, scribe, agent-auditor) even though only scribe genuinely holds `Write, Edit`. No trimming mechanism is built here (rejected as disproportionate); the doctrine is instead moved into scribe's own body as a short paragraph.

### Changed
- **`templates/persona-protocol-slim.md`:** Cut the Write/Edit-fallback bullets (call-time rejection, Bash-heredoc fallback, `reviewed-path-gate.sh` two-gate rephrasing constraint, grant-independence note) from `## Agent-teams mode`. Kept the `skills:`/`mcpServers:` non-application, foreground-subagents-vs-nested-teams, and `SendMessage`-reporting bullets, which apply to all four slim personas. Section count unchanged at 7.
- **`agents/scribe.md`:** Added a short `## Write/Edit fallback in a teammate dispatch` paragraph carrying the call-time rejection, the Bash-heredoc fallback idiom, and a pointer to the relevant gate's own refusal text for the rephrasing rules — scribe is the one slim persona that genuinely holds `Write, Edit` (`agents/scribe.md:7`).
- **`tests/adapter-protocol-parity.test.js`:** Corrected a stale comment (~line 127) claiming "three" personas receive `persona-protocol-slim.md`; verified count is four (explorer, researcher, scribe, agent-auditor).
- **`.claude/agents/*.md`, `.claude/persona-protocol*.md`, `.claude/protocol-digest.md`, `.claude/persona-config.json` (`fileHashes`):** Mirrors regenerated via `node bin/cli.js --update`.

### Notes
- Measured word-count saving (`wc -w` on the shipped `.claude/agents/explorer.md` mirror, before this step's regeneration -> after): 1409 -> 1145. This is the finding's headline win: explorer is meant to be fast and cheap, and it never needed this doctrine in the first place.
- Kept untouched per the step's scope: `templates/persona-protocol.md` (Step 17 owns the full-tier copy of this doctrine); the slim template's `Blocked by a gate you do not own` and `Terminal status line` sections; `selectProtocolSections`'s slim-tier throw — no slim trimming mechanism is built here.

## [0.31.37] - 2026-08-14

**Split the Agent-teams protocol section so its Write/Edit-fallback half can be trimmed for `orchestrator` (gh348-11, Step 11 of #348 spec).** Trim granularity is whole `## ` sections, but only the `SendMessage`/nested-teams bullets of `Agent-teams mode` apply to the orchestrator as team lead — the Write/Edit call-time-rejection doctrine does not, since the orchestrator's own tools list never includes them. Splitting the section is what makes that half independently droppable.

### Changed
- **`templates/persona-protocol.md`:** Split `## Agent-teams mode (only relevant if you were spawned as a teammate)` at its natural seam. The section now keeps only the `skills:`/`mcpServers:` non-application, foreground-subagents-vs-nested-teams, and `SendMessage`-reporting bullets. A new canonical section, `## Teammate Write/Edit fallback and gate rephrasing doctrine`, carries the rest: the `Write`/`Edit` call-time rejection, the Bash-heredoc fallback, the `reviewed-path-gate.sh` command-text constraint and two-gate rephrasing doctrine, and the grant-independence note. 18 -> 19 top-level sections.
- **`bin/cli.js`:** The new header is NOT added to `UNIVERSAL_PROTOCOL_CORE` (which would reach every persona via its unconditional spread into every row's `include`); it is instead added explicitly to the `include` list of every full-tier row except `orchestrator`, whose row gains it in `drop` alongside `A note on \`memory\`` (`Microworld bundles` was already dropped for orchestrator by Step 4). `assertProtocolMatrixComplete` and `assertNoDanglingCrossReferences` both still pass at module load. Non-vacuity demonstrated by temporarily leaving the new header in both `UNIVERSAL_PROTOCOL_CORE` and orchestrator's `drop`: throws `PROTOCOL_SECTIONS_BY_PERSONA['orchestrator'] lists the same section in both include and drop`. The stale comment above the matrix claiming orchestrator is carried "including the memory note ... the table wins over the iff-frontmatter rule" no longer matches reality after this drop; corrected in place.
- **`tests/adapter-protocol-parity.test.js`:** Added a `deferred` entry for the new header to both `codexMap` and `cursorMap`, alongside the existing `Agent-teams mode` deferral (both ports already drop agent-teams mode entirely for v1). Non-vacuity: removing either entry makes `checkPort()` throw `no parity-map entry`.
- **`.claude/agents/*.md`, `.claude/persona-protocol.md`, `.claude/persona-config.json` (`fileHashes`):** Mirrors regenerated via `node bin/cli.js --update`.

### Notes
- Measured word-count saving (`wc -w` on the shipped `.claude/agents/orchestrator.md` mirror, before this step's regeneration -> after): 8817 -> 8394.
- Kept untouched per the step's scope: `templates/persona-protocol-slim.md` (Step 12 owns the slim copy of this doctrine); the `Terminal status line` section, including its protected "Why it exists" rationale paragraph; `GATED_AGENT_SECTIONS`.

## [0.31.36] - 2026-08-14

**Trim duplicated protocol excerpt sections (gh348-4, Step 4 of #348 spec).** `PROTOCOL_SECTIONS_BY_PERSONA` drop-list edit only, no prose rewrite: reviewer drops `Fourth verdict: escalate-to-human` (full escalation procedure already at `agents/reviewer.md:165-254`) and `Microworld bundles` (its whole duty already stated at `agents/reviewer.md:57-66`); orchestrator drops `Third verdict`/`Fourth verdict` (already at `agents/orchestrator.md:176-235`) and `Microworld bundles` (neither authors nor verifies bundles) — a partial, operator-approved (2026-08-13) reversal of the Pass-1 A3 ruling that orchestrator's row is deliberately untrimmed; spec-master and task-master drop `Microworld bundles`. `lead-programmer` retains the full schema unchanged — it is the author.

### Changed
- **`bin/cli.js`:** Moved the four headers above from `include` to `drop` on the `reviewer`, `orchestrator`, `spec-master`, and `task-master` rows of `PROTOCOL_SECTIONS_BY_PERSONA`. `assertProtocolMatrixComplete` and `assertNoDanglingCrossReferences` both still pass at module load — no new dangling cross-reference introduced.
- **`.claude/agents/*.md`, `.claude/persona-protocol*.md`, `.claude/protocol-digest.md`, `.claude/persona-config.json` (`fileHashes`):** Mirrors regenerated via `node bin/cli.js --update`.
- **`tests/cli-backfill.test.js`:** Updated the two assertions that hard-coded the superseded A3 ruling ("orchestrator row must drop nothing") to check the row's actual include/drop lists instead; added a dedicated orchestrator include/drop check (orchestrator is kept out of `TRIMMED_PERSONAS` because that list also drives the memory-section iff-frontmatter check, which orchestrator is a documented exception to).

### Notes
- Measured word-count saving (`wc -w` on the shipped `.claude/agents/*.md` mirror, before this step's regeneration -> after): `reviewer.md` 7725 -> 5619; `orchestrator.md` 11137 -> 8817; `spec-master.md` 5697 -> 4946; `task-master.md` 4821 -> 4070; `lead-programmer.md` 4681 -> 4681 (unchanged, retains the full microworld schema as its author).
- The stale `tests/cli-backfill.test.js` assertions were not in this step's originally stated Affected files list — found while running `tests/validate.sh`. Fixing them is a direct, documented consequence of the operator-approved A3 reversal this step implements (`docs/plans/2026-08-13-persona-efficiency-audit-gh348.md` finding 1.1), not new scope.

## [0.31.35] - 2026-08-14

**Make cross-section protocol references self-contained (gh348-2, Step 2 of #348 spec).** `selectProtocolSections()` trims `templates/persona-protocol.md` per persona without checking whether the surviving rendered text still points at a dropped section — the root cause behind several dangling backward references (2.2/2.6).

### Changed
- **`templates/persona-protocol.md`:** Rewrote every dangling `above`/`below`/quoted-header backward reference found by inspection to state the needed fact inline instead of pointing elsewhere — four "WIP sentinel ... above" mentions now carry the sentinel's file path (`.claude/wip-handoff.<agent-id>`); the Review-ownership paragraph's `"Third verdict"`/`"Fourth verdict"` pointers and the `.blocked` marker's `(below)` pointer are inlined; "the cap below" (Third- and Fourth-verdict sections) and "`.fail` record above" (Continuing-after-a-FAIL-verdict section) — two more instances of the identical root cause, found while auditing every above/below occurrence, not originally named in the spec step — are also inlined. The `<!-- ANTISLOP:BEGIN persona-protocol -->` header comment no longer claims the block is "Role-agnostic content only"; it now says the block is trimmed per persona and does carry role-specific sections.
- **`bin/cli.js`:** Added `assertNoDanglingCrossReferences()`, a build-time guard next to `assertProtocolMatrixComplete` that rejects a `PROTOCOL_SECTIONS_BY_PERSONA` row whose `include` set keeps a section referencing (by quoted header name, or bare key phrase near "above"/"below") a header the same row `drop`s. Runs at module load against the real matrix.
- **`tests/protocol-cross-references.test.js`** (new): C2.1 (five named full-tier mirrors carry the sentinel's file path wherever they mention it), C2.2 (no mirror carries a bare Third/Fourth-verdict backward reference), and C2.3 (the guard, against both a synthetic dangling row and the real matrix) — registered in `tests/validate.sh`.
- **`.claude/agents/*.md`, `.claude/persona-protocol.md`, `.claude/persona-config.json` (`fileHashes`):** Mirrors regenerated via `node bin/cli.js --update`.

### Notes
- Found but explicitly out of scope: `templates/persona-protocol-slim.md` (used by slim-tier personas `agent-auditor`/`explorer`/`scribe`/`researcher`) has the identical "WIP sentinel ... above" dangle with no accompanying section at all — not in this step's Affected files list, left for a separate pass.
- The guard is not exhaustive by design: a reference that names the dropped CONTENT without naming the header itself (the "cap below" / "`.fail` record above" shapes above) is outside what a text-matching guard can see — documented in its own comment.

## [0.31.34] - 2026-08-14

**Remove anomaly check A5 from the agent auditor (gh366, Step 18 of #348 spec).** A5 flagged a subagent whose final message lacked the `STATUS:` line, but `agents/agent-auditor.md` itself documents that finding as "a prompt to resume the subagent, not a defect" -- a check defined to be non-actionable. Ships onto contested ground by explicit operator choice: #334, #337, and #290 all touch these same three files and must re-baseline against an A5-free corpus after this lands (R10.2).

### Changed
- **`scripts/agent-audit.sh`:** Removed the A5 detection block, its plain-text summary line, and its `jq` detail line. Header comment updated from "six anomaly checks (A1-A6)" to "five anomaly checks (A1-A4, A6)" -- A6 was NOT renumbered.
- **`tests/agent-auditor.test.sh`:** Removed the `a5bad`/`a5good` fixtures, the `assert_agent_finding A5` assertions, and the `mutation_proof A5 a5bad` invocation. Header comment updated to credit A1 alone for mutation-proof non-vacuity.
- **`agents/agent-auditor.md`:** Removed the "A5 -- Missing terminal status line" entry and corrected the surrounding check count.

### Notes
- Mutation-proof coverage falls from two anomaly checks to one (A1 only) as a direct, acknowledged cost of this change (C18.4).
- The `## Terminal status line` section of `templates/persona-protocol.md` is untouched -- the STATUS line itself is not being removed from the protocol, only the audit check that reported its absence.
- `#334`, `#337`, `#290` all collide with this step on the same three files; left open, to be re-baselined against an A5-free corpus by whoever picks them up next (R10.2).

## [0.31.33] - 2026-08-14

**Widen marker-filename charclass to match dispatch grammar (gh360, Step 7 of #348 spec).** The `is_sanctioned_marker_write()` function in human-decision-gate.sh now accepts dots and hashes in marker-file ids (e.g., `gh345.1.pass`, `gh#348.pass`), matching the id grammar used by other dispatch gates. Leading-dot and traversal rejection unchanged.

### Changed
- **`hooks/scripts/human-decision-gate.sh`:** Widened id charclass from `[A-Za-z0-9_-]+` to `[A-Za-z0-9_][A-Za-z0-9_#.-]*` (line 58). Updated header comment (lines 19-23) to document the widened charclass and traversal-prevention mechanism.
- **`.claude/hooks/scripts/human-decision-gate.sh`:** Mirror regenerated to match source byte-for-byte.
- **`tests/human-decision-gate.test.sh`:** Added four new test cases (N24-N27) covering dot-containing ids, hash-containing ids, leading-dot rejection, and traversal prevention. Mutation-proof verified.

### Notes
- All 22 existing attack-case tests pass unchanged (C7.2 verified).
- BASH_REMATCH indices remain stable (no new capture group added; id charclass widened in-place).
- Byte-identical sync of source and mirror confirmed (C7.5).
- Validation passes (C7.6 verified).

## [0.31.32] - 2026-08-14

**Remove `antislop:coding-discipline` skill from reviewer persona (gh359, Step 6 of #348).** The reviewer persona never writes code, so the coding-discipline skill was dead weight. This change removes it from the reviewer's `skills:` frontmatter line, leaving only `antislop:roast-work` and `antislop:ubiquitous-language`.

### Changed
- **`agents/reviewer.md`:** Removed `antislop:coding-discipline` from frontmatter `skills:` line (C6.1).
- All persona mirrors (`.claude/agents/reviewer.md`, etc.) regenerated via `--update` to match.

### Notes
- No body references to coding-discipline existed to remove (C6.2 verified).
- Validation passes (C6.3 verified).

## [0.31.31] - 2026-08-14

**Documentation: remove expired legacy-marker grace-period paragraph from persona protocol.** The grace period ending on 2026-07-27 expired 18 days ago. This change removes the descriptive paragraph referencing the 2026-07-27 cutover from the canonical protocol template and regenerates all inline mirrors, leaving the hook script's actual expiry logic untouched. Addresses gh355 (Step 1 of #348 spec).

### Changed
- **`templates/persona-protocol.md` (before "Pending-review flag" section):** Deleted "Until 2026-07-27 (legacy-marker grace period)..." paragraph describing the warning-and-allow behavior that expired and was superseded by unconditional rejection.
- All persona mirrors (`.claude/agents/*`, `.claude/persona-protocol.md`, `.claude/protocol-digest.md`) regenerated via `--update` to match.

### Notes
- `hooks/scripts/task-gate.sh` expiry logic is unchanged — only the prose describing it was deleted.
- `GRACE_PERIOD_END` constant remains in place and continues to guard the expired behavior path for backward compatibility.

## [0.31.30] - 2026-08-13

**Documentation update: annotate superseded fable-roast-pass policy in three ADRs (gh361, Step 8 of #348 spec).** ADR-0013 removes the separate fable advisory dispatch for roast-work. This change adds inline annotations to ADR-0004, ADR-0006, and ADR-0010 marking the affected passages as superseded by ADR-0013, following the precedent of ADR-0004's "Cost claim superseded" marker. Annotations are positioned adjacent to the dead text (not in footers) for immediate visibility to a reader following the pointer chain from `agents/reviewer.md` to ADR-0004's heavy-unit trigger.

### Changed
- **ADR-0004 (line 34):** Added marker after "Task-master tags heavy units" noting that the separate fable advisory pass is superseded by ADR-0013.
- **ADR-0006 (line 36):** Added marker after "Fable stays confined to" noting that the separate fable advisory dispatch is superseded by ADR-0013.
- **ADR-0010 (line 79):** Added marker after "A haiku-implemented unit satisfying the heavy criteria" noting that the separate fable advisory roast pass is superseded by ADR-0013.

### Notes
- No ADR body text was deleted; all changes are additions only.
- No new ADR numbers were allocated; the 0007 hole remains untouched.
- The roast-work advisory-only property (ADR-0004 Tension 1) and all other ADR content remain unchanged; only the specific passages about the fable dispatch are annotated.

## [0.31.29] - 2026-08-13

**Security fix: only the orchestrator (the main session) may spawn the `reviewer`.** A confirmed, twice-observed pattern: an `Agent` call dispatched to resolve a human escalation omitted `subagent_type`, defaulted to `general-purpose`, was refused the marker write by `reviewed-path-gate.sh`, and answered that refusal by spawning a nested `reviewer` to perform the write for it — a **self-authorized bypass**. Both occurrences were verified against the on-disk transcript store rather than taken on report (2026-08-11 gh134, where the nested `spawnDepth: 2` reviewer did write `.claude/reviewed/gh134.pass`; 2026-08-12 gh340, caught before any marker was written). The gh134 marker is well-formed and correctly transcribes a real human decision, so this was a process breach, not a forged verdict. Two layers ship together, because the evidence shows either alone is insufficient: `agents/orchestrator.md` already carried the prose instruction that occurrence 2 violated, and `general-purpose` loads none of this project's persona instructions, so an instruction-level rule is structurally unreachable for it.

### Fixed
- **Caller allowlist in `reviewer-route-gate.sh`.** A `reviewer`-targeted dispatch is now admitted only from the main session: an empty `agent_type` (`settings.json`'s `.agent` unset) or `orchestrator` (with it set, which ADAPT always does). Written as an allowlist rather than adding `general-purpose` beside the existing `lead-programmer` block, because a blocklist would have to enumerate every generic identity forever (`Explore`, `claude`, any future built-in) and would still leave `spec-master`, `scribe` and friends able to spawn the reviewer — all measured at exit 0 before this change. The invariant is positive, so the gate encodes it positively. The pre-existing `lead-programmer` branch is kept and evaluated first, so its tailored message and behaviour are preserved byte-for-byte and the allowlist is purely additive.
- **This gate site deliberately fails CLOSED**, inverting the liberal-matcher convention that `lib/agent-identity.sh` documents for gate sites (where a miss must fail open). Recorded in the hook's header comment so a later reader does not "correct" it back. The blast radius is bounded: the closed direction applies only when the dispatch target is `reviewer`, and non-reviewer targets are unaffected. Deadlock is unreachable by construction — allowing both main-session forms covers every shipped configuration, and `orchestrator` is a core persona that can never be deselected.
- **The refusal is instructional, not just a denial**, matching the house style set by `human-decision-gate.sh`: it names the likely root cause (an `Agent` call with no `subagent_type`), states that spawning a reviewer to perform a blocked write is a self-authorized bypass, and points at report-and-wait per "Blocked by a gate you do not own".
- **`agents/orchestrator.md`'s escalation step 4 now names the literal `subagent_type: reviewer` parameter**, alongside the defaulting failure mode it prevents and the general rule that review-adjacent work is never dispatched to an untyped or generic agent. The step's existing substance is unchanged (first non-blank line `Unit: <task-id>`, body naming only the standing escalation's DECISION file, never relaying the decision). This is the complementary clarity layer — it keeps the orchestrator from tripping the new gate, rather than being the thing that stops the bypass.

### Added
- `tests/reviewer-route-gate-caller.test.sh`, wired into `tests/validate.sh`: an eight-row caller/exit-code table asserted against the real hook, plus a non-reviewer-target case, preservation of the original `lead-programmer` message, and the new message's instructional content. The first row is proven non-vacuous — `general-purpose` → `reviewer` exits 0 before the fix.
- A **reviewer-dispatch caller allowlist** entry in `CONTEXT.md`, cross-referencing **self-authorized bypass**, the **default-unnamed dispatch rule** (which governs `name:`, not the caller), and **The Writer/Reviewer split**. No ADR: this hardens an existing invariant rather than deciding a new one.

### Notes
- `SendMessage` to an existing reviewer teammate in agent-teams mode remains out of scope by design (a different tool with a different payload shape; neither confirmed occurrence used it), as does extending `dispatch-hygiene.sh` to refuse any untyped `Unit:`-shaped dispatch. Both are recorded as explicit deferrals.
- The `PreToolUse` payload carries no `spawnDepth` or `parentAgentId`; those exist only in the harness's transcript metadata that `scripts/agent-audit.sh` reads post-hoc for finding A3. Prevention needs neither — a nested spawn is fully identified by caller identity alone. Detection already worked; what was missing was prevention.

## [0.31.28] - 2026-08-13

**Security fix: `bin/cli.js --update` now propagates hook scripts and their registrations, so an already-installed standalone project actually receives gates added after it was installed.** `--update` — the zero-token resync path `/antislop:update-antislop` runs — refreshed persona files and protocol documents only. `buildFileSpecs()` listed no hook script at all, and `runUpdate()` touched `hooks` only to *strip* duplicate registrations under `--dedupe-hooks`, so a standalone install was frozen at its scaffold-time gate versions forever: it received neither new gates nor patches to existing ones, while `--update` truthfully reported its persona files current. Measured consequence: in a standalone install missing `human-decision-gate.sh`, `.claude/human-review/<task-id>/DECISION` — the human's exclusive channel for resolving an `ESCALATE-TO-HUMAN` verdict — is writable by any agent identity, defeating the human-in-the-loop escalation feature. Only the *upgrade* path was affected; a fresh scaffold and `--overwrite` always copied the scripts.

### Fixed
- **Hook scripts are now managed files.** `buildHookScriptSpecs()` enumerates every path under `hooks/scripts/**` (including `lib/`) from the packaged directory at runtime rather than from a hardcoded list, so a hook added later propagates without editing a list. They join `runUpdate`'s existing per-file loop as `kind: 'raw'` specs: copied verbatim with the packaged file's mode (a restored gate that isn't executable is a gate that never fires), with no protocol inlining and **no version stamp** — an HTML comment is not shell syntax — so they are tracked by content hash alone. Deliberately kept out of `buildFileSpecs()`, whose other callers treat every spec it returns as a stamped, ADAPT-rendered mirror.
- **An absent hook script is created unconditionally; a diverged one respects the existing contract.** Absence has no user edit to protect. A script that is present, differs from the packaged version, *and* whose recorded `fileHashes` entry differs from its on-disk hash is reported as diverged and exits non-zero until `--accept=<path>` or `--keep=<path>` resolves it — the same contract persona files have had. Because hook scripts carry no stamp, the pre-scan compares their content against the packaged source, which is what lets a plain `--update` (no `--check`) see a stale gate at a matching `pluginVersion`.
- **Registration backfill.** A script that ships but was never registered sits inert, so `--update` merges the packaged `hooks.json` — rewritten to the standalone `${CLAUDE_PROJECT_DIR}/.claude/hooks/scripts` form — into `.claude/settings.json` via the existing `mergeNestedHooksJson`, which matches groups by matcher and dedupes entries within them. It runs before the version-match fast path, so a project already current on persona files still gets it. **Skipped entirely when the marketplace plugin is enabled** (reusing `detectMarketplacePlugin`, never a second detector): merging there would double-register every hook and reproduce the "Ran 2 stop hooks" defect the existing guard was built to prevent. Pinned by an adversarial test asserting the `hooks` key is untouched in that case.
- **A one-time bootstrap note now names the hook-script paths.** On the first `--update` after this change no hook script has a recorded `fileHashes` entry, so the existing backfill adopts each file's on-disk content as its clean baseline — which means a hand-edit predating this version is refreshed without a divergence prompt. Unavoidable (there is no earlier hash to compare against) and the same caveat the CLI already printed for personas, but it is now stated explicitly and lists the affected paths.

### Added
- `tests/cli-hook-propagation.test.js`, wired into `tests/validate.sh`: eight checks over the real CLI process (scaffold into a throwaway cwd with a throwaway `HOME`, so `detectMarketplacePlugin` can't pick up the dev box's own enabled plugin), covering restoration of deleted scripts, whole-directory byte-parity enumerated at runtime, file mode, registration backfill and its no-duplicate property, the marketplace guard, the diverged/`--accept`/`--keep` contract, and the bootstrap note.
- **A mirror-parity check in `tests/validate.sh`**, so the drift can never go silent again: `diff -rq hooks/scripts .claude/hooks/scripts` must exit 0 or the merge gate fails, naming the diverged paths and the one command that fixes them. Deletion of a mirror file was already *technically* caught before this, but only incidentally by `cli-backfill`'s F2 regression cases and only as two paragraphs of fixture-internal `--update` stdout that name neither the mirror nor the missing file — a failure mode that reads as an unrelated broken test. Divergence that F2 structurally cannot see (an orphan file present in the mirror but not in `hooks/scripts/`, which `--update` has no reason to delete) is now caught too.
- `.claude/hooks/scripts/` in this repo is regenerated to parity by the fixed `--update` itself (3 created, 4 stale files updated — `dispatch-hygiene.sh`, `reviewed-path-gate.sh`, `reviewer-route-gate.sh`, `stop-gate.sh`, each predating landed security fixes). Not cosmetic: the two `cli-backfill` F2 regression cases copy this working tree into a fixture, so the fix cannot be green here while the mirror it now manages is stale.

## [0.31.27] - 2026-08-12

### Changed
- **The rephrasing workaround is now scoped to the gate that actually sanctions it (issue #345, Step 2).** Documentation only — no gate's behaviour changes. `templates/persona-protocol.md` and `templates/persona-protocol-slim.md` told an agent blocked while writing a marker to author the document with a placeholder token "so the invoking command text never spells the path", attributing that constraint to a vague *marker-directory gate*. Two gates match that description and they are not interchangeable: `reviewed-path-gate.sh` **grants the reviewer an identity**, so rewording a command only avoids a text match on a path the reviewer is entitled to write, while `human-decision-gate.sh` **grants nobody**, so the same reword is a `self-authorized bypass`. Both protocol templates now name the script explicitly and carry the boundary sentence *never for `human-decision-gate.sh`*, pointing at the sanctioned marker-write template (0.31.26) as the legal alternative, with report-and-wait as the fallback. The same scoping is applied to the workaround comment in `hooks/scripts/lib/benign-command.sh` and to `reviewed-path-gate.sh`'s own deny message, so an agent reading the refusal that recommends the move is told in the same breath where it does not apply.
- **The glossary-avoided synonym `marker-directory gate` is gone from every source and mirror file.** `CONTEXT.md`'s **Gate** entry has always listed it under `_Avoid_` as a vague synonym for a named script; on 2026-08-12 that vagueness was the mechanism of a real incident, where an agent facing `human-decision-gate.sh` read generic advice written for `reviewed-path-gate.sh` and applied it. Both of `reviewed-path-gate.sh`'s copies (source and the shipped standalone one) now name the script in the empty-`file_path` message too. The one remaining occurrence in the repo is `.claude/reviewed/gh309.pass`, an immutable audit record, deliberately left alone.

## [0.31.26] - 2026-08-12

**Behaviour change: `human-decision-gate.sh` now recognises one sanctioned marker-write template, so a review marker whose body quotes the `DECISION` path verbatim is no longer refused.** The gate previously conflated "this command writes something" with "this command writes `DECISION`": any Bash command whose text contained both `human-review` and `DECISION` had to clear `command_is_provably_benign()`, which rejects every write to every target. The protocol *mandates* that a `human:` attestation quote `.claude/human-review/<task-id>/DECISION` verbatim inside a `.claude/reviewed/<task-id>.pass` marker, so writing a correct marker was structurally blocked. On 2026-08-12 a reviewer met that block by splitting the path across shell variables to defeat the substring scan, and then recorded that technique for future sessions — a `self-authorized bypass`, and the direct motivation for this fix.

### Fixed
- **The Bash-shape false positive (issue #345, Step 1).** `is_sanctioned_marker_write()` in `hooks/scripts/human-decision-gate.sh` accepts exactly one shape — `cat > <marker-path> <<'DELIM'`, with `>>` permitted — and is consulted **only after** `command_is_provably_benign()` has already declined, so the change is **strictly additive to the allow set**: nothing allowed before is newly denied. Four properties carry its safety. Only the first physical line is code and it must match the template end-to-end, so no leading command, pipeline, extra redirection or trailing operator rides along. The delimiter must be single-quoted, which is bash's own guarantee that the body is wholly inert — a body may contain `$(...)`, backticks, `>` and `;`, and the `DECISION` path itself, as pure data. The target must be a bare literal `.claude/reviewed/<id>.<suffix>` (`pass`/`fail`/`directed`/`blocked`/`escalated`) whose id charclass excludes `/` and `.`, so no traversal escapes the marker directory. And the **first** line equal to the delimiter must be the **last** line of the command — without which a body could close the heredoc early and have whatever follows execute as a second command.
- **The refusal message is now instructional rather than merely prohibitive.** It prints the sanctioned template literally, states the delimiter/target/terminator rules, keeps the existing `rm -rf .claude/human-review/<task-id>` guidance for discarding a resolved packet, and names splitting the path across shell variables as a `self-authorized bypass` **for this gate** — scoping that workaround to `reviewed-path-gate.sh`, which grants the reviewer an identity, where this gate grants nobody. A blocked agent's next move is now "do what the gate asks", not a judgment call; report-and-wait remains the fallback for anything the template cannot express.
- **The gate's own header no longer claims "Reads stay allowed."** Measured false: the shared lexer fails closed on *any* backslash, including one inside single quotes where it is inert, so a read containing one is denied. Left open deliberately — closing it means modelling backslash escapes in a lexer `reviewed-path-gate.sh` also depends on. The same correction is applied to `docs/plans/2026-08-11-human-decision-channel.md` (Step 1's claim, and R-B's blanket "accepted residual" posture, now withdrawn for the false-positive half only) and to `README.md`'s Known-limitations section.

### Added
- **`tests/human-decision-gate.test.sh` is now behind the merge gate (Constitution P5).** It had **zero** references in `tests/validate.sh` — a security hook's suite outside the merge gate. Now wired in, and extended from 10 cases to 34. The pre-existing cases a–j are kept byte-identical: they are the evidence that the allow-set change is additive. N1–N5 cover the template (both operators, an inert body, and the `.fail`/`.directed` targets); N6–N20 are the invariant, every one of them measured as already-denied *before* the recognizer existed, so they pin behaviour rather than describe it; N21 pins the split-variable residual as deliberately **allowed**, so closing it later is a visible decision rather than an accident; N22/N23 assert the refusal message's content.
- **N6b, found by mutation testing.** The headline P7 attack (early heredoc terminator, second command writes `DECISION`) was denied by the *last-line* rule alone, because its final line is the second command — so it never exercised the early-terminator guard, which was effectively untested. N6b repeats the delimiter at the end so the last line still looks like a terminator; only "the **first** line equal to the delimiter must be the last" rejects it. Deleting that guard flips N6b to allowed, verified by mutation; N6 alone stays green either way.

## [0.31.25] - 2026-08-12

### Fixed
- **Mirror drift on `agents/agent-auditor.md` (issue #340, plan Step 11).** Commit `c6ac6e9` (gh290) edited the source persona file's "benign classes" and "full per-persona model-dispatch distribution" prose but did not regenerate `.claude/agents/agent-auditor.md` or bump the version — a Constitution P3 violation that left `tests/validate.sh` RED via `tests/cli-backfill.test.js`'s F2 regression check. This release's version bump forces `node bin/cli.js --update --check` to re-render the mirror under the new stamp (a same-version `--update` takes the fast "already current" path and would not have re-rendered it). No content decision was made — `agents/agent-auditor.md` itself is unchanged by this entry; only the mirror and `fileHashes` catch up to it.

## [0.31.24] - 2026-08-11

### Added
- **Institutional knowledge for human-in-the-loop and microworld bundles (issue #138, Step 8b).** Scribe documentation for the human-review feature: `CONTEXT.md` glossary entries for `Microworld`, `escalation packet`, `ESCALATE-TO-HUMAN`, `.escalated` marker, `.directed` marker, and `humanReviewMode`, with explicit contrasts (.escalated vs .blocked — reviewer lacked context vs. policy wants human eyes; microworld bundle vs escalation packet — gitignored scratch vs. durable snapshot). Two ADRs authored: `docs/adr/0018-human-in-the-loop-review-on-by-default.md` (on-by-default rationale and accepted costs; why not off-by-default, all, or off) and `docs/adr/0017-microworld-bundles-gitignored.md` (why bundles are working-tree scratch; the user's override of the original recommendation; the survivability gap and how escalation packets close it; accepted limitations R10 and R5). Wiki updated: `.claude/wiki/architecture.md` documents `.escalated` / `.directed` marker state machine and escalation packet lifecycle; `.claude/wiki/conventions.md` documents microworld bundle layout and gitignored-scratch status; `.claude/wiki/changelog.md` records that human review ships **on** at `critical` (the single most likely thing a downstream maintainer will need to look up after an update, per plan spec). **Fix pass (reviewer FAIL remediation):** the first gh138 build (commits `36a1cfb`/`81c197d`) appended near-duplicate glossary entries instead of amending the pre-existing ones in place; this pass merges each pair back into a single canonical entry and corrects several statements that had drifted from the live state (see below).
- **Record correction (post-FAIL fix pass, issue #138).** Commit `81c197d`'s diff to `.claude/persona-config.json` shows `humanReviewMode` flipping `off` → `critical`; that value change was **not** authored by gh138. The orchestrator had already set it to `critical` earlier in the same session while resolving the gh134 escalation (`docs/plans/2026-08-11-human-decision-channel.md` Step 4.7) but left it uncommitted; gh138's own G1 version-bump commit swept up that already-dirty field alongside its own `pluginVersion` bump. gh138 itself only intended to bump `pluginVersion`. `critical` is the correct, desired end-state and is unchanged by this note — only the historical attribution of that commit's diff is being corrected here, not the value itself.
- **ADR renumbered: 0007 → 0018.** The human-in-the-loop-review ADR was originally (mistakenly) written as `docs/adr/0007-human-in-the-loop-review-on-by-default.md`. The `0007` slot is a deliberately preserved hole (unit #260, see `docs/adr/0015-commit-anchored-pass-markers.md`) and must never be backfilled; the file has been renamed to `docs/adr/0018-human-in-the-loop-review-on-by-default.md` (0018 being the next free number, since 0017 was already taken by this same unit's other new ADR).

## [0.31.23] - 2026-08-11

**Behaviour change: an escalation decision now travels as a human-written `DECISION` file, never as a chat message relayed by an agent.** When a unit escalates, the human writes `.claude/human-review/<task-id>/DECISION` in their own terminal — `human-decision-gate.sh` (0.31.20) blocks every agent identity, the reviewer included, from creating it — and the reviewer reads, verifies and **transcribes** it. Telling the orchestrator "approve it" in chat no longer resolves an escalation, and the personas now say so explicitly: *a decision relayed in the dispatch prompt or any chat message is never a substitute for the DECISION file.*

### Added
- **Human-decision routing: the three routes and the `.directed` marker (issue #136, Step 7; amended by `docs/plans/2026-08-11-human-decision-channel.md` Step 3).** `templates/persona-protocol.md` gains a subsection under the existing `## Fourth verdict: escalate-to-human` header — deliberately a `### ` subsection, so no new parity-map entry is needed and `tests/adapter-protocol-parity.test.js` stays green. It specifies: the `DECISION` file's first-line format (`DECISION <task-id> <UTC ISO-8601> route: approve|reject|direct escalation: <timestamp>`, second line `by: <name>`), the **staleness binding** — `escalation:` repeats the standing `.escalated` marker's own first-line timestamp, so a decision left from an earlier escalation of the same unit cannot resolve a later one — the reviewer's four-point verification (file exists, first line parses, task-id matches, timestamp matches) and its **transcribe-never-re-review** duty, and the three terminal routes with their asymmetric cap accounting. Ported in condensed form to `adapters/cursor/rules/persona-protocol.mdc` and `adapters/codex/agents-md-fragment.md`.
- **Cap asymmetry, stated where it is acted on.** *Reject with reason* writes `.fail` with the human's reason verbatim as the defect list and **consumes** a 2-FAIL-cap slot; *fixable a specific way* writes `.claude/reviewed/<task-id>.directed` (first line exactly `DIRECTED <task-id> <UTC ISO-8601 timestamp> fix: <one-line human directive>`, then the prescribed fix verbatim) and **does not consume** one — a human-directed correction, not the writer failing its own attempt, the same logic that spares `INSUFFICIENT-CONTEXT`. The counting rule itself is unchanged (it counts `.fail` records only); `agents/task-master.md` just gains the explicit statement that `.directed` is not a FAIL and must not be read as durable evidence for a model-tag bump. `.directed` keeps having **no** `stop-gate.sh` branch — that omission is load-bearing, since the flags clearing is what lets the directed fix be dispatched, and `tests/stop-gate-escalated.test.sh` case (e) still pins it.
- **Surface, never decide (`agents/orchestrator.md`).** The orchestrator surfaces the marker verbatim plus the packet's `run.sh` command and the `DECISION` command template, re-reading the marker with the ungated Read tool whenever the human returns — possibly in a later session, since the packet is untracked-but-persistent. It **never runs `run.sh`, never pre-digests its result, never writes `DECISION`, and never offers to**; the resolution dispatch names only the unit and relays no decision. On a `.directed` marker it dispatches `lead-programmer` with the directive and routes back for re-review. All new prose uses `(if present)` phrasing for the opt-out `reviewer` persona (G3), so `tests/validate.sh`'s paragraph-scoped conditional-phrasing check stays green.
- `agents/reviewer.md` gains the resolution bullet (verification steps, the three routes, and the mandatory `rm -rf .claude/human-review/<task-id>` that deletes `.escalated` and the packet — including the decision file — in the same action, since no identity may `rm` it by name). `agents/lead-programmer.md` gains the rule that a `.directed` dispatch carries a human's prescribed fix to apply exactly, never to re-plan around. The unattended/CI path is documented as-is: `.escalated` simply stands, turn-end stays blocked, and the only way through is the **existing** `defer:`/`skip:` escape hatch — with `skip:` leaving **both** the marker and the packet standing, the fail-safe direction.

## [0.31.22] - 2026-08-11

**Behaviour change, on by default: critical units will now block turn-end until a human decides.** From this version, a review that would have PASSed is instead escalated to you when the unit meets the heavy-unit trigger — the reviewer writes an escalation marker and turn-end stays blocked until a human resolves it. This applies to **every already-adapted project on its next update**, without you editing anything, because an absent `humanReviewMode` key resolves to `critical`. **Set `"humanReviewMode": "off"` in `.claude/persona-config.json` to restore the previous behaviour** (fully automatic PASSing). This is a deliberate, informed tradeoff chosen over an off-by-default opt-in, to slow down hyperscaling-by-default; it is not an oversight.

### Added
- **`humanReviewMode` config field, defaulting to `critical` (issue #135, Step 6).** `templates/persona-config.schema.json` gains the field (`enum: ["off","critical","all"]`, `default: "critical"`) with a description stating plainly that an absent key resolves to `critical` and that `off` is the explicit opt-out. `bin/cli.js`'s **fresh-install skeleton only** writes `humanReviewMode: 'critical'`; the `existingPersonaConfig` branch is deliberately left untouched, so an already-adapted project never receives the key. That is why the shipped default is encoded as an **absent-key fallback in the consumer** — `agents/reviewer.md` now states that it reads `humanReviewMode` from `.claude/persona-config.json` and that an absent key **and any unrecognised value** both resolve to `critical` (fail toward escalation, never toward silent auto-approval); only `off`, spelled exactly, disables it. Encoding the default in the `--update` backfill instead would have been the single most likely way to ship "on by default" that is silently off for every existing user. Also stated explicitly in `agents/reviewer.md`: in a project that selected no `reviewer` persona the whole escalation path is inert whatever the mode says, since only the reviewer writes the `.escalated` marker — structural, not a gap. Two new cases in `tests/cli-backfill.test.js` pin the pair: a fresh install carries `"humanReviewMode": "critical"`, and an existing config **without** the field is left without it across `--update` (seeded with a stale version stamp so the run genuinely rewrites the config rather than passing on the version-match fast-path; a mutation control inserting a backfill into `runUpdate` flips that case to FAIL, so it binds). No stop-gate change: Step 5's gate is marker-driven and mode-independent by design, so there is no hook-side read to give a fallback. `README.md` documents the three values, the on-by-default posture and its rationale. This repo's own `.claude/persona-config.json` deliberately keeps `"humanReviewMode": "off"` for now — a temporary, documented bootstrap window (`docs/plans/2026-08-11-human-decision-channel.md` Step 4) held open until the human-decision resolution channel lands, so this fix batch's own units cannot escalate into a route that does not yet exist.

## [0.31.21] - 2026-08-11

### Fixed
- **Escalation-laundering hole in `reviewed-path-gate.sh`'s no-reviewer fallback closed (issue #326, Step 2).** Previously, when `agent_type` was empty (main session) and `personaSelection` lacked `reviewer`, the fallback exited 0 unconditionally for any `.claude/reviewed/` write, including one that would resolve a standing `.escalated` marker with zero human artifact — deselecting the reviewer persona was enough to silently discard a pending escalation. The branch now globs `.claude/reviewed/*.escalated` before its `exit 0`; if any marker stands, it blocks (`exit 2`), naming the DECISION channel (`hooks/scripts/human-decision-gate.sh`, issue #325) as the route that resolves an escalation and a human's own terminal as the only other legitimate route. With no `.escalated` marker standing, the fallback is unchanged. New test cases (j)-(n) in `tests/reviewed-path-gate.test.sh`: (j) a Write into the marker dir is blocked with a standing escalation, (k) an `rm` of the marker itself is blocked, (l) the fallback still allows a write when no escalation stands, (m) reads of the marker stay allowed, (n) the reviewer's grant is unaffected. `bash tests/reviewed-path-gate.test.sh` and `bash tests/validate.sh` both pass.

## [0.31.20] - 2026-08-11

### Added
- **`human-decision-gate.sh`: DECISION is agent-unwritable, no grant branch (issue #325, Step 1).** New PreToolUse hook, registered for both the `Write|Edit` and `Bash` matchers in `hooks/hooks.json`, that blocks **every** agent identity — reviewer included, empty/main-session `agent_type` included — from writing `.claude/human-review/<task-id>/DECISION`, the human's own resolution of a pending `ESCALATE-TO-HUMAN` packet. Unlike `reviewed-path-gate.sh`, there is no grant branch and no no-reviewer fallback: no identity may ever write this file. Reads stay allowed. Write/Edit path normalizes `file_path` via `normalize_path()` and blocks iff the basename is exactly `DECISION` under `human-review`; Bash path uses a substring early-exit on `human-review` and `DECISION` both present, then allows only if `command_is_provably_benign()` finds the command read-only or text-only. Every block appends a `decision-gate-denied identity=<sanitized>` line to `.claude/review-audit.log`, reusing `_identity_sanitize()` from `lib/agent-identity.sh`. The gate's header names `rm -rf .claude/human-review/<task-id>` as the sanctioned way to discard a resolved packet — its command text never spells `DECISION`, so it clears the substring early-exit and is never routed through the benign-command check at all; a per-file `rm .../DECISION` is blocked for every identity, including the reviewer, by design. No adapter port, same precedent as `reviewed-path-gate.sh`. New `tests/human-decision-gate.test.sh` covers cases (a)-(j): Write/Edit blocked for reviewer/empty/orchestrator identities, allowed for a non-`DECISION` file in the same directory, blocked through a `../` normalization bypass attempt; Bash `printf > DECISION` blocked for all three identities, `cat DECISION` allowed (reads), a heredoc mentioning both substrings blocked (lexer fails closed), `rm -rf` of the whole packet directory allowed (sanctioned deletion path), and an audit-log assertion that a blocked write logs `decision-gate-denied identity=antislop:reviewer`. Both `tests/human-decision-gate.test.sh` and `tests/reviewed-path-gate.test.sh` pass.
- **Shared benign-command lexer extracted to `hooks/scripts/lib/benign-command.sh` (issue #325, Step 1).** The six lexer functions (`program_allowed`, `command_skeleton`, `mask_inert_redirections`, `segment_allowed`, `command_is_provably_benign`, `normalize_path`) moved verbatim out of `reviewed-path-gate.sh` into the new lib file, sourced the same way `lib/agent-identity.sh` already is, so `human-decision-gate.sh` can reuse the identical implementation rather than a second copy. Mechanical only — `reviewed-path-gate.sh`'s own behavior is unchanged and `tests/reviewed-path-gate.test.sh` passes with zero assertion changes.
- `hooks/scripts/human-decision-gate.sh` and `hooks/scripts/reviewed-path-gate.sh` added to `.claude/persona-config.json`'s `protectedPaths`. README.md's "Known limitations" section gains a paragraph on the new gate's Bash-path obfuscation residual (same framing as the existing `reviewed-path-gate.sh` caveat), noting the narrower blast radius since this gate has no grant branch at all.

## [0.31.19] - 2026-08-11

### Added
- **`.escalated` marker enforcement in the turn-end gate (issue #134, Step 5).** The reviewer-`SubagentStop` branch of `hooks/scripts/stop-gate.sh` now globs `<dot-dir>/reviewed/*.escalated` alongside `*.blocked`, with identical flag-keeping semantics and a **distinct** audit token `verdict=escalated flags-kept`. Without it, Step 4's `ESCALATE-TO-HUMAN` verdict was prose only: nothing stopped turn-end or the next gated dispatch, so the human never got a chance to look. The two globs are evaluated and logged **independently** (two `if`s, not an `if/elif`), so a unit blocked and another escalated in the same reviewer turn both appear — keeping "the reviewer lacked context" and "policy wanted human eyes on critical code" distinguishable in `.claude/review-audit.log` after the fact. `.blocked` behaviour, its token and its ordering are unchanged; the combined check exits 0 once either glob matched. `.directed` (Step 7) is **deliberately** absent from both globs — the flags clearing is exactly what lets the human-directed fix be dispatched, so globbing it would deadlock the route it exists to open; stated in each script's header-comment logic list so a future reader does not "fix" the omission. `hooks/scripts/reviewer-route-gate.sh` needed no change (it keys off `.pending-review.*`, so kept flags block the next dispatch automatically) — asserted by test, not assumed. Hand-ported into `adapters/cursor/hooks/scripts/stop-gate.sh` and `adapters/codex/hooks/scripts/stop-gate.sh` in each port's own style (the codex port reaches `allow()` only after both tokens are logged, so neither is skipped by the loop-guard-resetting early exit). No stop-gate reads `humanReviewMode`: the gate is marker-driven and mode-independent by design. New `tests/stop-gate-escalated.test.sh` (registered in `tests/validate.sh`) executes the real hooks with canned hook-input JSON per constitution P1: (a) an active `.escalated` marker keeps the pending-review flag standing and logs the token, (b) both markers present log both tokens, (c) no markers still clears and logs `cleared-by=reviewer`, (d) with `.escalated` standing an orchestrator→lead-programmer dispatch through the unmodified route gate exits 2, (e) a `.directed` marker **alone** clears the flags, (f) mutation control — with the `.escalated` glob neutralised in a throwaway copy the flag clears again, so (a) binds to the new branch, (g) both adapter ports driven through their own payload shapes. Known limitation carried forward unchanged from `.blocked` (R5): writing `skip: <reason>` into a flag deletes the flag but not the marker, so a stale `*.escalated` keeps flags standing at the next reviewer stop — it fails safe (over-blocks, never under-blocks) and clears when the reviewer resolves the unit; documented in Step 8a, not fixed here.

## [0.31.18] - 2026-08-10

### Added
- **Microworld dashboard documentation in README.md (issue #322, Step D9).** Add "Microworld dashboard" section under "Using AntiSlop" documenting what the dashboard is, how to start it (`node bin/cli.js --dashboard`), that it binds to loopback only (127.0.0.1), requires the printed token, writes nothing, has ephemeral in-page cells lost on refresh, states "each cell runs in a fresh process", documents that cells share no state and the dashboard is never a gate. Document feedback block shape and that `location` is authored by lead-programmer. Extend "Known limitations" with dashboard-specific items: token visibility (accepted tradeoff), bundle verification (working artifacts, not source truth), and line number staleness (mitigated by commit SHA in block). State explicitly that no new `.gitignore` entry is needed for the dashboard since it writes nothing, coordinating with #131. Packaging assertions verified without edits: `bin/dashboard/` ships because `files` in package.json contains `bin`; `validate.sh`'s npm-pack included/excluded lists require no change.

## [0.31.17] - 2026-08-10

### Added
- **Microworld dashboard escalation packets as second read source (issue #321, Step D8).** Dashboard discovery now enumerates `.claude/human-review/*/` as escalation packets with `source: "packet"` and id namespaced as `packet:<task-id>` (distinct from `working:<unit-slug>` working bundles by D2's design). Packets appear in a **separately labelled section** in the left rail ("Working Bundles" and "Escalation Packets" headers) and are never interleaved with working bundles. Each packet's `status` is always `null` even if an audit log entry exists for that unit (packets are snapshots, not live). Dashboard never reads `humanReviewMode` config field or any escalation-decision marker file — escalation packets are discovered and rendered as a pure second read location by filesystem enumeration, inheriting reachability from the escalation-packet directory's siting outside the reviewer-owned marker-directory gate. Packets are fully invocable via `POST /api/invoke` with the same manifest/function/input contract as working bundles; invocation resolves bundle paths to `.claude/human-review/<task-id>/` instead of `microworlds/` based on the `source` field. New test suite `tests/dashboard-packets.test.js` with five test cases: (a) fixture packet appears in discovery with correct source and id namespacing, (b) working bundle and packet for the SAME unit slug both appear with distinct ids (the collision case), (c) packet status is always null even with a real audit-log entry present for that unit (proved by asserting the co-located working bundle DOES pick up the status), (d) packet function invocation works and resolves to packet directory (not microworlds), (e) graceful handling of missing escalation-packet directory. Register test in `tests/validate.sh`. Asserted via grep: zero `humanReviewMode` references in `bin/dashboard/`, zero escalation-marker references, `git status --porcelain` byte-identical before/after packet discovery and invoke cycle. No runtime npm dependencies (G4); no changes to `bin/dashboard/invoke.js` or `bin/dashboard/audit-log.js` required.

## [0.31.16] - 2026-08-10

### Added
- **Fourth verdict `ESCALATE-TO-HUMAN` + durable escalation packet (issue #133, Step 4).** New canonical `## Fourth verdict: escalate-to-human` section in `templates/persona-protocol.md`, sited immediately after `## Third verdict: insufficient-context`, with condensed hand-ports into `adapters/cursor/rules/persona-protocol.mdc` and `adapters/codex/agents-md-fragment.md` and `{probe}` entries in both parity maps (R3). Verdict precedence is stated explicitly — `FAIL` > `INSUFFICIENT-CONTEXT` > `ESCALATE-TO-HUMAN` > `PASS` — because a fourth verdict makes ordering ambiguous: escalation is a **gate on PASS**, never a replacement for FAIL (a real defect is a plain FAIL; an unverifiable criterion is INSUFFICIENT-CONTEXT), so only a unit the reviewer *would have passed* escalates. Trigger: `humanReviewMode` is `all`, or is `critical` (an absent key reads as `critical`) and the unit meets the heavy-unit trigger — referenced **by pointer** to `docs/adr/0004-reviewer-roast-work-dual-model-routing.md` § "Heavy unit trigger" (as amended by ADR-0013) and deliberately **not** restated, so a later amendment cannot leave two copies disagreeing (`grep -c 'impacted files' templates/persona-protocol.md` is 0). Marker `.escalated` under the reviewed-markers directory carries a byte-exact first line (`ESCALATE-TO-HUMAN <task-id> <ts> trigger: <criterion> microworld: <packet path or "none">`) followed by the packet's `run.sh` invocation, `commit: <sha>`, an inputs/expected-outputs line, the would-be verdict and criteria checked, and non-blocking notes. In the **same action** the reviewer snapshots the unit's bundle to `.claude/human-review/<task-id>/` (executable bit on `run.sh` preserved) plus `PACKET.md`, a byte-identical copy of the marker body with the marker authoritative wherever the two differ (R11); a unit with no bundle still gets a packet directory with `PACKET.md` alone and `microworld: none` — escalation is never skipped for want of a bundle. The packet sits outside the reviewed-markers directory on purpose: `hooks/scripts/reviewed-path-gate.sh` blocks execution of any Bash command whose text merely contains that path for every non-reviewer caller, so a packet sited there would be unrunnable by the orchestrator or by a human — stated in the protocol text so a future reader does not "tidy" it there. Untracked, so `git clean -fdx` or a fresh clone destroys a pending escalation unrecoverably (R10) — documented, not fixed. Distinct from `.blocked` (reviewer *lacked context* vs. policy wants *human eyes on critical code*): separate marker files, separate audit-log tokens. `.escalated` never consumes a 2-FAIL-cap slot. Resolution is always the reviewer's, on a later re-dispatch carrying the human's decision, via one of Step 7's three terminal transitions, each deleting `.escalated` and its packet as part of writing the successor. `agents/reviewer.md` gains a matching "On ESCALATE-TO-HUMAN (both modes)" bullet and its verdict list grows from three to four; `templates/protocol-digest.md`'s existing "Review ownership" bullet is amended **in place** (27 lines, pre-change 26 — no new bullet). Consequential to the new canonical section, `bin/cli.js`'s `PROTOCOL_SECTIONS_BY_PERSONA` matrix classifies it in all six full-tier rows, mirroring the Third-verdict classification exactly (included for `orchestrator` and `reviewer`, dropped for the other four) — the matrix is exhaustive by assertion, so a new section cannot land unclassified. No `humanReviewMode` config surface is added here (Step 6); the field is referenced by name in protocol prose only.

## [0.31.15] - 2026-08-10

### Added
- **`.gitignore` reach for microworld bundles and escalation packets (issue #131, Step 3a).** `microworlds/`, `<adapter-root>/human-review/` and `<adapter-root>/microworld-audit.log` are now ignored in four places, not one: this repo's own `.gitignore`, and all three `bin/cli.js` scaffold `appendUnique` lists (`.claude/`, `.cursor/`, `.codex/` — `microworlds/` is project-root and therefore identical across all three; only the two dotted paths carry the adapter prefix). Closing **R9**, `runUpdate` also gains its own idempotent `appendUnique` call for the claude-side lines, sited alongside the existing `migrateGlobalProtocolImport` fixup: previously `runUpdate` called none of the scaffold lists, so a rule added only at scaffold time would never have reached an already-adapted project, which would then have seen bundles and escalation packets as untracked noise in `git status` and plausibly committed them — silently reinstating the "committed bundles" outcome the user explicitly overrode on 2026-07-28. New `tests/cli-backfill.test.js` case drives the `runUpdate` path against a fixture project whose `.gitignore` lacks the rules: asserts each line lands as its own line, asserts every pre-existing line survives unmodified and unreordered (exact-prefix check), and asserts a second `--update` leaves the file byte-identical. Acceptance greps: `git check-ignore -q microworlds/x/run.sh` exits 0, `grep -c '^microworlds/$' .gitignore` is 1, `grep -c 'human-review' .gitignore` is 1, `grep -c "'microworlds/'" bin/cli.js` is exactly 4 (a value of 3 would mean `runUpdate` was skipped). Must land before Step 4, whose escalation-packet criterion `grep -q 'human-review' .gitignore` asserts exactly that ordering.

## [0.31.14] - 2026-08-10

### Added
- **Microworld dashboard feedback primitives (issue #320, Step D7).** Add source excerpt reader `GET /api/source` (bounded, root-confined, anti-traversal proof), context endpoint `GET /api/context` (returns git HEAD sha), free-text per-function/per-cell comment box (ephemeral, browser-tab only), and "Copy feedback" button for exporting a fixed-shape markdown feedback block. New modules: `bin/dashboard/source.js` (read-only excerpt reader, 400 on path traversal, 404 with stated reason on file/line errors, line-count cap e.g. 400 lines), `bin/dashboard/feedback-block.js` (pure formatter taking context object and producing exact markdown shape for LLM parsing). Edit `bin/dashboard/server.js` to add both endpoints with existing token-auth contract (401 with no token). Edit `bin/dashboard/index.html` to add excerpt pane (auto-fetched via `/api/source` if location exists), comment textarea, copy button, and clipboard mechanics: `navigator.clipboard.writeText` primary path with `<textarea>` + `document.execCommand('copy')` fallback (unverifiable browser behavior over plain HTTP, so fallback is required). Feedback block markdown shape: `## Microworld feedback — <unit-slug> / <function label>`, metadata lines (function id, group, location or "location: not declared", git sha, bundle path), `### Comment` section (verbatim), optional `### Last run` section (cells only, never emitted with empty fields). Add comprehensive test suite `tests/dashboard-feedback.test.js` with thirteen acceptance criteria (a)-(m): (a) `/api/context` returns correct git HEAD sha, (b) `/api/source` with valid location yields exact declared line range, (c) PATH-TRAVERSAL proof (relative `../../etc/passwd` and absolute `/etc/passwd` each return 400), (d) nonexistent file and out-of-range lines return 404 with stated reason, (e) endLine beyond cap returns at most capped lines, (f) both endpoints return 401 with no token, (g) formatter reproduces comment with backticks and fenced code block byte-for-byte, (h) function with no location produces "location: not declared", (i) function vs cell: no "### Last run" for function, present for cell, (j)-(m) are mutation-proved validation tests for the fixes applied in the second review. Register test in `tests/validate.sh`. Asserted via grep: `navigator.clipboard` and `execCommand` present in index.html, no write operations in `source.js`, no `handoff` references anywhere under `bin/dashboard/`, `git status --porcelain` byte-identical before/after full annotate-and-copy cycle. No runtime npm dependencies (G4).

### Fixed
- **Step D7 FAIL-verdict fixes (issue #320).** The initial implementation shipped in this release had 6 real defects against a reviewer FAIL: (1) security — `/api/source`'s path-containment check was purely lexical (no `fs.realpathSync`), so a symlink inside the project root pointing outside it was followed and its contents leaked via HTTP 200 (live violation of plan guardrail 6); (2) `endLine < startLine` silently returned HTTP 200 with an empty result instead of a stated-reason 404 (plan explicitly forbids "a silent empty one"), reachable from the shipped client's default endLine=100; (3) only one function-scoped comment box existed (hardcoded singleton id); the plan required "per function AND per cell" with per-instance ids, and the rule "`### Last run` appears only when copying from a cell" was inverted; (4) `feedback-block.js` (the issue's named pure formatter) was dead code — `index.html` re-implemented the markdown shape inline instead, and the two implementations had already diverged; (5) no truncation marker was emitted for a truncated cell result, contradicting the plan's fixed block shape; (6) CHANGELOG/commit message falsely claimed a working per-cell comment box. Per haiku-escalates-on-first-FAIL policy, re-dispatched on sonnet (commit `26a0191`). Fix pass: real `fs.realpathSync.native` containment check for (1); stated-reason 404 for (2); genuine per-cell comment boxes with per-instance ids for (3), with corrected `### Last run` scoping (cell-copy only); server-side injection of `feedback-block.js`'s real source into the served page for (4) (one implementation, not two); explicit `*(output truncated)*` marker for (5); (6) became true once (3) was genuinely fixed. Added test cases (j)-(m), each mutation-tested (revert → red with the original symptom → restore → green). Second review PASSed on commit `26a0191` (mandatory opus tier due to prior FAIL), independently re-verifying all 6 fixes including a live 3-cell drive confirming the "THAT cell, not the last cell" per-cell isolation property. FAIL-cap: 1-of-2, resolved.

## [0.31.13] - 2026-08-10

### Added
- **Microworld dashboard notebook feature (issue #319, Step D6).** Add client-side in-memory notebook to track execution history of `POST /api/invoke` invocations as cells, each storing `{ cellId, functionId, inputs, startedAt, result }`. Cells are appended on each invocation (re-running never overwrites). Each cell renders with three controls: edit-and-re-run (prefills input form from cell's recorded inputs without needing to re-fetch manifest), collapse/expand (inline), and remove. Cell state persists in-memory while switching tabs away and back but is lost on page refresh (guardrail 5, by design — no localStorage/sessionStorage/indexedDB). Add required UI text warning "each cell runs in a fresh process" to clarify that cell executions are independent (Cell 2 cannot see variables from Cell 1). Add comprehensive test suite `tests/dashboard-notebook.test.js` with five cases: (a) fresh-process proof via PID (two invocations get different PIDs), (b) no-shared-state proof via counter (value always same, never increases across cells), (c) route table unchanged from prior steps (no new server endpoints added), (d) GET / still returns 200 and references /api/invoke, (e) real client-side test driving the actual inline `<script type="module">` via `vm.createContext` against a stub DOM, asserting fetch called with /api/invoke and correct body, cell appended per invoke, second invoke appends SECOND cell (not overwrite), post-invoke listener rewiring, and collapse toggle works both directions. Server implementation is zero-diff: no edits to `bin/dashboard/server.js`, `discover.js`, `audit-log.js`, or `invoke.js` — notebook feature is pure client-side. Register test in `tests/validate.sh`. No runtime npm dependencies (G4).

### Fixed
- **Step D6 FAIL-verdict fixes (issue #319).** The initial implementation shipped in this release had 4 real defects against a reviewer FAIL: (1) temporal-dead-zone `ReferenceError` on every "Run" click — duplicate `const inputs = {}` declaration after its own use inside `invokeFunction()` meant the invoke call was NEVER made and no cell was ever created (total regression of D4/D5 feature); (2) collapse/expand was dead (`isCollapsed` ternary evaluated to `false` for all inputs); (3) cells had no event listeners wired (missing `attachCellEventListeners()` call after re-render); (4) test suite exercised zero client-side JS (`vm` imported but never used), which is exactly why defects 1-3 passed the original acceptance criteria. Per haiku-escalates-on-first-FAIL policy, re-dispatched on sonnet. Fix commit `1b331b7`: collapsed the duplicate input-collection into a single pass reused by the invoke call (removing the shadowing declaration entirely); fixed collapse boolean to `cell.collapsed === true`; added missing `attachCellEventListeners()` call after `invokeFunction()`'s re-render; added real client-side test (e) using the same `vm.createContext` pattern already proven in `tests/dashboard-client.test.js`. All three code fixes individually mutation-tested (reverting each one, one at a time, turns test (e) red) by both the fix-pass lead-programmer and, independently, the second reviewer in its own throwaway worktree. Second review PASSed. FAIL-cap: 1-of-2, resolved on first fix attempt.

## [0.31.12] - 2026-08-10

### Added
- **Microworld dashboard browser client (issue #318, Step D5).** Add `bin/dashboard/index.html` as a static HTML file with inline JavaScript (no framework, no CDN, no build step) that provides a full browser UI for the microworld dashboard. Features left-rail bundle list with live status indicators (pass/fail/timeout/unknown), nested tabs for function groups and individual functions, dynamic input form generation supporting text/number/json/file input types with defaults and descriptions, and an output pane displaying invocation results with banners for timeout and truncation states. Empty state messaging explains what microworld bundles are when no bundles exist. Token-based authentication enforced via `X-Antislop-Token` header or `?t=` query parameter (same contract as existing `/api/bundles` and `/api/invoke`). Add comprehensive test suite `tests/dashboard-client.test.js` with four test cases: (a) valid token returns 200 with text/html, (b) HTML contains required `/api/bundles` and `/api/invoke` references, (c) no external script src attributes pointing outside origin, (d) requests without token return 401. Register test in `tests/validate.sh`. No runtime npm dependencies (G4).

### Fixed
- **Step D5 FAIL-verdict fixes (issue #318).** The initial `bin/dashboard/index.html` shipped in this release had 8 defects against a reviewer FAIL: the group tab tier was unwired (functions rendered flat, no nested tabs); the left rail never polled `/api/bundles` and so was not live; a function with no declared `inputs[]` had no Invoke button; `default` prefill JSON-quoted string/file values and dropped falsy defaults (`0`/`false`/`""`); the exit code was always shown in error-red styling regardless of value; a fetch/auth failure was indistinguishable from a genuinely empty bundle list; and the empty state didn't name what a microworld bundle is. Also hardened `escapeHtml` to escape `"` and `'` (previously only `& < >`), applied to the `data-*` attribute interpolations for bundle and function ids. Add `tests/dashboard-client.test.js` cases (e) and (f), executing the client's rendering logic against a stub DOM to prove group-tab and default-prefill behavior directly, closing the test-coverage gap the reviewer flagged as why these defects survived a green suite.

## [0.31.11] - 2026-08-10

### Added
- **Function invocation endpoint `POST /api/invoke` with injection-proof guardrails (issue #317, Step D4).** Add `bin/dashboard/invoke.js` exporting an async `invoke()` function that spawns a function entry via `child_process.spawn` with argv array and NO shell, writes human-supplied inputs as one JSON object on stdin (never on command line), kills on timeout via manifest `timeoutSeconds` (default 60), caps stdout/stderr at 1 MiB each, and returns `{ ok, exitCode, stdout, stderr, durationMs, timedOut, truncated }`. Concurrent invocations are independent. Edit `bin/dashboard/server.js` to add `POST /api/invoke` route with same token-auth contract as GET routes; validate `id` and `functionId` against discovered bundles, return 400 for unknown/disabled functions (no spawn on error), return 200 with result for all completion states (including non-zero exit). Add comprehensive test suite `tests/dashboard-invoke.test.js` with mutation-proof injection case (shell metacharacters delivered verbatim, never executed), timeout kill proof (pid check post-kill), 1 MiB truncation proof, concurrent invocation proof, auth 401 proof, and unknown-id 400 proof. Register test in `tests/validate.sh`. Asserted structurally and behaviourally: no `shell: true`, no `execSync`, no bare `exec()`. No disk writes during invocation (git status byte-identical before/after). No runtime npm dependencies (G1, G4).

## [0.31.10] - 2026-08-10

### Added
- **Live dashboard status by tailing audit log with cross-language contract test (issue #316, Step D3).** Add `bin/dashboard/audit-log.js`, a Node.js module that tails and parses `.claude/microworld-audit.log` emitted by `hooks/scripts/microworld-rerun.sh`, returning a map of most-recent status per unit. Absent or unreadable log yields empty map, never an error. Modify `bin/dashboard/discover.js` to load audit status and attach it to each bundle as a `status` field, and add `fs.watch` on `microworlds/` directory for live bundle discovery. Modify `bin/dashboard/server.js` to add `GET /api/status` endpoint (same auth contract as `/api/bundles`). Add cross-language contract test `tests/microworld-audit-contract.test.js`: executes the REAL hook against a fixture bundle whose check fails, reads the REAL audit line, parses it with the REAL parser, asserts correctness of `{unit, result, file}`, and includes mutation proof (changing the hook's emitted separator makes the test fail). Extend `tests/dashboard-server.test.js` with new cases (g) fixture audit log with 2+ lines per unit reports most recent, (h) no audit log → all bundles report `status:null`, (i) appending a line to the log is reflected in subsequent request without restart, (j) creating a new bundle directory is reflected without restart. Status liveness is provided by `discover()` re-reading the filesystem on every HTTP request, not by `fs.watch` event processing. Register new contract test in `tests/validate.sh`. Update header comment in `hooks/scripts/microworld-rerun.sh` stating that the audit line format is a consumed interface with the Node parser (`bin/dashboard/audit-log.js`) and naming the contract test (`tests/microworld-audit-contract.test.js`). No runtime npm dependencies; no logic changes to the hook itself (G1, G4, G5).

## [0.31.9] - 2026-08-10

### Added
- **Reactive microworld rerun hook (issue #132, Step 3b).** Add `hooks/scripts/microworld-rerun.sh`, a `PostToolUse(Edit|Write)` hook registered on the existing `Edit|Write` matcher after `graph-update.sh` and `lint-on-edit.sh`, so microworld breakage surfaces on the fly instead of only at review. It no-ops silently when the project has no `microworlds/` directory or when the edited path matches no bundle's `watch` globs, and otherwise re-runs each matching bundle's `run.sh` under its manifest `timeoutSeconds` (default 60), appending `<ts> unit=<slug> result=pass|fail|timeout file=<path>` to `.claude/microworld-audit.log`. It is a **reporter, not a gate**: exit 2 (stderr surfaced to the model) only when a matched bundle genuinely failed or timed out, while every infrastructure problem — absent `jq`, malformed `manifest.json`, missing `run.sh` — is logged and exits 0. The edited path is passed to `run.sh` as a positional parameter, never string-interpolated into an `eval`. Hand-adapted mirrors ship as `adapters/cursor/hooks/scripts/microworld-rerun.sh` (top-level `.file_path` off `afterFileEdit`, `.cursor/` audit log) and `adapters/codex/hooks/scripts/microworld-rerun.sh` (`.cwd`, sibling `tool_input` keys plus the `apply_patch` header fallback, `.codex/` audit log), both registered in their own hook manifests. Add `tests/microworld-rerun.test.sh`, which executes the hooks with canned hook-input JSON and carries the executable relocation proof — a bundle copied outside `microworlds/` exits with the same status as the original — that the escalation packet depends on. Register the test in `tests/validate.sh`.

## [0.31.8] - 2026-08-10

### Added
- **Microworld dashboard shell: CLI flag, HTTP server, discovery, token, empty state (issue #315, Step D2).** Add `--dashboard` and `--dashboard-port=<n>` CLI flags to `bin/cli.js` that start an HTTP server binding `127.0.0.1` only, printing the full URL with per-launch token on startup. Introduce `bin/dashboard/discover.js` to enumerate `microworlds/*/manifest.json`, reading `unit`, `description`, and `functions[]` from each; malformed JSON, missing manifests, missing/non-executable entries are marked `disabled: true` with a reason string (fail-soft always). Introduce `bin/dashboard/server.js` with routes `GET /` (placeholder HTML), `GET /api/bundles` (bundle list with auth); every request requires `?t=<token>` or `X-Antislop-Token` header (missing/wrong → `401`). Introduce `bin/dashboard/index.html` as a minimal placeholder showing an empty-state message when no bundles exist. Add comprehensive test suite `tests/dashboard-server.test.js` covering bundle discovery, authentication, error handling, concurrent servers, and feature graceful degradation. Register test in `tests/validate.sh`. No runtime npm dependencies (G4).

## [0.31.7] - 2026-08-10

### Fixed
- **Extend Microworld bundles section reach to spec-master and task-master (issue #314 advisory followup).** Move the canonical `Microworld bundles (format and the check contract)` section from the `drop` arrays to the `include` arrays for both `spec-master` and `task-master` personas in `bin/cli.js` — ensuring the section's normative "never an acceptance criterion" sentinel reaches the two personas that actually author acceptance criteria. Regenerate all three affected persona files (`.claude/agents/spec-master.md`, `.claude/agents/task-master.md`, `.claude/agents/reviewer.md`) via `--update`.
- **Remove garbled duplication in reviewer.md.** Remove redundant duplicate clause "never an acceptance criterion and **never an acceptance criterion**" in `agents/reviewer.md` so it reads once as intended.

## [0.31.6] - 2026-08-10

### Added
- **Microworld bundle format v2: canonical protocol section for `functions[]`, `location`, and terminology (issue #314, Step D1).** Add new canonical section `## Microworld bundles (format and the check contract)` to `templates/persona-protocol.md` defining the microworld bundle format (`manifest.json` with `functions[]`, the `entry` execution contract, the `location` field, `run.sh` check contract, storage rules, and authoring policy). Hand-port condensed equivalents to both `adapters/cursor/rules/persona-protocol.mdc` and `adapters/codex/agents-md-fragment.md` in their own established styles. Add required parity-map entries to both `codexMap` and `cursorMap` in `tests/adapter-protocol-parity.test.js`. Update `agents/lead-programmer.md` with authoring policy for `functions[]` on heavy units (referencing ADR-0004 trigger as amended by ADR-0013, not restating thresholds). Update `agents/reviewer.md` with microworld-specific verification guidance (filesystem check only, never execute entries, dashboard never an acceptance criterion, containing the sentinel phrase twice as required).

## [0.31.5] - 2026-08-10

### Fixed
- **Orchestration dispatch identity hardening (issues #306–#312).** A named `Agent` dispatch for a `reviewer` unit (specifying `name:` to enable mid-flight `SendMessage`) silently changes the agent's `agent_type` field to that name instead of the persona type, defeating privilege isolation — `reviewer-route-gate.sh` now refuses such a dispatch at spawn time (gh306), with centralized audit-log visibility added for all privilege denials (gh307); both are real code changes, shipped in `hooks/scripts/reviewer-route-gate.sh` and `hooks/scripts/stop-gate.sh`, with adapter port mirrors (gh308 corrects dispatch-naming prose). `reviewed-path-gate.sh` audit hardening for privilege denials also ships in the main location; its adapter equivalent is `protected-paths.sh`. `Write` and `Edit` tools granted to a persona — whether via frontmatter `tools:` or the `memory:` auto-grant path — can still be rejected at call time when dispatched as a named/teammate-style subagent due to a harness limitation; no repo-side code fix exists for this, so it is mitigated via shared protocol documentation of the Bash-heredoc fallback (gh309, guidance-only). A named dispatch's turn-completion does not auto-notify the dispatcher; orchestration-aware guidance now defaults to unnamed `Agent` dispatch, naming only when genuine mid-flight addressability is needed (gh310, guidance-only). A bare-name `SendMessage` to `reviewer` can misroute to a stale session from an unrelated unit (risking the gh-304 dual-marker conflict); orchestration-aware guidance now requires a fresh `Agent` dispatch (never message-resume) for a different unit, and checking the active roster before reusing a name (gh311, guidance-only). `CONTEXT.md`'s Agent-identity glossary was amended to reflect this hardening (gh312). All of the above are grounded in ADR-0016 (dispatch identity and privilege isolation); gh306 and gh307 ship enforcement code, while gh309–gh311 are prose-only protocol guidance.


## [0.31.4] - 2026-08-09

### Added
- **Mutation-proved structural test for `skills/ubiquitous-language/SKILL.md` (issue #305, rewritten Step 4).** `tests/ubiquitous-language.test.js` asserts, against the real SKILL.md, that both mode headings are present, the no-glossary degradation text names `CONTEXT.md` and `scribe` in the same paragraph, the three lenses' descriptions are mutually distinguishing, and the two modes' anchor forms are mutually distinguishing. Since the skill is pure prose with no programmatic entry point, non-vacuity is proven by running the test against a mutated in-memory copy (`UL_TEST_MUTATE=1`) with the degradation paragraph and the three lenses' language collapsed to identical boilerplate — the real file passes, the mutated copy fails. Registered in `tests/validate.sh`. The lens's semantic correctness remains untested by design (P2).

## [0.31.3] - 2026-08-10

### Changed
- **Wire `spec-master`'s consumption of ubiquitous-language skill (issue #304).** Amend `agents/spec-master.md` to check the raw request during grill-before-planning and the draft plan during Self-check in prose mode against `CONTEXT.md` glossary, grounding category 8 (Terminology consistency) in actual glossary definitions. Findings are advisory-only and never block progression. Read glossary once per session and reuse across both check points.

## [0.31.2] - 2026-08-09

### Changed
- **Normalize `CONTEXT.md` to canonical `CONTEXT-FORMAT.md` shape (issue #303).** Convert flat `- **Term** — definition` list to structured format: `## Language` heading, `**Term**:` entries with definition on next line, and `_Avoid_:` synonym lines for near-synonym pairs. Preserves all 32 existing definitions verbatim. Adds `_Avoid_: clear-watermark` to `review-join stamp` entry (the retired predecessor mechanism). Scribe-owned unit; complements issue #302 (ubiquitous-language skill) and prepares glossary for issue #138 (Microworlds Step 8).


## [0.31.1] - 2026-08-09

### Added
- **New optional `ubiquitous-language` skill: detect terminology drift
  against a canonical glossary (issue #302).** Dual-mode skill with shared
  drift core (three lenses: term redefinition, new synonym, undeclared domain
  term) and two input adapters — diff mode for `reviewer` (file:line anchors,
  preserved from issue #129) and prose mode for `spec-master` (quoted-span
  anchors, new). Advisory-only; never gates. Amends `reviewer.md` verdict
  bullet to support plural advisory sections with fixed order (roast-work
  first, then ubiquitous-language).

All notable changes to the antislop plugin (formerly seb-personas) are
recorded here. Dates are ISO (YYYY-MM-DD).

## [0.31.0] - 2026-08-09

### Fixed
- **`agent-auditor`'s `--format-probe` now genuinely distinguishes its
  states (issue #297, F3).** R1, this feature's own most-dangerous-failure-
  mode mitigation, requires that "'no anomalies' and 'could not read' must
  never render alike" — the shipped probe collapsed four distinct operator
  conditions (readable-but-no-dispatches, empty root, missing root, and
  genuinely malformed records) into one `FORMAT-UNRECOGNIZED` output, and
  additionally raised a false alarm on the normal empty/no-dispatch case.
  The probe now reports five states: `FORMAT-OK`,
  `FORMAT-OK-NO-DISPATCHES`, `FORMAT-EMPTY`, `FORMAT-NO-STORE`, and
  `FORMAT-UNRECOGNIZED`. `--all` is now loud (prints a `FORMAT-UNRECOGNIZED`
  banner) on a malformed store, while the empty-store render stays exactly
  `no data for window` and exit codes stay 0 in every mode, matching the
  persona's non-gating contract. The persona doc now states the probe runs
  first and that `FORMAT-UNRECOGNIZED` means the report must not be
  presented as "no anomalies" — closing both halves of a prior FAIL
  record's non-blocking note that had raised and mis-cleared this exact
  class.

## [0.30.0] - 2026-08-09

### Added
- **New optional `agent-auditor` persona: read-only observability over agent
  activity and dispatch history.** Runs `scripts/agent-audit.sh` against the
  transcript store and reports six anomaly checks — undeclared tool use (A1),
  unregistered agent type (A2), nested spawn (A3), gated dispatch without a
  later reviewer dispatch in the same session (A4), missing terminal status
  line (A5), and an orphan PASS marker with no reviewer dispatch in the
  window (A6) — plus two informational summaries: model distribution
  (dispatched vs. declared, I1) and skill-invocation inventory grouped by
  persona (I2). It never gates, blocks, fixes, or re-dispatches anything; a
  finding is an observation for a human, not a verdict. Selected per-project
  like the other optional personas; the orchestrator routes to it when
  present, distinct from `milestone-auditor` (audits the plan) and `reviewer`
  (issues a verdict on code).

## [0.29.0] - 2026-08-08

### Removed
- **`gh api` is no longer on `reviewed-path-gate.sh`'s Bash write-intent
  allowlist, so it is blocked for non-reviewer personas** in any command whose
  text spells the marker directory (issue #272). `gh api` is a general-purpose
  authenticated HTTP client whose method is implicit (POST as soon as any
  `-f`/`-F` flag is present) and which reaches GraphQL mutations naming no REST
  route, so no scan of the command's text can bound what it writes — the same
  denylist-fails-open reasoning already recorded for `git` and `rg` (0.17.0).
  The `gh` arm now admits `issue`/`pr`/`search` only. **Workarounds**: `cat` to
  read a marker file, and `gh issue`/`gh pr` comments to discuss one. This is
  an intentional reduction in delivered function, which is why it is a minor
  bump rather than a patch, mirroring #186's 0.16.x -> 0.17.0 precedent for the
  same kind of allowlist narrowing.
- **`rg`'s flag-inventory audit is moot, not merely skipped.** #186 (0.17.0)
  already removed `rg` from the allowlist outright, so there is no `rg` entry
  left to guard and no flag inventory to complete — a repeat audit would find
  nothing to diff. Recorded here so this conclusion does not have to be
  re-derived by a future audit.

## [0.28.0] - 2026-08-07

### Changed
- **Per-unit review-join stamp replaces the global clear-watermark (issue #226).** When multiple reviewers run concurrently, the check coupling a reviewer's stop to a marker-write now asks the right question — "did *this dispatched unit* get a verdict?" — instead of the wrong one ("has *any* marker been written since *anyone's* last clear?"). Each reviewer dispatch now opens with `Unit: <task-id>` as its literal first non-blank line; `reviewer-route-gate.sh` reads that line to stamp a per-unit join at `.claude/.review-join.<unit-id>`, and `stop-gate.sh` consumes it when that unit's verdict marker is found. This closes the liveness failure (concurrent-reviewer deadlock) completely and the under-inclusive failure (unit A's marker satisfying unit B's check) substantially.
- **Bare zero-byte markers no longer satisfy the format check (issue #226).** The check is now unified with `task-gate.sh`'s `marker_valid()`, which rejects existence-only markers and requires a prefix match on the first line. A marker written by `touch` with no content will not be accepted.

## [0.27.0] - 2026-08-07

### Added
- **Marker format v3 (commit-anchored PASS markers).** The reviewer now verifies that the reviewed state is actually committed before writing a PASS marker. This is the marker format v3 delta over v2: a `commit: <sha|none>` field is inserted into the marker's first line, between the timestamp and `criteria:` (`PASS <task-id> <UTC ISO-8601 timestamp> commit: <sha|none> criteria: <acceptance-criteria command(s) run>`), so the `dispatch-hygiene.sh` H3 validator can decline to fire when a marker's attested commit is unreachable from `HEAD` — i.e. the marker's own work has since vanished from history. This is additive, not a breaking format change: `task-gate.sh`'s `marker_valid()` checks only line 1's `PASS <task-id> ` prefix and non-emptiness, so v2 markers remain valid and are never retroactively rejected.

## [0.26.0] - 2026-08-07

### Changed
- **Efficiency audit remediation, Milestone 3 (F9, F11; F10 assessed and
  rejected).** Two findings from the efficiency audit remediated, one
  finding assessed and rejected:
  - **F9 — resume the same reviewer on `INSUFFICIENT-CONTEXT`:** After
    fetching the named missing constraint, the orchestrator now resumes the
    same reviewer session by name via `SendMessage`, quoting the constraint,
    instead of spawning a fresh reviewer dispatch. Unchanged: this does not
    count against the 2-FAIL cap, does not re-dispatch lead-programmer, and
    the standing pending-review flag stays in place.
  - **F10 — milestone-audit gate: assessed and rejected, not reversed.** The
    milestone-audit gate remains unconditional and mandatory; "a clean
    checkpoint is not a reason to skip the audit" is unchanged. F10's saving
    is partly captured by F1 (unit #230), which drops a clean, FAIL-free,
    all-mechanical milestone's audit from `fable` to `sonnet` — but only for
    milestones **under 8 units**. A clean milestone of **8 or more units**
    still audits on `fable` (3 of this repo's 12 milestones, 25 %). That
    partial saving was the narrower of two supports for the rejection; the
    load-bearing one is that the principle is deliberate and reasoned. The
    audit itself was never made optional.
  - **F11 — reuse a forwarded blast-radius answer instead of re-deriving
    it:** When a dispatch packet already contains a `## Pre-resolved
    context` blast-radius / structural answer, personas now verify the
    specific doubted claim via `explorer` rather than re-deriving from
    scratch. Applies to lead-programmer, spec-master, and milestone-auditor
    only — the reviewer is explicitly exempt and always re-derives blast
    radius independently.

## [0.25.0] - 2026-08-06

### Changed
- **Efficiency audit remediation, Milestone 2 (F6, F7).** Two findings from the
  efficiency audit remediated:
  - **F6 — spec-master's ceremony becomes conditional on measured ambiguity:**
    Three ceremony elements become conditional: the dated `Q … → A …`
    clarification lines, now required only for categories scored Partial or
    Missing (previously required for every category); the itemized `CHKn`
    self-check, required only when the plan has ≥3 steps or any category
    scored Partial/Missing (a 3-item floor still applies below that
    threshold); and `to-spec` tracker publication, opt-in below the
    multi-milestone / ≥3-unit threshold. Grilling/interrogation itself is
    unchanged and remains unconditional for any non-trivial task. Stays
    mandatory unconditionally: machine-checkable acceptance criteria per
    step, the finalized spec / `docs/plans/` document as the canonical
    artifact, the 9-line taxonomy scorecard, Open Questions (never resolved
    silently), and the Constitution check.
  - **F7 — ≤2-unit fast path: spec-master emits dispatch contracts directly:**
    For specs that task-master would slice into ≤2 units, spec-master now emits
    the nine-element dispatch contract directly without running `to-tickets` or
    filing tracker issues; retrieval points at the `docs/plans/` path. Resolves
    an ADR-0003 collision discovered during exploration. task-master remains
    mandatory for: specs resolving to ≥3 units, any debug-spec re-derivation,
    and any `## Convergence follow-ups` slice.

## [0.24.0] - 2026-08-06

### Changed
- **Skills library remediation (spec #245, units #246–#255, completed 2026-08-07).** Comprehensive reachability fix: skills marked with `disable-model-invocation` are now unreachable to agents in all modes (previously only in agent-teams mode). Skill rewiring: `implement` skill deleted; `handoff`, `improve-codebase-architecture`, `to-spec`, and `to-tickets` un-flagged for availability; `grill-me` superseded by `grilling` in persona frontmatter definitions; `domain-modeling` wired into `scribe`; all persona-declared skills verified live post-cache-refresh (not just by file-content grep, per unit #255's acceptance test). The `fm-noflag` declared-deviation class this un-flagging introduced is recorded architecturally in `docs/adr/0012-vendored-skill-declared-deviations.md` (unit `245-CF1`, 2026-08-07).

## [0.23.0] - 2026-08-06

### Changed
- **Efficiency audit remediation, Milestone 1 (F1, F2, F4, F5, F8).** Five
  distinct cost drivers in the persona system and orchestrator prose were
  identified and remediated:
  - **F1 — fable's inverted cost-benefit in spec-master:** The most expensive
    model tier was routed to the easiest spec work (already-enumerated scope,
    existing seams, no interrogation needed). Rerouted `spec-master` to
    `opus` or `sonnet` only. `milestone-auditor` was amended to route fable
    to size-measured bulk-context work (≥8 units) rather than the previous
    inverted condition.
  - **F2 — removing the fable roast-work advisory pass:** The pass duplicated
    the reviewer's own inline `roast-work` (same rubric, same diff), but was
    gated on triggers that fired on 2-line diffs (no size floor). Decision:
    removed the pass outright, accepting a capability reduction against
    ADR-0004 in exchange for simplicity. This removes the reviewer's
    advisory fable pass — see R-I decision below.
  - **F4 — expire implementer-side `.fail` ratchets on PASS:** A `.fail`
    record permanently disqualified a unit from cheaper tiers; now expires
    once a `.pass` marker for that unit exists and postdates the `.fail`.
    The reviewer gate (`.fail` disqualifier) remains permanent, preserving
    ADR-0006 and ADR-0009 safety invariants.
  - **F5 — scribe double-dispatch:** The scribe was called twice per unit
    (once blocking from lead-programmer, once from orchestrator post-landing)
    with overlapping payloads. Consolidated to a single post-landing dispatch.
  - **F8 — persona-protocol.md prose compression:** The "Per-unit model
    routing" section consumed 36 % of orchestrator.md and was reproduced
    across six personas. Compressed via Steps 1, 4, 5 (fable removal, ratchet
    expiry, scribe consolidation); further prose cleanups in subsequent
    releases.

  **R-I decision (F2 consequence): Steps 1 + 2 remove `fable` from
  `spec-master`'s dispatch and from the reviewer's advisory `roast-work`
  pass — they do not retire `fable` outright.** `milestone-auditor`'s
  **tier-2** fable dispatch survives: it is a live dispatch path on a ≥8-unit
  judgment-signal-free milestone (see `agents/orchestrator.md` § Dispatch-
  model routing for spec-master and milestone-auditor). The standing
  exclusion guard in `agents/orchestrator.md` (§ task-master model routing)
  is a non-dispatch guard, deliberately retained to prevent accidental
  re-introduction into `task-master`. This is a deliberate cost reduction,
  not an oversight. ADR-0004 § Decision Tension 2 (fable's bulk-context
  critique on large surfaces) is explicitly superseded by the review-centric
  approach; ADR-0004's Tension 1 (roast-work as advisory, never gating)
  survives unchanged.

### Internal
- Milestone 1 release (version bump + mirror regeneration + CHANGELOG).

## [0.22.0] - 2026-08-02

### Changed
- **`reviewer` stop can now be blocked by a missing or malformed PASS marker,
  enforcing that a completed unit awaits independent verification before any
  downstream gated dispatch resumes.** Prior versions allowed a reviewer to
  end its turn even if the marker it should have written was invalid or
  missing; in this release, an invalid marker (empty or malformed) blocks
  `reviewer`'s own stop until the marker is fixed. In default (subagent-
  orchestrator) mode this is a mechanical stop-gate block; in agent-teams
  mode, it gates the `TaskCompleted` hook. Issue #221.
- **`scribe` now mutates tracker state, closing finished-review issues as
  part of its institutional-knowledge duties.** Prior versions logged
  review closures to the audit trail but never issued the close command;
  `scribe` now writes the `gh issue close` command to close issues that have
  reached their end state, making the workflow visible and synchronized
  across Claude Code (the `.claude/review-audit.log` and `.claude/wip-audit.log`
  local records) and the GitHub issue tracker. Issue #223.

### Fixed
- **`dispatch-hygiene.sh`'s `.dispatch-override` escape hatch no longer fails
  a legitimate double-fire of the same dispatch.** A bounded 10-second replay
  window now honors both runs of a sequential or parallel double-fire (same
  dispatch key, matched via a content hash of the prompt) instead of only
  the first, writing an atomic `.dispatch-override.consumed` stamp and
  logging the replayed run as `override-replay=` (distinct from `override=`)
  for audit traceability. Issue #166 Finding 2.

### Internal
- Adapter port alignment for Cursor and Codex #222.

## [0.21.0] - 2026-08-01

### Changed
- **`lead-programmer` now defaults to `haiku`, and `task-master` can no longer
  pre-emptively tag a unit above it — tagging is reactive-only, so a
  large-surface, structural, or security-sensitive unit still starts on
  `haiku` and only escalates after a measured signal (e.g. a FAIL) calls for
  it.** Every already-adapted downstream
  project inherits this default on its next `--update`.
- **A new blocking `H4` dispatch-contract check in `dispatch-hygiene.sh`, on
  by default, refuses any gated dispatch missing a required contract
  section.** Escape hatches: `.claude/.dispatch-override`,
  `dispatchHygiene.mode: warn|off`, or the new
  `dispatchHygiene.requireContract: false`. Every already-adapted downstream
  project inherits this gate on its next `--update`.

## [0.20.0] - 2026-08-01

### Changed
- **`reviewer-tier.sh` now fails closed on an unresolvable marker directory
  and treats `agents/*.md` / `.claude/agents/*.md` as sensitive, so some
  units that previously measured `sonnet` will now measure `opus`.** Three
  fail-open gaps closed together, all the same failure mode (a measurement
  the script could not make was treated as "safe" rather than
  "unmeasurable"): `diff.relative=true` could drop a sensitive file from the
  `numstat` output entirely rather than merely mis-anchor its path, silently
  shrinking both the file and line counts; the marker directory defaulted to
  `.` instead of `git rev-parse --show-toplevel` when
  `CLAUDE_PROJECT_DIR` was unset, and an id given with no locatable marker
  directory now fails closed to `opus` instead of measuring around it; and
  `agents/` / `.claude/agents/` were absent from `SENSITIVE_PATHS`, so the
  prose that governs how deeply every other persona source is reviewed could
  itself measure `sonnet` on a 1-file/1-line edit. Issue #199.
- **An empty `defer: ` / `skip: ` reason now blocks turn-end where it
  previously allowed it (operator ruling, 2026-08-01).** This is a
  correction, not a new restriction: the `'defer: '*` / `'skip: '*` glob
  matched a reason that was empty after the colon (`*` matches the empty
  string), so a content-free escape hatch exited 0 — and for `skip:`, even
  deleted the pending-review flag — while all three block messages already
  claimed "Empty reason rejected." and the WIP sentinel genuinely enforces
  the same rule. The stop-gate now blocks (exit 2) instead, matching the
  contract it already advertised; non-empty `skip:` deletion is unchanged.
  A related fix in the same batch flattens a multi-line `defer:` reason to
  one logical line before comparison and write, so the consecutive-duplicate
  audit-log dedupe fires for multi-line reasons the same way it always did
  for single-line ones (previously: three `Stop`s with an unchanged
  multi-line reason wrote three identical audit records instead of one).
  Issue #201.

Secondarily: the `defer:`/empty-reason fixes above were ported verbatim to
both the Cursor and Codex stop-gate adapters, which had drifted out of the
parity their own headers claimed with `hooks/scripts/stop-gate.sh` — a new
merge-gate test (`tests/adapter-stop-gate-parity.test.sh`) now checks that
claim instead of trusting it (issue #202). `bin/cli.js` also now fails
loudly, at both scaffold-default load time and on every project-config
render, when `gatedAgents` names a slim-tier persona — the slim protocol
template carries neither gate section, so the force-include was previously
a silent no-op (issue #203; currently latent/unreachable under this
project's own shipped `gatedAgents` config).

## [0.19.0] - 2026-08-01

### Changed
- **A resumed persona asked only to confirm completion now replies briefly
  instead of re-running the tests/tools it already reported.** Across the
  #188-197 batch, a resume that only asked "did you finish?" was observed
  costing 53k-108k tokens and up to 45 tool calls as the resumed persona
  re-verified work it had already reported done — defeating the point of a
  cheap resume. The "Terminal status line" section (unchanged canonical
  heading, so the protocol-tier matrix and completeness validator need no
  changes) now tells every gated persona to answer a confirm-only resume with
  a one-or-two-sentence reply plus the status line, and to re-verify only when
  the resume explicitly asks it to continue work, check something new, or it
  genuinely doubts its own prior report. The orchestrator itself now checks
  independently-verifiable repo state (`git log`/`git status`, re-running the
  reported test command) before resuming solely for a missing `STATUS:` line,
  when the report already reads complete with verifiable evidence — cheaper
  than a resume, and sometimes avoids needing one at all. This does not relax
  the existing "resume at most once per dispatch" bound. Ad hoc
  operator-requested unit, same precedent as the `maxturns-bump-lp-reviewer`
  unit recorded under 0.14.0.

## [0.18.0] - 2026-08-01

### Changed
- **Reviewer tier is now decided by a measured diff at reviewer-dispatch
  time, not by `task-master`'s pre-implementation `haiku` tag.** The
  orchestrator runs the new `hooks/scripts/reviewer-tier.sh <task-id>
  <git-range>` and passes its verdict (`sonnet` or `opus`) as the reviewer
  dispatch's `model`. The script prints `sonnet` only when the diff is at
  most 40 changed lines AND at most 3 changed files AND touches no
  sensitive path class (`hooks/`, `bin/cli.js`, `tests/validate.sh`, the
  protocol templates, settings/plugin manifests, …); it fails closed to
  `opus` on an empty/malformed range, an existing `.fail` record for the
  unit, or anything it cannot measure. Because `task-master` previously
  emitted the old `Suggested reviewer model: sonnet` tag only for a
  non-`haiku` unit — and no unit in this repo is tagged `haiku` — the old
  gate was reachable roughly 0% of the time in practice; the measured gate
  makes ~15% of units sonnet-eligible (measured against the last 50
  commits). The orchestrator's own judgment may **downgrade** the script's
  verdict (`sonnet` → `opus`) but may **never upgrade** it (`opus` →
  `sonnet`); fable stays permanently off the gate and a `.fail` record still
  forces `opus`. `docs/adr/0009-reviewer-tier-measured-eligibility.md`
  amends ADR-0006 with this rule; `task-master` no longer emits any reviewer
  model tag at all.
- **The pending-review flag's `defer:` is now documented as sticky — this
  was always the implemented behaviour, and the previous documentation was
  wrong, not a behaviour change.** A `defer: <reason>` write persists on the
  flag and permits turn-end on *every* subsequent `Stop`, not just the one
  that wrote it, until the reviewer's own `SubagentStop` clears it or a
  `skip:` deletes it; `reviewer-route-gate.sh` still blocks the next gated
  dispatch on the flag's mere existence regardless of a defer, so the real
  guard ("no next implementation unit until the reviewer runs") is
  unaffected — only the turn-end nag is relaxed. As of this release the
  orchestrator writes one `defer: reviewer dispatched (agent <id>), awaiting
  verdict` at the moment it dispatches the reviewer in the background,
  instead of repeating a defer every turn, and `stop-gate.sh` no longer
  appends a duplicate `.claude/review-audit.log` line for a `defer:` whose
  reason is unchanged from the immediately preceding line (a changed reason,
  or any other line in between, is still logged).
- Each full-tier persona's `.claude/agents/*.md` mirror now physically
  inlines only the protocol sections that mechanically apply to that
  persona, instead of the full 2,806-word protocol regardless of role —
  16-41% smaller bodies across the five trimmed personas (`reviewer` saves
  450 words/16%; `lead-programmer` saves 597 words/17%; `milestone-auditor`
  saves the most, 1,157 words/41%).
  `orchestrator` keeps the untrimmed protocol, since it is the one persona
  that routes and acts on every mechanism. Any persona listed in
  `persona-config.json`'s `gatedAgents` always force-includes the "WIP
  sentinel" and "Pending-review flag" sections regardless of its trimmed
  row, so the matrix cannot go stale against that config (this is why
  `lead-programmer`, the one gated persona today, keeps "Pending-review
  flag" and saves 597 rather than 712 words).
- `.claude/persona-protocol.md` is restored as a full, version-stamped,
  on-disk reference copy generated by `--update` — reversing the prior
  `OQ11=DROP` decision now that a trimmed persona needs somewhere to read a
  rule that was excerpted out of its own mirror. Nothing auto-loads it, so
  it costs zero tokens per dispatch. `--update` also now restores any
  deleted **managed markdown mirror** (any `.claude/agents/*.md`, this file,
  or `persona-protocol-slim.md`/`protocol-digest.md`) even when the
  installed version otherwise matches — previously a deleted mirror other
  than the one hard-coded path silently went unnoticed and `--update`
  reported "already current". This covers only the markdown mirrors listed
  above; hook scripts, skill copies, and `settings.json` registrations are
  scaffold-time-only copies and are **not** covered by this self-heal.

### Fixed
- `templates/persona-protocol.md` and the Codex/Cursor adapter ports no
  longer describe protocol delivery as a single `@.claude/persona-protocol.md`
  CLAUDE.md import — that migration away from the global include was
  deliberate (`@import` does not resolve inside a subagent body) and this
  repo's own `CLAUDE.md` has carried no such line for some time; the prose
  now matches the physical per-persona inlining `bin/cli.js` has always
  done. `skills/install-antislop/SKILL.md` no longer instructs a fresh
  install to add the line or hand-copy the protocol file, both of which
  `--update` immediately undid.

## [0.17.0] - 2026-07-31

### Removed
- **`git` and `rg` are no longer on `reviewed-path-gate.sh`'s Bash write-intent
  allowlist, so seven command forms that 0.16.0 deliberately unblocked are
  blocked again for non-reviewer personas** on every already-adapted
  marketplace-plugin project after `--update` (`bin/cli.js` copies
  `hooks/scripts/*.sh` wholesale; the standalone-install caveat under 0.16.0
  still applies). Specifically: a `git commit -m` message naming the marker
  directory, `git log`/`git diff`/`git show`/`git status`/`git blame` scoped to
  it, and `rg` searching it. **Workarounds**, both stated in the block message
  itself: put the message in a file and use `git commit -F <file>` — the command
  text then never names the path, so the gate returns before any matcher runs —
  and use `grep -r`, which stays allowlisted, to search the directory. There is
  **no** workaround for `git log -- <marker directory>`; that capability is
  simply withdrawn from non-reviewer personas. This is an intentional reduction
  in delivered function, which is why it is a minor bump rather than a patch.
- **Why they were removed rather than guarded better:** an allowlisted program
  can be steered by configuration it reads at run time that appears nowhere in
  the command line, established by an earlier command that never names the
  marker directory. No text-scanning improvement can detect that, because the
  decisive input is never in the text the hook inspects, and validating that
  ambient state would mean enumerating a third-party program's entire
  configuration surface — a denylist, which fails open on everything the
  enumeration missed. The surface was removed instead of inspected. More
  generally, the allowlist matches a program *name*, while what actually
  executes is decided by name resolution and by that program's own ambient
  configuration, neither of which this hook can see. **The Bash write-intent
  allowlist is a guardrail against careless or accidental writes by a
  cooperating agent; it is not a security boundary against a caller that
  controls its own environment.** `README.md`'s "Known limitations",
  `docs/design.md` and an appended note on ADR 0002 now say so; ADR 0002's own
  decision is unchanged.
- **The flag-scan machinery added in 0.16.1 is removed with its subject**, so a
  reader of the 0.16.1 entry below is not left believing it is still in force:
  the flag scans it fixed guarded exactly the two programs that are now off the
  allowlist, and the exhaustive flag-boundary regression sweep that pinned them
  went with them. The technique lesson it established survives in the wiki and
  in `docs/plans/2026-07-31-program-allowed-flag-boundary.md`. The regression
  suite now pins the removal itself, with a mutation control against the
  pre-removal gate so the reconciled suite cannot pass vacuously.

## [0.16.1] - 2026-07-31

### Fixed
- **The flag-scan boundary check in `hooks/scripts/reviewed-path-gate.sh`'s
  `program_allowed()` was less strict than intended, and is now a fail-closed
  over-approximation of bash word splitting.** The scans that keep an
  allowlisted-but-option-dangerous program (`rg --pre`/`--hostname-bin`,
  `git --output`/`-o`) from being used as a writer treated a word boundary as a
  single literal space. Bash's own rule differs in three independent ways, each
  separately sufficient to slip a flag past the scan: a word also begins after
  any of bash's ten **metacharacters**; **quote characters** are removed during
  word splitting, so they are not part of a word at all and may be sprinkled
  anywhere inside a flag name; and **expansion** can forge a flag token out of
  text that spells no flag anywhere. The first two are now normalized away
  before matching; the third cannot be resolved without running the command, so
  a segment carrying one of bash's expansion characters is refused outright at
  that scan — the same fail-closed choice already made for backslashes and
  heredocs. The flag inventory is unchanged: this changes which *text* counts as
  a flag, not which flags are listed. This **closes the still-open gap recorded
  in the 0.16.0 entry below**, which is tracked as issue #184.
- Because `bin/cli.js --update` copies `hooks/scripts/*.sh` wholesale, this fix
  reaches every already-adapted **marketplace-plugin** project on `--update`.
  The standalone-install caveat noted under 0.16.0 still applies unchanged.
- **Known over-block introduced by the above, accepted deliberately:**
  `rg --pre-glob '<glob>'` is now blocked when its glob contains `*`, `?`, `[`
  or `{`, because those are exactly the characters an expansion-forged flag
  hides behind. Quoting the glob does not help (quotes are transparent to this
  scan by design). Workaround: scope the search with a path instead. Pinned as a
  ratified residual rather than carved out, since deciding which `*` is a glob
  and which is a forged flag is the kind of extra-construct modelling that
  produced this bug class in the first place.

## [0.16.0] - 2026-07-31

### Changed
- **The Write/Edit tool path to the marker directory (`.claude/reviewed/`) is
  now BLOCKED for non-reviewer personas, where it was previously entirely
  ungated.** `hooks/scripts/reviewed-path-gate.sh` previously only ran on the
  Bash `PreToolUse` path; a direct `Write` or `Edit` tool call to
  `.claude/reviewed/*.pass`/`.fail`/`.blocked` was not checked by any hook,
  letting any persona fabricate a review marker. The same script is now also
  registered on the `Write|Edit` `PreToolUse` matcher and applies the same
  reviewer-GRANT / no-reviewer-fallback identity rules to `tool_input.file_path`
  that the Bash path already applied to `tool_input.command`. This is an
  **intentional increase in enforcement**, not a bug fix. This
  reaches every already-adapted project on `--update`, since `bin/cli.js`
  copies `hooks/scripts/*.sh` wholesale — **except** that `runUpdate` does
  **not** re-copy `hooks/scripts/` or re-merge `hooks.json` into
  `settings.json` for an already-adapted **standalone** (non-marketplace)
  project; only marketplace-plugin installs pick up the new gate automatically
  on `--update`. A standalone project needs a fresh re-scaffold (or a manual
  `hooks.json` merge) to activate it.
- **The Bash path's write-intent matcher was narrowed from a substring block
  to an allowlist of provably-benign commands**, so read-only inspection
  (`ls`, `cat`, `git log`, …) and benign text mentions (a `gh` issue body or
  `git commit -m` message naming the marker directory) are now allowed, while
  actual writes stay blocked. The matcher's operator scan and segment split
  were subsequently made quote-, comment-, heredoc- and word-boundary-aware,
  so quoted `>`/`;`/`|`/`&&` characters and fd-redirection/`/dev/null` forms
  (`2>&1`, `2>/dev/null`) inside an otherwise-benign command no longer cause a
  false block. The previous block message's incorrect "use the Read tool for
  that" advice (the Read tool cannot list a directory) has been removed and
  replaced with an accurate description of what is checked.

### Known limitations
- **The variable-split obfuscation bypass remains open.** A command such as
  `d=.claude/re; printf x > ${d}viewed/9.pass` still defeats the Bash matcher,
  because resolving shell variable expansion would require executing the
  command, which no hook can do. This is unchanged from before this effort
  and is documented, not fixed, by design.
- **Two narrow over-blocks in the quote/comment-aware matcher are ratified,
  intentional residuals, not defects.** (1) Any backslash anywhere in the
  command fails closed — e.g. `cat .claude/reviewed/a\ b` is blocked even
  though it only reads — because an escaped space defeats the word-start test
  the same way an escaped quote defeats quote pairing; workaround: quote the
  path instead of escaping it (`cat ".claude/reviewed/a b"`). (2) A trailing
  segment that is entirely a comment fails closed — e.g. `ls .claude/reviewed`
  followed by a newline and `# note` is blocked, because the comment's masked
  first word (`#`) is not allowlisted; workaround: put the comment above the
  command, or omit it.
- **A separate, still-open gap in the same matcher family, found during this
  effort's final review and NOT yet fixed here.** `program_allowed()`'s
  flag-scans for `rg --pre` and `git --output`/`-o` (the exact guards the
  Bash-path allowlist added) use a literal-space boundary check rather than a
  true word-boundary predicate, and are bypassable with a tab or a
  quote-adjacent form — e.g. `git diff<TAB>--output=.claude/reviewed/9.pass`.
  Bisected as present unchanged since the allowlist's original commit; not
  introduced by the later quote-awareness work, and not yet closed by it
  either. **This word-boundary/matching-hardening effort is not fully closed**
  — a fast-follow fix is planned but not yet filed as a tracked issue.

## [0.15.0] - 2026-07-30

### Changed
- **`Agent` dispatch is now BLOCKED by default in every already-adapted
  project when it exceeds configured token-hygiene limits.** Delivery of the
  gate depends on install type: **plugin-enabled** projects get it from the
  marketplace plugin cache refresh (`hooks.json` resolves
  `dispatch-hygiene.sh` via `${CLAUDE_PLUGIN_ROOT}`), potentially without
  ever running `--update`; **standalone-installed** projects do not get it
  from `--update` at all (`runUpdate` has no copy step for
  `hooks/scripts`/`hooks.json`) and need a fresh re-scaffold to activate it.
  Once live, an oversized prompt (`maxPromptBytes`, default 30000) or an
  oversized inlined fenced block (`maxInlineBlockLines`, default 80) exits
  the dispatching hook non-zero and the `Agent` call never reaches the
  subagent — a behaviour change, not an opt-in feature, since `block` is the
  shipped default posture. Two outs exist for a project that needs to
  disable this: set `dispatchHygiene.mode: "off"` in `persona-config.json`
  (per-project, permanent), or drop the single-use, audited
  `.claude/.dispatch-override` sentinel (per-dispatch, logged). A third
  check, H3 (re-dispatch of an already-PASSed unit), is REDUCED PROTECTION
  on arrival: it only fires when the reviewer's marker id actually matches
  the dispatch's `Unit:` line, a convention that issue #153 documents as not
  yet reliably followed — so H3 should be read as best-effort until that
  discipline is in place, not as a guaranteed catch.

### Added
- `dispatchHygiene` config surface (`persona-config.json`): `mode`
  (`block`/`warn`/`off`), `maxPromptBytes`, `maxInlineBlockLines`.
- `hooks/scripts/dispatch-hygiene.sh`, registered on `PreToolUse` for the
  `Agent` tool, implementing the oversized-prompt, oversized-inline-block,
  and re-dispatch-of-a-PASSed-unit (H3) checks above.

### Fixed
- **`bin/cli.js --update` no longer strands a mirror's version-stamp
  comment when its rendered content is byte-identical across a version
  bump.** The per-file "already current" fast path compared only the
  content hash (which never included the stamp line), so a mirror whose
  source hadn't changed kept whatever stamp it was last rendered under,
  silently drifting behind `persona-config.json`'s `pluginVersion` release
  after release (`.claude/agents/task-master.md`/`orchestrator.md`/
  `reviewer.md`/six others were all still stamped `v0.13.18` going into this
  release, despite two version bumps having passed). `--update` now
  re-stamps a content-unchanged mirror to the resolved version instead of
  leaving it untouched, and this repo's own 11 stranded mirrors were trued
  up to `v0.15.0` using the fixed tool (issues #168-174), replacing the two
  prior ad-hoc hand-patch commits (`dc46914`, `e184e7d`) that had worked
  around the same gap manually.

## [0.14.0] - 2026-07-30

### Changed
- **`spec-master`/`task-master` `maxTurns` raised 30 → 40 — shipped
  unmeasured, a deliberate product decision, not a trialled result.** Unlike
  the E1/E2 cap changes in `docs/self-improvement-loops.md` (both measured
  through the self-improvement harness before shipping), this raise carries
  no cost/turns/wall-time data and no holdout run: `spec-master` was observed
  being cut off live at `maxTurns: 30` on 2026-07-28, mid-edit of a spec doc
  and mid-republish of a GitHub issue, and the call was that closing the
  cutoff-detection gap below mattered more right now than precisely pricing a
  higher cap first. Recorded in `docs/self-improvement-loops.md` as an open,
  unvalidated hypothesis ("E6"), not a confirmed result.

### Added
- **Terminal status line — a machine-checkable completion signature on every
  dispatched turn, covering all personas in both protocol tiers.** The last
  non-empty line of a dispatched persona's final message must now read
  `STATUS: complete` or `STATUS: incomplete — <reason>`. This exists because,
  verified directly against Claude Code v2.1.220 (binary and session-payload
  inspection — revisit this workaround if a future release adds a real
  termination-reason field to the Agent-tool result or to `SubagentStop`), a
  capped subagent cannot see its own turn count or its own cap being hit, and
  the harness renders the `max_turns_reached` attachment as zero content
  blocks — so a mid-task cutoff reads identically to a clean finish unless the
  finish carries a signature. Added to both `templates/persona-protocol.md`
  (full tier) and `templates/persona-protocol-slim.md` (slim tier —
  `explorer`, `researcher`, `scribe`), and enforced fail-closed against the
  Codex and Cursor adapter ports by `tests/adapter-protocol-parity.test.js`.
  The orchestrator now reads this line on the receiving side of every
  dispatch before treating it as done, resuming the persona by name (never
  re-`Agent`) on `STATUS: incomplete` or a missing line, bounded to at most
  one resume for a missing line so it cannot loop forever.

## [0.13.18] - 2026-07-30

### Fixed
- **Agent identities are now matched namespace-aware, not as bare strings
  (2026-07-28 plan, Steps 2–5b).** `agent_type`/`subagent_type`/settings.json's
  `.agent` can arrive as a possibly-namespaced wire value (e.g.
  `antislop:reviewer`), not only a bare persona name. `stop-gate.sh`,
  `reviewed-path-gate.sh`, and `reviewer-route-gate.sh` (plus the Cursor and
  Codex adapter mirrors) now normalize both sides of every comparison via
  `hooks/scripts/lib/agent-identity.sh`, liberally at gate checks (a miss
  fails open) and conservatively at privilege grants (a miss fails closed
  and is recorded as an `identity-drift` audit line). This release is the
  first to ship that fix — it was not present in any earlier version.
- **Empirical record repaired (Step 8).** Probe A's fixture
  (`eval/harness/scaffold.sh`) installed personas as bare-name project-local
  copies only, so its captured `agent_type` payload was necessarily bare —
  but its verdict generalized that single observed form as if it were the
  field's only possible shape, which the namespace-aware fix above corrects.
  `docs/experiments/2026-07-probe-hook-payloads.md` now carries a scope
  caveat on Probe A's verdict (the captured payload itself is untouched) and
  a Probe C placeholder for the still-outstanding namespaced-dispatch
  re-probe (Step 9, blocking acceptance gate).

### Documented
- `README.md` "Known limitations" now covers the cross-namespace identity
  behavior (liberal matching at gate checks, conservative at privilege
  grants — a bare or `antislop:`-prefixed reviewer identity both clear
  pending-review flags) and what an `identity-drift` audit-log line means
  for a reader (an unrecognized namespace or a malformed/unparseable
  identity).
- Header comment blocks of `hooks/scripts/stop-gate.sh`,
  `reviewed-path-gate.sh`, `reviewer-route-gate.sh`, and the Cursor
  `stop-gate.sh`/`reviewer-route-gate.sh` mirrors already stated the
  normalization contract from Steps 2–5b; the two Codex mirrors
  (`stop-gate.sh`, `reviewer-route-gate.sh` — there is no Codex
  `reviewed-path-gate.sh`) were still missing it and are backfilled here, so
  no header asserts `agent_type` always equals a bare persona name. No
  executable logic changed — comments only.

## [0.13.16] - 2026-07-22

### Fixed
- **Roast-work advisory-pass trigger backfilled into the Codex and Cursor
  protocol ports (Step-10 adapter-parity remediation, U15/OQ12).** U8's
  reviewer roast-work trigger + downgrade/expiry path never reached
  `adapters/codex/agents-md-fragment.md` or
  `adapters/cursor/rules/persona-protocol.mdc` — both ports had zero
  roast/downgrade content. The section is now backfilled into each port in its
  own established condensed style (the three heavy-unit triggers — large
  surface, structural/cross-cutting, security-sensitive — plus the per-class
  clean-streak downgrade/expiry path), not a verbatim copy of the canonical
  template. The ports are deliberately hand-adapted (reworded headers,
  platform-specific degradation notes) and copied verbatim by `bin/cli.js`, so
  construction-time injection was rejected in favor of a drift guard.

### Added
- **`tests/adapter-protocol-parity.test.js` — fail-closed section-level drift
  guard.** Derives the canonical top-level section list from
  `templates/persona-protocol.md` and requires each section to be either
  present (probe) in each adapter port or on an explicit, documented deferred
  allow-list. A new canonical section with no map entry throws (fail-closed),
  and self-verifying negative cases prove the checker rejects unmapped/absent
  sections. The pre-existing broader port drift ("Agent-teams mode", "Running
  acceptance-criteria commands", "Third verdict: insufficient-context", "A note
  on memory") is recorded as documented deferred gaps, not silently dropped.
  Wired into `tests/validate.sh`.

## [0.13.15] - 2026-07-22

### Fixed
- **Stale bare `persona-protocol.md` prose cross-references corrected
  (OQ11/U12 trade-off remediation).** `agents/lead-programmer.md`,
  `agents/reviewer.md`, and `agents/orchestrator.md` each pointed readers at
  a standalone `persona-protocol.md` file that no longer exists since U12
  dropped the generated `.claude/persona-protocol.md` copy in favor of
  per-persona inlining. Three redundant "see persona-protocol.md" pointers
  (to content already inlined verbatim further down the same body) were
  removed; `reviewer.md`'s listing of `persona-protocol.md` as a third
  auto-injected sibling file (alongside `CLAUDE.md`/`constitution.md`) was
  reworded to describe the protocol as inlined into the file itself. The
  three genuine `templates/persona-protocol.md` references (the real,
  still-existing canonical source, including Step 8's roast-pass dedup
  pointers) are untouched. Closes #121 (U14).

## [0.13.14] - 2026-07-22

### Added
- **Persona-system audit patch: design-notes relocation, per-persona
  protocol delivery, roast-pass dedup/downgrade path, and fable context
  assembly.** Remediates the four findings from the external architecture
  audit of the persona system. Permanent maintainer rationale moved out of
  persona bodies into version-controlled `docs/persona-design-notes.md`,
  leaving persona bodies free of unenforceable prose. Protocol delivery is
  no longer a single global `@import` line duplicated into every subagent;
  `bin/cli.js` now inlines the full protocol per-persona directly into each
  `.claude/agents/*.md` body (`inlineProtocolBlock`), and a new
  `templates/persona-protocol-slim.md` digest is registered with
  `--update` for lightweight, stateless personas that don't need the full
  protocol's token cost. The fable "roast pass" trigger, previously
  duplicated verbatim across persona bodies, is now defined once and
  cost-tightened, with a downgrade/expiry path (3 consecutive clean passes
  for a recurring unit class drops it from the trigger, restored on any
  Major/Critical finding) so system cost stops only ratcheting up. The
  orchestrator now specifies who assembles the fable roast pass's context
  and what it contains (the structured advisory review packet). The
  inverted-version-skew pre-flight guard for `--update` (refusing/warning
  on a source version older than the recorded project `pluginVersion`) was
  confirmed already covered by the existing `warnIfDowngradeStamp` guard —
  no new code required. The full/slim protocol-tier split is mirrored to
  the Codex and Cursor adapters. Two convergence follow-ups landed
  mid-plan: the now-orphaned generated `.claude/persona-protocol.md` copy
  (superseded by per-persona inlining) is no longer generated by
  `buildFileSpecs`/`fileHashes` and is cleaned up on `--update` for
  already-adapted projects; and a stale-reference sweep corrected
  README/`session-start.sh`/`bin/cli.js` prose and comments that still
  described the removed global `@import` line. Closes #121.

## [0.13.13] - 2026-07-22

### Added
- **Review-pipeline hardening: third `INSUFFICIENT-CONTEXT` verdict, persisted
  PASS-marker notes, and a structured advisory review packet.** The reviewer
  can now return `INSUFFICIENT-CONTEXT` (alongside PASS/FAIL) when a required
  constraint is neither in the review packet nor discoverable via its own
  exploration; this writes a `.claude/reviewed/<task-id>.blocked` marker,
  never consumes a 2-FAIL-cap slot, and does not re-dispatch
  `lead-programmer`. `stop-gate.sh` now keeps the pending-review flag
  standing (instead of clearing it) whenever a `.blocked` marker is active,
  so turn-end and the next gated dispatch stay blocked until the unit
  resolves to a real PASS/FAIL — mirrored to the codex and cursor adapter
  copies. The orchestrator's review routing gained an `INSUFFICIENT-CONTEXT`
  branch that dispatches explorer/scribe for the missing constraint and
  re-dispatches the reviewer, and now forwards the sliced issue's
  constraints/affected-files/rationale plus the lead-programmer's advisory
  review packet into the reviewer dispatch as non-authoritative inputs. A
  PASS marker may now carry the reviewer's non-blocking notes appended after
  its required first line, so Minor findings persist instead of being
  discarded. `task-master`'s slicing guidance now requires sliced issues to
  carry the originating spec step's constraints, affected-files, and
  rationale (not just the acceptance-criteria command), and
  `lead-programmer`'s ready-for-review reports now require a structured
  advisory packet (changed files, commit/diff range, acceptance command,
  spec-step id), explicitly marked advisory/non-authoritative. Closes #113
  (Steps 1-7; #114, #115, #116, #117, #118, #119, #120).

### Fixed
- **Extended the downgrade-stamping guard to the three `--overwrite` scaffold
  paths in `bin/cli.js`.** `scaffoldCursor`, `scaffoldCodex`, and the main
  claude-target `--overwrite` branch each unconditionally stamped
  `pluginVersion = version`, so a stale/older plugin resolving over a newer
  recorded version silently wrote the stamp backward. A new
  `warnIfDowngradeStamp` helper (reusing the hardened `compareSemver` from
  #109) now emits a warning naming both versions before each stamp. This is
  warn-and-proceed, not refuse — `--overwrite` is already an explicit
  destructive opt-in, so the defect fixed is the silence, not the stamping.
  Added per-path regression tests covering all three scaffold branches,
  including the equal-version boundary (recorded pluginVersion equal to the
  current plugin version) that proves the guard's `< 0` predicate.
  Fixes #110.
- **Hardened `compareSemver`'s dotted-suffix parsing and made the downgrade-
  refusal recovery message install-aware in `bin/cli.js`.** `compareSemver`
  now splits on the first `-`/`+` before dotted-segment parsing, so a
  pre-release suffix like `-beta.3` can no longer leak an extra non-numeric
  segment into the numeric comparison. The `--update` downgrade-refusal
  recovery text now branches on whether the marketplace plugin is enabled:
  marketplace installs keep the `claude plugin update` command; non-
  marketplace installs get local clone/scaffold guidance instead of an
  inapplicable command (`detectMarketplacePlugin` is now computed once,
  ahead of the guard). Added a direct `compareSemver` regression case, split
  the refusal test to assert both recovery branches, and added a filesystem-
  state assertion proving nothing is written before the exit-1 refusal.
  Fixes #109.
- **Allowlisted the two permanently-noisy `claude plugin tag --dry-run`
  advisory lines in `tests/validate.sh`.** The CLAUDE.md-not-loaded-as-
  project-context notice and the `agents/explorer.md` frontmatter-parse
  failure (its ADAPT-time `<REAL_LAUNCH_COMMAND_...>` placeholder is by
  design unresolved in this source repo) are now filtered out before the
  advisory WARNs, so the block only surfaces genuinely new mismatches. The
  filter is factored into `tests/lib/claude-tag-filter.sh` and covered by a
  fixture-driven `tests/claude-tag-filter.test.sh` (run from `validate.sh`)
  that proves both known-permanent lines suppress cleanly and an injected
  new mismatch line is not swallowed. The two-line header/detail match now
  buffers the header until the detail line is confirmed (instead of
  unconditionally dropping it), so a new/different single-line error or a
  header with a mismatched detail line both survive the filter intact
  rather than being swallowed; the buffer also tolerates a blank line
  between header and detail without leaking the known-permanent detail line
  as if it were new. Fixes #111.

## [0.13.12] - 2026-07-21

### Fixed
- **Reconciled the "distinct case" dispatcher-supervision lead-in in
  `agents/orchestrator.md`'s "Managing a long-running background dispatch"
  section with the three real mechanisms.** Dropped the inaccurate "one of
  two trigger cases" enumeration — a foreground command killed by the
  600000 ms timeout fits neither the false-watcher case nor the
  WIP-sentinel case — and reframed both as non-exhaustive examples plus the
  killed-mid-run case. Also fixed the doubled "Either way." Documentation/
  protocol-only. Fixes #89.

## [0.13.11] - 2026-07-21

### Fixed
- **Added the third (foreground-timeout-kill) remediation branch to the
  orchestrator's nested-background-Bash dispatcher guidance in
  `agents/orchestrator.md`'s "Managing a long-running background
  dispatch" section.** The dense "distinct case" paragraph is now a
  lead-in plus a three-state sub-list (still running / finished / killed
  with nothing left to finish). The new killed branch covers a foreground
  `Bash` call cut off by the 600000 ms per-call ceiling: the dispatcher
  should resume the subagent to retry the command, not to check a result
  that will never arrive, since external inspection can't always tell a
  finished background job apart from a killed foreground one. Also
  applied the two #95 polish notes: rewrote the orphaned "not merely an
  alternative 'or'" trailer sentence and rewrapped the section to its
  prevailing width. Documentation/protocol-only. Fixes #89.

## [0.13.10] - 2026-07-21

### Fixed
- **Broadened the orchestrator's nested-background-Bash dispatcher
  guidance in `agents/orchestrator.md`'s "Managing a long-running
  background dispatch" section.** The guidance previously keyed only on a
  subagent's legacy false claim of having "set up a background watcher."
  It now also covers the Step-1-compliant case: a subagent that correctly
  ends its turn via the WIP sentinel with the "no autonomous wake-up
  available" wording still requires the same dispatcher verify-then-resume
  response. Added the symmetric "still genuinely running" branch so the
  dispatcher does not resume prematurely when independent verification
  shows the command hasn't finished, and added a `ps` process-namespace
  caveat noting `ps` is only a trustworthy signal when the dispatcher and
  subagent share a process namespace (not guaranteed under `isolation:
  "worktree"`/`"remote"` dispatch), with git/file state as the primary
  fallback otherwise. Documentation/protocol-only. Fixes #89.

## [0.13.9] - 2026-07-21

### Fixed
- **Corrected the subagent self-wake fallacy for backgrounded acceptance-
  criteria commands.** A subagent that backgrounds a slow test/build/lint
  run (`run_in_background: true`) and ends its turn believing it will be
  autonomously notified when the command finishes was going dormant
  indefinitely — only a *dispatching* session's own `Agent`-tool calls get
  an autonomous wake-up; a subagent's own nested background `Bash` job has
  no such mechanism. `templates/persona-protocol.md` (and its
  `.claude/persona-protocol.md` mirror) now has a new "Running
  acceptance-criteria commands (there is no self-wake)" section mandating
  synchronous foreground execution (up to the 600000 ms `Bash` timeout
  ceiling) and, for the rare command that genuinely exceeds it, the sole
  legitimate escalation path: the existing WIP sentinel with wording that
  plainly states no autonomous wake-up is available. `agents/orchestrator.md`
  now distrusts a subagent's "background watcher" claim by default and
  independently verifies real state before deciding whether to resume it.
  `agents/reviewer.md` and `agents/lead-programmer.md` each gained a
  one-line pointer to the shared rule at their existing acceptance-criteria
  guidance. Documentation/protocol-only; no new hook or file format. Fixes
  #89.

## [0.13.8] - 2026-07-20

### Changed
- **Clarified that the heavy-trigger "structural / cross-cutting change"
  condition's examples are illustrative, not exhaustive.** Condition 2 of
  the `Roast pass: fable` heavy-unit trigger (in `agents/orchestrator.md`'s
  "Reviewer roast-work advisory pass" section and `agents/task-master.md`'s
  mirrored copy, plus their ADAPT-substituted `.claude/agents/` copies) used
  to list only a persona split, an orchestrator routing rewrite, or a
  `bin/cli.js` migration as examples. Expanded the wording to state the list
  is illustrative and that any other change to shared/cross-persona surface
  a reasonable reviewer would call structurally cross-cutting should also
  trigger heavy review, with guidance to trigger when in doubt since the
  pass is cheap. Documentation-only; no mechanism changes.

## [0.13.7] - 2026-07-17

### Changed
- **Tightened model-tiering wording in `agents/task-master.md` and
  `agents/spec-master.md` so each is correct standalone.** The
  `Roast pass: fable` heavy-unit trigger in `agents/task-master.md` now
  copies the same three numbered criteria (large surface, structural/
  cross-cutting change, security-sensitive surface) verbatim from
  `agents/orchestrator.md`'s "Reviewer roast-work advisory pass" section,
  with a citation keeping the two files in sync, and emission is now
  mandatory (`MUST`, was `MAY`) when the trigger fires — the tag remains
  advisory downstream. Both `.claude/reviewed/<task-id>.fail` checks in
  `agents/task-master.md` are now unconditional on every unit, not only
  re-scoped ones. `agents/spec-master.md`'s comment block now summarizes
  the fable-eligibility conditions and `.fail` disqualifier for its own
  dispatch, citing `agents/orchestrator.md`'s "Opus|Fable routing for
  spec-master and milestone-auditor" section as authoritative. No
  behavioral mechanism changes — documentation/wording tightening only.

## [0.13.6] - 2026-07-17

### Fixed
- **`agents/orchestrator.md` per-unit model routing now documents all three
  `Suggested model` tiers.** `agents/task-master.md` already tags sliced
  units `Suggested model: haiku|sonnet|opus`, but the orchestrator's
  consumer-side documentation (the "## Per-unit model routing" section and
  the roast-work parenthetical) only enumerated `haiku|sonnet`, so a strict
  reading of an `opus`-tagged unit would fall through to "omit the
  parameter" and silently downgrade it to lead-programmer's sonnet default.
  Corrected the enumeration to `haiku|sonnet|opus` and added a clause
  stating an `opus` tag routes identically (passed straight through as the
  `model` dispatch parameter), reserved for genuinely hard-judgment /
  high-stakes units. The three-tier enumeration is now consistent across
  `agents/task-master.md`, `agents/orchestrator.md`, and ADR-0003.
  Documentation-only; `agents/task-master.md` was not modified. Fixes #87.

## [0.13.5] - 2026-07-17

### Changed
- **Cursor and Codex adapter orchestrators now route through the
  `spec-master`->`task-master` two-stage vocabulary instead of the legacy
  `hivemind` persona.** `adapters/cursor/agents/orchestrator.md` and
  `adapters/codex/agents/orchestrator.toml` (both `copyStamped`-managed,
  version-stamped templates) were ported off the single-persona `hivemind`
  planning step onto the split `spec-master` (spec-writing) and `task-master`
  (dispatch-ready slicing) two-stage flow already in use by the main Claude
  Code persona set, keeping the Cursor/Codex adapters' routing prose
  consistent with the primary orchestrator's vocabulary. Prose/vocabulary
  correction only, no behavior change. Fixes #35.

## [0.13.4] - 2026-07-17

### Added
- **`node bin/cli.js --update` now detects and deduplicates stale standalone
  hook registrations when the marketplace plugin is enabled.** When `--update`
  detects the marketplace plugin is active (via `detectMarketplacePlugin`) AND
  stale standalone `${CLAUDE_PROJECT_DIR}/.claude/hooks/scripts/*.sh` registrations
  remain in `.claude/settings.json` from a pre-guard install, it warns the user
  of the duplicate collision. A new `--dedupe-hooks` flag surgically removes
  just the standalone registrations (leaving the marketplace plugin to provide
  the hooks); default behavior is warn-only and NEVER rewrites
  `.claude/settings.json` without the flag. `--dedupe-hooks` is a no-op when
  the plugin is not enabled (never disables all hooks). This extends the 0.13.2
  fresh-install guard to the `--update` resync path, which the original guard
  did not cover. Fixes #75, #76.

## [0.13.3] - 2026-07-17

### Fixed
- **Standalone installer now respects Claude Code settings precedence when
  detecting the marketplace plugin.** `bin/cli.js`'s `detectMarketplacePlugin()`
  previously used a flat OR across settings files (any file saying
  `enabledPlugins["antislop@antislop-marketplace"] === true` meant "enabled"),
  which silently left projects with ZERO hook registrations if they explicitly
  opted OUT at the project level while the plugin was enabled globally. The
  detector now resolves `enabledPlugins["antislop@antislop-marketplace"]` using
  Claude Code's documented settings precedence — Local (`.claude/settings.local.json`)
  > Project (`.claude/settings.json`) > User (`~/.claude/settings.json`) — so
  an explicit project-level false correctly overrides a global true. This
  refines the 0.13.2 coexistence guard. Fixes #71.

## [0.13.2] - 2026-07-17

### Fixed
- **Standalone installer now detects and guards against duplicate hook
  registration when `antislop@antislop-marketplace` is already enabled.**
  `bin/cli.js` scaffolds now detect if the marketplace plugin is already
  active for a project by checking for `enabledPlugins["antislop@antislop-marketplace"]`
  across project `.claude/settings.json`, project `.claude/settings.local.json`,
  and `~/.claude/settings.json`. When detected, the installer skips the
  duplicate `${CLAUDE_PROJECT_DIR}` hook registration for the `claude` target,
  preventing Stop/SubagentStop/PreToolUse/etc hooks from being registered
  twice. A new `--force-hooks` flag is available to override this detection
  and register the hooks anyway. The same guard is present on the `cursor`
  and `codex` targets as a documented no-op (no marketplace/plugin-enable
  distribution exists for those ecosystems, so it can never fire there).
  Fixes #67, #68, #69.

## [0.13.1] - 2026-07-16

### Fixed
- **`.claude-plugin/plugin.json`'s `skills` field was an invalid shape,
  breaking `/plugin install`.** Claude Code's plugin manifest schema expects
  `skills` to be a directory path/glob (`"./skills/"`) used only to remap
  the default skill-discovery location — not a list of skill names. The
  manifest had a flat array of 17 skill names (`code-review`,
  `codebase-design`, etc.), which Claude Code's installer rejected with
  `Validation errors: skills: Invalid input`, breaking installation via
  `/plugin install antislop@antislop-marketplace` for every user. The field
  is also redundant: Claude Code auto-discovers skills from the plugin's
  `skills/` directory without needing them declared in the manifest at all.
  Removed the field entirely; confirmed nothing else in this repo's own
  tooling (`bin/cli.js`, `tests/validate.sh`, CI) reads or depends on it.

## [0.13.0] - 2026-07-16

### Added
- **Signal-gated sonnet on the reviewer's authoritative PASS/FAIL gate (amends
  ADR-0004).** The gate defaults to opus and may run on sonnet for
  demonstrably-mechanical units, never on fable. See ADR-0006
  (docs/adr/0006-reviewer-gate-sonnet-for-mechanical-units.md) for the full
  decision, conjunctive conditions (haiku-tagged lead-programmer AND not
  heavy-unit-trigger AND no prior `.fail`), escalation protocol, and impact on
  the core Writer/Reviewer safety property.

## [0.12.1] - 2026-07-16

### Fixed
- **`.claude-plugin/plugin.json`'s marketplace/install description still
  named the old `hivemind` persona.** `hivemind` was split into
  `spec-master` + `task-master` back in v0.10.0 (see
  `docs/adr/0003-hivemind-split-spec-master-task-master.md`), but the
  plugin manifest's `description` field — shown in the Claude Code plugin
  marketplace/install UI — was never updated to match. The optional-personas
  list now reads `spec-master/task-master/scribe/reviewer/researcher/
  milestone-auditor`.

## [0.12.0] - 2026-07-15

### Added
- **12 `mattpocock/skills` vendored first-party** into `skills/` (verbatim,
  with provenance headers and a pinned upstream SHA): `grill-me`, `grilling`,
  `handoff`, `to-spec`, `to-tickets`, `tdd`, `diagnosing-bugs`,
  `improve-codebase-architecture`, `codebase-design`, `domain-modeling`,
  `implement`, `code-review` — see `skills/THIRD-PARTY-NOTICES.md` for the
  full MIT notice and per-skill upstream paths. `to-spec`/`to-tickets`/
  `code-review` are documented repoints (their `/setup-matt-pocock-skills`
  reference replaced with antislop's native `install-antislop` setup;
  otherwise byte-verbatim).
- `docs/maintenance/resync-vendored-skills.md` + `scripts/resync-vendored-
  skills.sh --check`, an actionable periodic re-sync runbook/drift-check
  against the pinned upstream SHA.

### Removed
- **The `<MATTPOCOCK:slot>` substitution machinery** in `bin/cli.js`
  (`MATTPOCOCK_RE`, `applyMattpocockSubs`, `deriveMattpocockSubsForFile`,
  `hasMattpocockResidue`, the `substitutions.mattpocockSkills` backfill/map,
  the `--with-mattpocock`/`--only-mattpocock` install path) and the matching
  `bin/install-deps.sh` branch. Every persona reference that used to resolve
  through a slot (`spec-master`, `milestone-auditor`, `task-master`, `scribe`,
  `lead-programmer`) now points directly at the vendored `antislop:<name>`
  skill. `skills/install-antislop`'s mattpocock-selection step and
  `update-fallback.md`'s unresolved-slot recovery path are dropped
  accordingly; the issue-tracker capture the wizard used to seed is now a
  native `install-antislop` step (`issueTracker` in `persona-config.json`).
- **Capability loss (intentional, recorded per Constitution P4/OQ1):**
  removing the machinery removes the extension point for wiring an
  arbitrary *unported* mattpocock skill via a `<MATTPOCOCK:slot>` +
  `persona-config.json` map entry — that indirection no longer exists. A
  consumer who wants a new mattpocock (or any third-party) skill now adds it
  as a first-party `skills/<name>/` entry instead, the same pattern already
  used for `pathfinder`/`fail-triage`/the 12 skills above. See
  `docs/adr/0005-vendor-mattpocock-skills.md`.

## [0.11.0] - 2026-07-15

### Added
- **`handoff` skill** wired as the 7th `<MATTPOCOCK:slot>` passthrough
  substitution, preloaded into `lead-programmer` only and available
  project-wide as the `/handoff` slash command. Compacts a cut-off unit's
  conversation into a resumption doc (OS temp dir) for a fresh session to
  pick up. Complements, never replaces, the WIP sentinel — a resumption aid,
  not a turn-end permission signal; changes no gate.
- **`fail-triage` skill** (first-party, `skills/fail-triage`), a tailored
  derivative of `mattpocock/skills`' `triage` scoped only to the post-FAIL
  path (2-FAIL-cap / debug-spec escalation, not every FAIL). Wired into
  `spec-master`'s existing debug-spec step to sharpen its root-cause
  diagnosis with an explicit verify/reproduce + categorize front-half, before
  the existing revised-step format. Drops `triage`'s issue/PR state machine,
  label roles, external-PR request surface, `/grilling` +
  `/domain-modeling` deps, and `AGENT-BRIEF.md`/`OUT-OF-SCOPE.md` companion
  docs — same relocation pattern `pathfinder` used for `wayfinder`. The
  reviewer PASS gate and normal first-FAIL→`lead-programmer` route are
  unchanged; `orchestrator.md`/`persona-protocol.md` are not touched.

## [0.10.0] - 2026-07-15

### Changed
- **`repo-historian` renamed to `scribe`** throughout the plugin source,
  adapted copies, adapters (cursor/codex), install-antislop, and living docs
  (Track 1). `agents/repo-historian.md` → `agents/scribe.md`; frontmatter
  `name: repo-historian` → `name: scribe`; "Historian updates"/"Historian
  update hint" → "Scribe updates"/"Scribe update hint" in prose.
- **`hivemind` split into `spec-master` + `task-master`** (Track 3).
  `spec-master` keeps the 9-category ambiguity taxonomy, grill-me
  interrogation, Clarifications log, Constitution check, and Goal/Context/
  Steps spec authoring (now published via `to-spec`, see below), plus the
  debug-spec artifact for the 2-FAIL-cap escalation. `task-master` owns
  ticket-slicing (`to-issues`/`to-tickets`), per-unit `Suggested model`
  tagging (including advisory `Roast pass: fable` markers on heavy units),
  retrieval-contract statements, and per-unit dispatch prompts for
  `lead-programmer`/`scribe`. Neither persona re-plans on its own: a
  mid-flight spec gap discovered by `task-master` routes back up to
  `spec-master`, mirroring `lead-programmer`'s existing "report up" rule.
  `hivemind.md` is retired (both plugin-source and adapted copies).

### Added
- **`to-spec` wired into `spec-master`** via the existing
  `<MATTPOCOCK:slot>` substitution mechanism (Track 2) — the published
  `mattpocock/skills` skill that synthesizes the current conversation into a
  spec and publishes it to the project issue tracker. Its own PRD template
  (Problem Statement / Solution / User Stories / Implementation Decisions /
  Testing Decisions / Out of Scope) is layered on top of the existing
  spec-kit format rather than replacing it; `spec-master` still saves the
  full spec to `docs/plans/` in addition to `to-spec`'s tracker publish.
- **`pathfinder` skill** (first-party, `skills/pathfinder`), wired into
  `task-master` for slicing a finalized spec into dispatch-ready units —
  sizing, naming, and ordering guardrails adapted from
  `mattpocock/skills`' `wayfinder` for reliable, unambiguous
  lead-programmer/scribe dispatch.
- **`roast-work` skill** (first-party, `skills/roast-work`), wired into
  `reviewer` as a supplementary, advisory critique pass — never a PASS/FAIL
  gate. Surfaces contradictions, missing parts, logic gaps, and security
  vulnerabilities beyond the reviewer's existing materiality filter, and
  routes heavy review units to a `fable`-tier model for the extra pass.
- **`LEGACY_PERSONA_MAP` migration entries** in `bin/cli.js` for both
  renames above: `planner` → `hivemind` → `spec-master` + `task-master`
  (a two-hop chain — `resolveLegacyToken` now recurses through intermediate
  legacy tokens) and `repo-historian` → `scribe`. A project adapted at an
  older plugin version that still selects a legacy token gets migrated
  automatically on `--update`, with a logged note explaining the rename.

## [0.9.0] - 2026-07-14

### Added
- **Four spec-kit-inspired additions** to the plan/review/audit loop, per
  `docs/specs/2026-07-14-speckit-ports.md`:
  - An opt-in, per-project `.claude/constitution.md` (versioned
    project-specific principles), offered by a new `install-antislop`
    section 6.5 and consulted by `hivemind` (Constitution check), `reviewer`
    (MUST-violation FAIL reason), and `milestone-auditor` (premise grilling)
    when present.
  - A 9-category ambiguity taxonomy scorecard in `hivemind`, run before
    `grill-me`, plus a dated `## Clarifications` log capped at 5 questions
    per plan.
  - A pre-handoff requirements self-check in `hivemind` — "unit tests for
    the spec" — that revises the plan once before converting unresolved
    failures to Open Questions.
  - A named `unconverged-requirement` finding category in
    `milestone-auditor`'s existing audit pass, with append-only follow-up
    steps routed back to `hivemind` (never actioned by the auditor itself).

### Verification methodology
- Grep-checked against the spec's own acceptance criteria (all pass), but
  static text checks only confirm the prose is *present*, not that a real
  dispatch *follows* it — so this round also ran three live-dispatch
  simulations, each via a Fable-model "overseer" agent that built a fresh
  dummy project and used the `Agent` tool to actually invoke the real,
  freshly-edited `hivemind`/`reviewer`/`milestone-auditor` personas against
  it (not a hypothetical read-through):
  - **Round 1** (small dummy CLI project): found all four features
    textually correct but behaviorally degraded under real dispatch — the
    Clarifications scorecard and Self-check list collapsed into free prose,
    and `reviewer`'s constitution citation dropped its version number.
  - **Round 2** (harder multi-module dummy REST API, `fable`-tier dispatch):
    confirmed the gap sharply — all four literal formats failed outright
    under `fable`, and even `opus` reached only partial compliance on the
    two hardest ones (Clarifications' two-part shape, Self-check's itemized
    list). Isolated the cause: the prose described the required *shape* but
    never *showed* it.
  - **Round 3** (third dummy project, `fable`-only, no opus escalation):
    after adding a concrete fenced-code worked example for each literal
    format directly into `agents/hivemind.md`, `agents/reviewer.md`, and
    `agents/milestone-auditor.md`, all four features reliably produced
    their exact required shape under `fable` — closing the gap rounds 1-2
    identified. Two remaining cosmetic blemishes (a dropped `Q ... →` clause
    on one self-resolved line; a `P<n>` numeral folded into a principle-name
    citation) were fixed with one wording tweak each and re-verified clean.
  - Net effect: every literal-format requirement added this release ships
    with a worked example, not just a structural instruction — empirically
    necessary for reliable compliance at the `fable` tier, not a style
    preference.

## [0.8.0] - 2026-07-14

### Added
- **Codex port (MVP): the always-on subagent-orchestrator loop now ships for
  Codex CLI** alongside the existing Claude Code and Cursor plugins, under a
  new self-contained `adapters/codex/` tree. Implements
  `docs/specs/codex-plugin.md` in full (a design pass that itself supersedes
  the Codex column of `docs/specs/codex-cursor-plugin.md`, re-verifying its
  research live against `learn.chatgpt.com/docs/*`). Delivered:
  - **Four persona definitions** in Codex's native TOML format
    (`adapters/codex/agents/{orchestrator,explorer,lead-programmer,reviewer}.toml`)
    — persona *body* prose ported verbatim into `developer_instructions` as a
    literal (non-escape-processing) multi-line string, since the bodies'
    shell/printf examples contain literal backslash sequences a TOML *basic*
    multi-line string would have silently reinterpreted. `explorer.toml`
    keeps **per-agent MCP scoping** for the Code Review Graph — the one
    primitive Codex preserves that the Cursor port had to give up (Cursor's
    subagents inherit all parent MCP tools; Codex's do not).
  - **Enforcement hooks** as `adapters/codex/hooks/hooks.json` (confirmed
    live to use the SAME nested `{matcher?, hooks:[{type,command}]}` shape as
    Claude's, not Cursor's flatter list) plus five scripts: protected-paths,
    graph-update, lint-on-edit, stop-gate, and reviewer-route-gate. Each
    keeps the Claude/Cursor version's decision logic and swaps in a Codex
    payload-extraction preamble (`.cwd` for the project dir, `.agent_id`/
    `.agent_type` for identity, `.session_id` for the baseline). Protected-
    paths/graph-update/lint-on-edit additionally parse OpenAI's documented
    `apply_patch` patch-header format (`*** Add/Update/Delete File: <path>`)
    as a fallback when no single-file `tool_input` key is present, since
    Codex's canonical edit tool can touch multiple files in one call, unlike
    Claude/Cursor's one-file-per-invocation tools. `stop-gate.sh` also
    implements a self-tracked loop guard (no Codex-native
    `stop_hook_active`/`loop_count` equivalent was found) and keys the
    pending-review flag off `agent_id`, which — if that field is genuinely a
    stable per-spawn-instance id — fixes the Cursor port's known
    concurrent-same-type-subagent limitation outright.
  - **The shared persona-protocol** inlined directly into the project's
    `AGENTS.md` (`adapters/codex/agents-md-fragment.md`, upserted between
    version-agnostic marker comments) since Codex's AGENTS.md has no
    `@import`/include mechanism (confirmed) — unlike Cursor's separate
    always-apply rule file. Also inlined as a backstop digest into every
    persona's `developer_instructions`, since whether AGENTS.md content
    empirically reaches spawned subagents is doc-stated but not yet
    confirmed against a live build.
  - **Plugin packaging** (`adapters/codex/.codex-plugin/{plugin.json,
    marketplace.json}`) — deliberately does NOT bundle agent definitions via
    the plugin manifest, since Codex's documented plugin components are
    skills/mcpServers/apps/hooks only with no confirmed `agents` pointer;
    the four persona TOMLs are instead delivered by the scaffolder copying
    them straight into the project, same as the Claude/Cursor paths already
    do.
  - **Scaffolder support**: `bin/cli.js --target=codex` scaffolds all of the
    above into a project's `.codex/`, plus a new `upsertMarkedBlock` helper
    for the AGENTS.md inlining and a new `applyMcpTomlPlaceholder`/
    `renderMcpTomlBlock` pair (used by `--wire-graph-mcp --target=codex`) for
    rescoping the Code Review Graph into `explorer.toml`.
  - **`docs/codex-port-notes.md`** documenting what ported cleanly, which
    `docs/specs/codex-plugin.md` §12 open questions resolved vs. remain
    unverified (no `codex` CLI was available to probe live against), what
    was dropped, and two TOML-substitution bugs this port's own end-to-end
    scaffold test caught and fixed before they shipped.
- `tests/validate.sh` gained a Codex-artifacts section (bash syntax on hook
  scripts, JSON parse on hooks/plugin/marketplace manifests, TOML parse +
  required-field check on the four agent TOMLs, and a check that the
  AGENTS.md fragment source never bakes in the scaffold-time-only markers).

### Degraded / dropped on Codex (loud, not silent — see docs/codex-port-notes.md)
- **AGENTS.md-reaches-subagents is doc-stated but empirically unverified** —
  every persona TOML also inlines the load-bearing protocol digest as a
  backstop, same mitigation the Cursor port used for its own (weaker) version
  of this same open question.
- **reviewer-route-gate's "lead-programmer must not spawn the reviewer
  directly" half is instruction-only** — no confirmed field exposes the
  *calling* agent's identity on `SubagentStart`, only the spawned agent's own
  `agent_id`/`agent_type`. The pending-review dispatch-block half is
  mechanical regardless.
- Per-agent **tool allowlist** (beyond `sandbox_mode`), **`maxTurns` caps**,
  and **`memory: project`** all degrade to instruction-only/file-convention,
  matching the Cursor port's equivalents. Agent-teams mode, the
  `TaskCompleted`/task-gate (Codex has no such event), and structured
  user-question prompts are dropped, same as Cursor.
- **No `--update` support for the Codex target** — matches the Cursor port's
  own scope; only fresh-scaffold and `--overwrite` are implemented.
- The reviewer ships `sandbox_mode = "workspace-write"`, not `read-only` —
  a deliberate deviation from this port's own spec, decided rather than left
  open: Codex's sandbox is a real OS-level filesystem restriction (unlike
  Cursor's IDE-level tool gate), so `read-only` would almost certainly block
  the reviewer's Bash-invoked PASS/FAIL marker write.

## [0.7.2] - 2026-07-14

### Changed
- **Renamed the `setup-personas` skill to `install-antislop`** (directory
  `skills/setup-personas/` -> `skills/install-antislop/`, frontmatter
  `name:` field, and every source/doc/hook reference to it, including the
  `<REAL_LAUNCH_COMMAND_FROM_SETUP_PERSONAS_STEP_*>` placeholder tokens,
  which are now `..._INSTALL_ANTISLOP_...`). The command moves from
  `/antislop:setup-personas` (bare `/setup-personas` on the no-plugin CLI
  route) to `/antislop:install-antislop` (bare `/install-antislop`).
  Pre-v0.7.2 CHANGELOG entries below still say `setup-personas` — that was
  the name at the time and is left as-is rather than rewritten.

### Fixed
- **`stop-gate.sh`'s pending-review flag no longer clobbers a `defer:`/`skip:`
  reason on a repeat `SubagentStop`.** A gated agent resumed multiple times
  for check-ins on one long-running unit (not just its final, genuinely
  finished stop) re-triggers `SubagentStop` each time, and the flag write at
  step 2.5 was an unconditional overwrite — so a `defer: <reason>` the main
  session had written into the flag (the documented escape hatch at step
  0.75) got wiped back to a bare `agent=...` timestamp on the very next
  check-in, forcing the same block/defer cycle to repeat on every resume of
  that unit. The flag write is now idempotent: it only creates the flag if
  one doesn't already exist, so a defer/skip reason survives later
  `SubagentStop`s from the same `agent_id`, while a genuinely new unit (new
  `agent_id`) still gets a fresh flag. Applied to both the Claude Code hook
  (`hooks/scripts/stop-gate.sh`) and the Cursor port
  (`adapters/cursor/hooks/scripts/stop-gate.sh`).

## [0.7.1] - 2026-07-13

### Fixed
- **The v0.6.4 "`--update` is a deterministic script" fix didn't actually
  reach every project.** Any project adapted before v0.6.4 (missing
  `persona-config.json`'s `substitutions`/`fileHashes`) still hard-failed
  `bin/cli.js --update` straight into the old LLM-driven full re-derivation —
  the exact 100K-token, ~15-minute flow the script was supposed to replace,
  and a broad condition (every pre-v0.6.4 project), not a rare edge case.
  `bin/cli.js --update` now auto-backfills both fields deterministically from
  whatever's already on disk (zero LLM cost): `substitutions.mattpocockSkills`
  is reverse-derived by diffing the plugin's own source persona files against
  the project's already-substituted copies (a generic per-line diff —
  handles both the `skills:` frontmatter cases and `lead-programmer.md`'s
  body-prose placeholders with one algorithm); `substitutions.graphMcpLaunch`/
  `arxivMcpLaunch` are reverse-parsed from the already-rendered `mcpServers:`
  block in `explorer.md`/`researcher.md`; `fileHashes` adopts current on-disk
  content as the trusted baseline (logged loudly, since this is a one-time
  transitional gap for anyone with genuine pre-existing hand-edits). A single
  file/slot that still can't be determined (e.g. prose reworded across
  several plugin versions) no longer aborts the whole run — it's now
  collected and reported per-file, non-fatally, with a specific remediation,
  while every other file still updates normally in the same run. New test
  coverage: `tests/cli-backfill.test.js`, wired into `tests/validate.sh`,
  round-trips the new derivation logic against the real shipped `agents/*.md`
  content.
- **Every product-facing nudge pointed at the expensive path anyway.**
  `hooks/scripts/session-start.sh`'s version-drift warning and
  `hooks/scripts/task-gate.sh`'s two legacy-marker messages all told users to
  run `/antislop:setup-personas --update` (the 568-line LLM skill,
  invoked directly, bypassing the script entirely) instead of
  `/antislop:update-antislop` (the cheap command). Repointed all three.
- `skills/setup-personas/SKILL.md`'s own `--update` handling (section 11) was
  descriptive ("you only land here when the script says to") rather than
  imperative, so a direct `/antislop:setup-personas --update` invocation had
  nothing actually forcing it to run the script first. Section 11 now runs
  `bin/cli.js --update` as its explicit first action and only proceeds
  further based on the specific exit condition.
- Split `SKILL.md`'s two largest, least-often-needed sections out of the
  always-loaded file: the section 10 sandboxed hook-verification probe
  script moved to `skills/setup-personas/hook-verification.md` (read only by
  the delegated subagent that actually runs it); the old section 11 manual
  re-derivation flow was replaced with a much shorter
  `skills/setup-personas/update-fallback.md` scoped to resolving the one
  specific gap `bin/cli.js --update` names, not a full re-adapt. `SKILL.md`
  itself shrank from 568 to 491 lines.
- Updated `commands/update-antislop.md` and `README.md`'s update section to
  describe the narrower fallback surface, and fixed two stale in-code error
  messages (`applyMattpocockSubs`/`applyMcpPlaceholder` in `bin/cli.js`) that
  told users to re-run the very flow that had just failed to derive their
  value, instead of pointing at manual resolution or `--wire-graph-mcp`/
  `--wire-arxiv-mcp`.

## [0.7.0] - 2026-07-13

### Added
- **Cursor port (MVP): the always-on subagent-orchestrator loop now ships for
  Cursor** alongside the existing Claude Code plugin, under a new self-contained
  `adapters/cursor/` tree (kept separate so none of the Claude-only artifacts
  change). Implements the spec's §5 MVP milestone from
  `docs/specs/codex-cursor-plugin.md` — the Codex half is deliberately NOT
  built here. Delivered:
  - **Four persona definitions** in Cursor's native format
    (`adapters/cursor/agents/{orchestrator,explorer,lead-programmer,reviewer}.md`)
    — markdown + `name`/`description`/`model`/`readonly` frontmatter. The
    persona *body* prose is ported faithfully from `agents/*.md`; only the
    frontmatter and platform-specific mechanics changed.
  - **Enforcement hooks** as `adapters/cursor/hooks/hooks.json` (`version: 1`,
    camelCase events `preToolUse`/`afterFileEdit`/`subagentStart`/`stop`/
    `subagentStop`) plus five scripts: protected-paths, graph-update,
    lint-on-edit, stop-gate, and reviewer-route-gate. Each script keeps the
    Claude version's decision logic and swaps in a thin Cursor payload-
    extraction preamble (project dir from `.workspace_roots[0]`,
    `subagent_type` for caller identity, `.loop_count` for the loop guard,
    `.conversation_id` for the baseline).
  - **The shared persona-protocol** as an `alwaysApply: true` Cursor rule
    (`adapters/cursor/rules/persona-protocol.mdc`).
  - **Plugin packaging** (`adapters/cursor/.cursor-plugin/{plugin.json,
    marketplace.json}`).
  - **Scaffolder support**: `bin/cli.js --target=cursor` scaffolds all of the
    above into a project's `.cursor/`, reusing the existing "merge, never
    clobber" discipline (hooks.json is deep-merged; `--overwrite` preserves the
    judgment-driven persona-config fields).
  - **`docs/cursor-port-notes.md`** documenting what ported cleanly, what
    degraded (per spec §2A/§2D), which §6 open questions were resolved vs. left
    as loud unverified assumptions, and what was explicitly dropped.
- `tests/validate.sh` gained a Cursor-artifacts section (JSON parse of the
  hooks/plugin/marketplace manifests, frontmatter check on the Cursor agents,
  bash syntax check on the Cursor hook scripts).

### Degraded / dropped on Cursor (loud, not silent — see cursor-port-notes.md)
- **Rule cascade into subagents is UNVERIFIED** (spec §6 open q #1). Because
  the protocol *is* the safety system, its load-bearing invariants (review
  ownership, structural-questions-to-explorer, FAIL cap, WIP sentinel) are
  inlined into each subagent body as a guaranteed-delivery backstop in addition
  to the alwaysApply rule.
- **reviewer-route-gate's "lead-programmer must not spawn the reviewer" half is
  instruction-only** — Cursor's `subagentStart` payload carries the spawn
  target but not the caller (spec §6 open q #5). The pending-review half (block
  the next gated dispatch while a unit awaits review) is still mechanical.
- Per-agent **tool allowlist** (beyond `readonly: true`), **maxTurns caps**,
  **per-agent MCP scoping** (graph goes project-wide), and **`memory: project`**
  all degrade to instruction-only / file-convention, matching spec §2A–§2E.
  Agent-teams mode, the `TaskCompleted`/task-gate, and structured
  user-question prompts are explicitly dropped (spec Tier 3).
- This Cursor pass intentionally does NOT do the spec §4 shared-body refactor
  (splitting `agents/*.md` into `*.body.md` + per-platform wrappers), so the
  Cursor persona bodies and hook logic are hand-ported copies — a
  duplication-drift risk that §4's architecture would remove once Codex also
  exists.

## [0.6.5] - 2026-07-13

### Changed
- **Trimmed token bloat across every always-loaded prompt file** — the
  persona bodies (`agents/*.md`), `templates/persona-protocol.md` (imported
  into every persona's and the main session's context via CLAUDE.md, every
  turn), `templates/protocol-digest.md` (re-injected on every resume/compact),
  `skills/coding-discipline/SKILL.md` (preloaded on most lead-programmer/
  reviewer turns), `skills/setup-personas/SKILL.md`, and
  `commands/start-feature-team.md`. Found via a dedicated review pass: the
  same rule or rationale was frequently stated 2-4 times (a comment, then
  body prose, then again in `persona-protocol.md` which is already in every
  persona's context) — cut the redundant restatements, kept the single
  clearest instance. Net ~111 lines removed across 10 files. Did not touch
  anything encoding an actual constraint, a non-obvious gotcha, or a
  confirmed-bug fix (frontmatter-first-bytes, `mcpServers` list-vs-map,
  empty-sentinel-bypass, SKILL.md section 10's regression tests, etc.) — those
  earned their length and stay as-is.

## [0.6.4] - 2026-07-13

### Changed
- **`--update` is now a deterministic script, not an LLM skill invocation.**
  `/antislop:update-antislop` and the npx bare route both now shell straight
  out to `bin/cli.js --update`, which regenerates each version-stamped file
  directly from the plugin's own source plus the substitution values
  recorded in `persona-config.json` at ADAPT time, and only touches a file
  once it's byte-identical to the last known-clean baseline. This was
  previously implemented as `skills/setup-personas/SKILL.md` section 11,
  which meant loading the entire ~530-line, multi-thousand-token skill file
  to do work that section 11 itself only needed ~40 lines of — every
  `--update` run paid for reading the whole fresh-install flow (persona
  wizard, third-party installs, MCP wiring, CLAUDE.md pruning, hook
  verification) it never executed. The common case (no local edits) now
  costs no meaningful tokens; a file only escalates to a *human* decision
  (never an LLM one) when it's genuinely diverged from a fresh copy, via new
  `--accept=<paths>`/`--keep=<paths>` flags (`=all` for both). `--keep`
  deliberately does not "rebase" a file's clean-baseline hash to the kept
  content — doing so would let a later version bump that happens to leave
  the upstream file unchanged silently overwrite the very customization
  `--keep` was asked to preserve; instead the file is re-flagged for a
  decision on every future drift, by design.
- `persona-config.schema.json` gained two fields backing the above:
  `substitutions` (the `mattpocockSkills` slot map, `graphMcpLaunch`,
  `arxivMcpLaunch` — the values ADAPT resolved, so a script can re-derive a
  byte-identical file without guessing at them) and `fileHashes` (the
  known-clean baseline per stamped file). `setup-personas` steps 3-6 now
  record both as they resolve each substitution. Projects adapted before
  this field existed fall back once to the old LLM-driven flow (now section
  11's sole remaining job), which backfills both fields so every later
  update runs through the script.
- Added `bin/cli.js --wire-graph-mcp` and `--wire-arxiv-mcp=<server-key>`:
  read a tool-generated project-wide `.mcp.json` entry, inline its launch
  command into `explorer.md`/`researcher.md`'s `mcpServers:` frontmatter,
  remove the project-wide entry, and record it in `persona-config.json`'s
  `substitutions` — mechanizing the copy/rescope half of `setup-personas`
  steps 4-5 (verifying the connection actually works is still a judgment
  call left to the LLM/human).

## [0.6.3] - 2026-07-13

### Added
- **`commands/update-antislop.md`**: dedicated `/antislop:update-antislop`
  command for plugin-installed projects — a named entry point into
  `skills/setup-personas/SKILL.md`'s section 11 (`--update` mode), instead of
  only being reachable via the `--update` flag on `/antislop:setup-personas`.
  `/antislop:setup-personas --update` still works identically; this is an
  additive alias, not a replacement. npx-scaffolded projects (which don't get
  project-local plugin commands) keep using bare `/setup-personas --update`.
  README, CONTRIBUTING.md, docs/design.md, templates/persona-protocol.md, and
  the bug report template now point at `/antislop:update-antislop` as the
  primary plugin-path instruction. Hardened after an Opus critic pass found
  two gaps: it now checks for `.claude/persona-config.json` first and stops
  with a clear "run `/antislop:setup-personas` instead" message on a
  never-adapted project, rather than delegating straight into section 11
  against a missing file; and it invokes the `/antislop:setup-personas` skill
  itself (letting Claude Code resolve the plugin-root path) instead of
  telling the agent to read `skills/setup-personas/SKILL.md` by a
  project-relative path, which doesn't resolve on a plugin install.

## [0.6.2] - 2026-07-13

### Added
- **`bin/install-deps.sh`**: idempotent installer for the two conditional
  third-party dependencies (Code Review Graph, mattpocock/skills). Skips
  whichever is already present (checks `code-review-graph` on `PATH`, and
  `~/.agents/.skill-lock.json` for a `mattpocock/skills` source entry), so
  it's safe to run repeatedly and works from either install path
  (marketplace or npx), not just the npx CLI. Supports `--only-graph` /
  `--only-mattpocock` to run a single step. Referenced from the README
  Requirements section.

### Changed
- `bin/cli.js`'s `--with-mattpocock` and `--with-graph` flags now delegate
  to `install-deps.sh` instead of duplicating the pipx/npx install calls
  inline, so re-running them no longer unconditionally reinstalls/reopens
  the picker when the dependency is already satisfied.

## [0.6.1] - 2026-07-13

### Fixed
- **No persona had `SendMessage` in its `tools:` list** (#9), so in
  agent-teams mode a named teammate's `idle_notification` — a lifecycle
  signal only, never a report payload — was the team lead's only signal that
  a teammate was done, and its only lever to check further was re-invoking
  `Agent` with the teammate's existing name. That doesn't resume the
  teammate; it silently spawns an unrelated `<name>-2` sibling, so the
  original teammate's actual report never reached the lead through any
  channel its tools exposed. Added `SendMessage` to `orchestrator.md`,
  `lead-programmer.md`, `hivemind.md`, `repo-historian.md`, `reviewer.md`,
  `explorer.md`, and `researcher.md.tmpl`'s `tools:` lines, and documented
  both directions of the fix: `orchestrator.md` and
  `commands/start-feature-team.md` now tell the lead to `SendMessage` an
  idle teammate by name to resume/retrieve its report instead of
  re-invoking `Agent`; `lead-programmer.md`'s ready-for-review handoff and
  `templates/persona-protocol.md`'s agent-teams section now tell a teammate
  to push its report to the lead via `SendMessage` on finishing a unit,
  since plain turn-text isn't visible to other agents. Not a duplicate of
  #5 (`TaskStop`/`TaskOutput` for subagent-orchestrator-mode liveness) or #8
  (same "fresh dispatch instead of resume" symptom, but scoped to
  backgrounded-Bash races in subagent-orchestrator mode) — this is the
  agent-teams-mode named-teammate resume path specifically.
- `package.json`'s version had drifted behind `.claude-plugin/plugin.json`
  since the 0.6.0 release (stuck at 0.5.5) — resynced both to 0.6.1.

## [0.6.0] - 2026-07-13

**Upgrade caveat (read first if you have an adapted project):** the PASS
marker format changed (v1 → v2, see below) and `task-gate.sh` now enforces
it. A project whose copied `agents/reviewer.md` predates this version still
writes the old bare `touch` marker. **A two-week grace period softens the
cutover**, through 2026-07-27: until then, a legacy marker gets a loud
warning (logged to `.claude/review-audit.log`) but is still allowed to
complete; on or after 2026-07-27, `task-gate.sh` BLOCKS it unconditionally at
`TaskCompleted`. Run `/antislop:setup-personas --update` before that date to
refresh the copied persona files and avoid the block.

### Added
- **PASS marker format v2** (`hooks/scripts/task-gate.sh`,
  `agents/reviewer.md`, `commands/start-feature-team.md`,
  `templates/persona-protocol.md`): the reviewer (and the no-reviewer
  fallback lead) now write `PASS <task-id> <UTC ISO-8601 timestamp> criteria:
  <acceptance-criteria command(s) run>` as the marker's first line via
  `printf`, instead of a bare `touch`. `task-gate.sh` validates the format
  and content, not just existence, and logs accepted markers to the new
  `.claude/review-audit.log`. A malformed/legacy marker is rejected with an
  instructive block message naming the exact `printf` command and pointing
  at `--update` as the likely remedy — see the upgrade caveat above.
  **Two-week grace period:** before 2026-07-27, a legacy marker is warned
  about (`legacy-marker-grace-period-warning` in `.claude/review-audit.log`)
  but still allowed; on or after that date the rejection above is
  unconditional. One-time softening of this v1→v2 cutover, not a standing
  feature.
- **Pending-review gate** (`hooks/scripts/stop-gate.sh`,
  `hooks/scripts/reviewer-route-gate.sh`): the default (subagent-orchestrator)
  mode gains its first mechanical backstop for "done = reviewer PASS,"
  mirroring what `TaskCompleted` already enforced in agent-teams mode. A
  gated agent's un-reviewed `SubagentStop` (not honoring a WIP sentinel)
  writes `.claude/.pending-review.<agent_id>`; a reviewer's own stop clears
  all such flags and logs to `.claude/review-audit.log`. While a flag stands,
  `stop-gate.sh` blocks main-session turn-end and
  `reviewer-route-gate.sh` blocks dispatching another gated-agent unit,
  with a `defer:`/`skip:` escape hatch mirroring the existing WIP-sentinel
  pattern. Honest limit: this cannot force the orchestrator's next action —
  it blocks turn-end/dispatch and leaves an audit trail, same as the
  sentinel; `rm` via Bash remains possible.
- **`reviewed-path-gate.sh`** (new `PreToolUse`/`Bash` hook): gates Bash
  writes to `.claude/reviewed/` by caller `agent_type` (reviewer allowed;
  lead-programmer and other writer personas blocked; main session allowed
  only under the documented no-reviewer fallback). Built and scoped against
  an empirically-probed payload shape (`docs/experiments/2026-07-probe-hook-payloads.md`)
  — its known attribution limits (a `cat`-of-a-marker is collateral-blocked;
  a sufficiently obfuscated write can dodge the string match, in which case
  `task-gate.sh`'s content validation is the second layer) are recorded in
  README's "Known limitations."
- **`hivemind` and `milestone-auditor` gain orchestrator-decided Opus|Fable
  dispatch routing** (`agents/orchestrator.md`'s "Per-unit model routing"
  section, new `### Opus|Fable routing for hivemind and milestone-auditor`
  subsection): `hivemind` dispatches on `fable` only when scope is already
  enumerated, the change rides existing seams, and no interrogation is
  needed (all three, conjunctively); `milestone-auditor` dispatches on
  `fable` only when the milestone was mechanical end-to-end (every unit
  `haiku`-tagged, no first-pass FAIL, no human challenge at the pre-audit
  checkpoint). Frontmatter `model: opus` stays the default for both —
  fable is per-dispatch only, never the standing tier. **Cost framing,
  honestly:** this is a routing heuristic, not a structural saving — worst
  case is unchanged from today (both personas can still run on Opus every
  time); the common case is cheaper only when the orchestrator's heuristic
  actually routes well-scoped work to Fable. A wrong-cheap dispatch
  escalates to `opus` on retry, mirroring the existing haiku-unit
  escalation rule.
- **Pre-audit human-grilling checkpoint** (`agents/orchestrator.md`'s
  "Milestone audit gate" section): before every `milestone-auditor`
  dispatch, the orchestrator now fetches the plan's Goal/assumptions/Open
  Questions and surfaces them to the human via `AskUserQuestion` as a quick
  confirm/challenge pass. A material human challenge routes back to
  `hivemind` for a re-plan instead of spending an Opus audit run on an
  already-invalidated plan; a clean checkpoint still requires the full
  audit — it is not a substitute for it.
- **Durable FAIL record** (`agents/reviewer.md`, `templates/persona-protocol.md`):
  on a FAIL verdict the reviewer now also writes
  `.claude/reviewed/<task-id>.fail` (defect list + timestamp, both modes) —
  not for any hook gate (none needed changing), but as a standing warning
  for a future `hivemind` or orchestrator spawn with no memory of this
  session. `agents/orchestrator.md`'s per-unit and Opus|Fable routing rules
  both treat an existing `.fail` record as a hard disqualifier for
  haiku/fable dispatch on that unit; `agents/hivemind.md` checks for one
  before retagging or re-scoping.

### Changed
- **`planner` renamed `hivemind` repo-wide** (display name "HiveMind" in
  unbackticked README prose only; the machine-facing slug stays lowercase
  everywhere else): `agents/planner.md` → `agents/hivemind.md`, every
  routing-table/prose/eval-variant reference, `bin/cli.js`'s
  `OPTIONAL_PERSONAS`/wizard labels, `templates/persona-config.schema.json`,
  `templates/persona-protocol.md`, `templates/researcher.md.tmpl`,
  `commands/start-feature-team.md`, `skills/setup-personas/SKILL.md`,
  `tests/validate.sh`, `eval/harness/scaffold.sh`, and
  `.claude-plugin/plugin.json`'s description. `bin/cli.js --personas=` and
  the `--overwrite`-reuse-selection path both accept the legacy `planner`
  token, map it forward to `hivemind`, and print a deprecation note instead
  of silently dropping it (the pre-rename intersection filter would have
  dropped an unrecognized token with no error). `skills/setup-personas/SKILL.md`
  section 11 (`--update` mode) gained an explicit migration rule: a project
  whose recorded `personaSelection` still says `planner` gets its copied
  agent file renamed/re-derived, its `personaSelection` rewritten, and the
  migration reported. `milestone-auditor` was NOT folded into `hivemind` —
  it stays a separate, memory-less persona; its deliberate absence of a
  `memory:` field (fresh-eyes isolation) is unchanged.
- README's "Cost" section reworded for the dual-model routing above,
  honestly: the smaller-standing-roster savings argument belonged to a fold
  that was proposed and explicitly rejected (see Open Questions in the
  source plan) and does not appear here in any form — `hivemind`,
  `reviewer`, and `milestone-auditor` all still DEFAULT to the pricier tier
  and remain the real spend drivers; the cheaper model is an
  orchestrator-routed discount on top, not a lowered baseline.
- README's orchestrator-drift-surface bullet updated: the main session is
  still deliberately uncapped, but the pending-review gate above gives it
  its first mechanical backstop — "biggest open drift surface" becomes
  "partially closed," not fully closed.

### Reviewed, not changed
- lead-programmer's TDD-first mandate was reviewed for a conditional
  (haiku-tagged-step / no-reviewer-project) carve-out and deliberately kept
  **unconditional**, exactly as written before this release
  (`agents/lead-programmer.md` and its eval-variant twin are untouched) —
  recorded here so the question isn't re-litigated from silence.

## [0.5.5] - 2026-07-13

### Added
- `agents/planner.md`: plan steps now carry a `Suggested model:
  haiku|sonnet` tag (mechanical/low-judgment work → haiku, anything needing
  design judgment, cross-file reasoning, or hard-bug diagnosis → sonnet,
  default to sonnet when unsure), carried unchanged through `to-issues` into
  each unit.
- `agents/orchestrator.md`: new "Per-unit model routing" section — reads a
  unit's `Suggested model` tag and passes it as the dispatch's `model`
  parameter when spawning `lead-programmer`, relying on Claude Code's
  documented per-invocation model override (env var > per-call param >
  frontmatter); omitted tags fall back to lead-programmer's own `model:
  sonnet` default. Added an escalation rule: a haiku-run unit that FAILs
  review re-dispatches on sonnet rather than haiku again, still counting
  against the existing 2-FAIL cap.

## [0.5.4] - 2026-07-12

### Fixed
- `skills/setup-personas/SKILL.md` step 3: mattpocock skill substitution no
  longer trusts hardcoded assumed names (`to-issues`, `diagnose`) — it now
  resolves each `<MATTPOCOCK:*>` placeholder from the actually-installed
  skill's discovered `name:` frontmatter (the real names are `to-tickets`
  and `diagnosing-bugs`), with a new step 3b fail-fast check right after
  substitution. (#1)
- `skills/setup-personas/SKILL.md` step 12: added a mandatory placeholder
  sweep (`grep -rEn '<[A-Z0-9_]+(:[a-zA-Z0-9_-]+)?>' ...`) that must return
  zero matches before the skill can report an adapt run done. (#2)
- `skills/setup-personas/SKILL.md` step 6: `testAndLintCommand` is now run
  once against the clean tree before being written into
  `persona-config.json`; a failing command is surfaced to the human as an
  explicit choice instead of silently becoming a permanently-red stop-gate.
  (#3)
- `hooks/scripts/stop-gate.sh`: `gatedAgents` scoping now also applies to
  the main-session `Stop` event (previously only `SubagentStop`), keyed off
  `settings.json`'s configured main agent. Removes redundant WIP-sentinel
  churn on every orchestrator turn-end while a gated subagent is mid-flight.
  (#4)
- `agents/explorer.md`, `templates/researcher.md.tmpl`: fixed `mcpServers`
  frontmatter from an invalid flat map to the correct list-of-single-key-
  dicts-with-`type:` schema — the flat form silently failed to connect,
  falling back to grep/WebSearch with no visible error anywhere.
  `setup-personas` steps 4-5 now require the verification query's answer to
  self-report MCP-derived vs. fallback-derived provenance, since a
  plausible-looking answer isn't proof the connection is live. (#7)
- `agents/orchestrator.md`: granted `TaskStop`/`TaskOutput` (previously
  missing from its `tools:` allowlist, which replaces rather than extends
  the inherited toolset) plus a new "Managing a long-running background
  dispatch" section instructing it to poll via `TaskOutput(block=false)`
  before ever reaching for `TaskStop`. Root-cause investigation found the
  originally-reported harness gap (no cancel/liveness primitive for a
  background Agent task) was already closed upstream as of Claude Code
  2.1.187; the actual cause of the reported session failure was this
  missing tool grant. (#5)

### Added
- `skills/setup-personas/SKILL.md` new section 0.5: when
  `.claude/persona-config.json` already exists and the invocation isn't
  `--update`, the skill now runs an explicit `AskUserQuestion` decision
  tree (resume / patch gaps only / full restart) instead of silently
  falling through to a fresh 12-section run. (#6)
- `templates/researcher.md.tmpl`: added a `Fallback` self-report bullet
  mirroring `explorer.md`'s existing one, so a broken arXiv MCP connection
  has a chance to be reported rather than silently absorbed by
  `WebFetch`/`WebSearch`.

## [0.5.3] - 2026-07-12

### Added
- `bin/cli.js` gained an `--overwrite` flag: re-copies agents/hooks/skills/
  protocol unconditionally even over an existing install, instead of always
  refusing (previously the only path forward was the LLM-driven
  `/setup-personas --update` diff flow). Preserves `persona-config.json`'s
  judgment-driven fields (`testAndLintCommand`, `protectedPaths`, etc.)
  exactly as recorded — only `personaSelection` and `pluginVersion` refresh.
  With no `--personas=`/`--yes` alongside it, reuses the project's
  already-recorded persona selection rather than silently changing which
  personas are installed.

## [0.5.2] - 2026-07-12

### Added
- `templates/persona-protocol.md` gained two cross-cutting rules, both
  proposed by `persona-improver` (`~/claude_trace`) from a real telemetry
  review of production usage, not written on assumption:
  - A name-collision warning: Claude Code's built-in `Explore` subagent can
    silently shadow this project's own `explorer` persona via
    description-based auto-delegation, since the built-in has no Code
    Review Graph MCP access and falls back to weaker grep-derived answers.
    Personas should spawn `explorer` by name, not rely on auto-delegation.
  - A "scope Bash output before it enters context" rule — pipe verbose
    commands through `head`/`tail`/`grep`/quiet flags before the output
    lands in context, rather than after.
  Both findings and patches are recorded in
  `~/claude_trace/.scratch/telemetry-review/telemetry_review_20260712_052612.md`
  and `~/otel/improvements.duckdb`.

## [0.5.1] - 2026-07-11

### Changed
- `lead-programmer` gained `maxTurns: 30` (previously uncapped — the last
  cost-bounding gap noted in 0.2.0's `maxTurns` rollout). `reviewer`'s
  verdict output contract was rewritten to be strictly terse — verdict-only
  final message, no restated context/summary. Both changes were validated
  against a real, controlled pilot (N=5 reps each vs. a matching N=5
  baseline) before shipping, not applied on assumption: maxTurns cap cut
  cost -10.4%/turns -38.1%/wall -15.4%; the terse contract cut cost
  -17.7%/turns -42.9%/wall -20.1%. Neither regressed the pilot's
  independent defect-catch check (18/18 held across the full pilot,
  including both these variants) — see `docs/experiments/pilot-2026-07-11.md`
  for the full experiment log and the `eval/` harness that produced it.

## [0.5.0] - 2026-07-11

### Changed
- Renamed the plugin from `seb-personas` to `antislop` — package name
  (`package.json`), CLI bin name, plugin id (`.claude-plugin/plugin.json`,
  `marketplace.json`), skill-namespace prefix
  (`seb-personas:coding-discipline` → `antislop:coding-discipline`), and all
  prose references across `README.md`, `CONTRIBUTING.md`, the bug report
  template, `setup-personas/SKILL.md`, `session-start.sh`, `validate.sh`,
  and `bin/cli.js`'s runtime strings and version-stamp comment format.
  Directory path (`~/seb_claude_setup`) intentionally left unchanged — this
  is an identity rename, not a relocation, so `~/claude_trace`'s
  `persona-improver.md`/`protected-paths.sh` references to that path still
  resolve.

## [0.4.2] - 2026-07-10

### Fixed
- `bin/cli.js`'s `copyStamped()` and `setup-personas/SKILL.md` step 2 both
  prepended the `<!-- seb-personas vX.Y.Z ... -->` version-stamp comment
  *before* the frontmatter's opening `---`. Confirmed via a live probe
  (`AWS_Learning`) that Claude Code's subagent discovery requires the file
  to start with `---` as its very first bytes — a leading comment silently
  breaks discovery, so every copied persona (`orchestrator`, `planner`,
  etc.) never registered as an invocable agent type, while a comment-free
  probe file worked fine. The stamp now lands immediately after the closing
  `---` in both the CLI and the skill instructions. Projects already
  scaffolded before this fix have the broken layout in their existing
  `.claude/agents/*.md` files and need those files' leading comment moved
  after the frontmatter (or re-run `setup-personas`/the CLI) to pick up the
  fix.

## [0.4.1] - 2026-07-10

Prompted by walking a real project (`AWS_Learning_Sim`) through install and
catching drift between this repo's design assumptions and how its two
third-party dependencies actually behave today.

### Added
- `seb-personas-setup` runnable npm package (`package.json` + `bin/cli.js`,
  `"private": true` — not published to the npm registry, clone + run via
  `npx /path/to/clone`): scaffolds the mechanical half of ADAPT
  (`.claude/agents/`, hooks, settings.json merge, protocol/digest copy,
  CLAUDE.md wiring, `.gitignore`), replacing `/plugin marketplace add` +
  `/plugin install` with one `npx` call for the file-scaffolding part (same
  clone/collaborator/git-auth prerequisites still apply). Deliberately stops
  short of the judgment-driven half (repo-scan for test/lint commands,
  graph/MCP wiring, hook verification) — copies `setup-personas`/
  `coding-discipline` in project-scoped and tells the user to run
  `/setup-personas` next to finish. Refuses to run over an existing
  `persona-config.json` rather than risk clobbering local edits. Also
  optionally launches the `mattpocock/skills` and `code-review-graph`
  installers itself (`--with-mattpocock`/`--with-graph`, inherited stdio so
  their own interactive prompts work normally) — it stops short of the
  `.mcp.json`→`explorer.md` rescoping (see Fixed below), leaving that to
  `/setup-personas` step 4 since it needs to inspect what the installer
  actually wrote, not a guessed schema.

### Fixed
- README's "real install" instructions used a generic `<owner>/<repo>`
  placeholder and a hardcoded local `~/seb_claude_setup` path in the
  `--plugin-dir` example; now names the actual GitHub slug
  (`Storreslara/My_Claude_Stuff`, which does not match the local clone
  directory name) and generalizes the local path.
- `setup-personas/SKILL.md` step 3: `npx skills@latest add mattpocock/skills`
  opens an interactive terminal picker with no documented non-interactive
  mode. The ADAPT skill previously had the agent attempt to drive this
  itself, which can hang or silently take defaults in a non-interactive
  shell and leave stale `<MATTPOCOCK:*>` placeholders with no error
  surfaced. Now the agent tells the human which skills to pick and asks
  them to run it, then verifies the installed skill list itself afterward.
- `explorer.md` and `setup-personas/SKILL.md` step 4 assumed the Code Review
  Graph installs as a bare-named project skill queried conversationally. Its
  real current install (`code-review-graph install --platform claude-code`)
  is an MCP server that registers itself PROJECT-WIDE in `.mcp.json` by
  default (every persona would inherit it — the exact context-bloat problem
  this system was designed to avoid) plus three unrelated build-graph/
  review-delta/review-pr workflow skills. `explorer.md` now carries its own
  scoped `mcpServers:` frontmatter (the same trick `researcher.md` uses for
  its arXiv MCP) and step 4 explicitly re-scopes the connection there
  instead of leaving the tool's project-wide registration in place.

## [0.4.0] - 2026-07-09

### Added
- `milestone-auditor` persona: an adversarial auditor of the *plan*, not the
  code — runs at milestone boundaries once every unit in it has already
  reviewer-PASSed, hunting for premise gaps and goal drift the reviewer
  structurally can't see. No PASS/FAIL, no override authority, no Write/Edit
  — only a findings list relayed to the human. Wired into README, the
  `persona-config` schema, and `setup-personas`'s selection/placeholder-
  substitution/mattpocock-skill steps.
- `orchestrator.md`: a Plan Mode gate. The harness's built-in Plan Mode ships
  its own Explore/Plan workflow that silently overrides the persona routing
  table and bypasses the Writer/Reviewer split for the whole turn; the
  orchestrator now recognizes this, exits Plan Mode, and re-routes through
  the normal pipeline instead.

### Fixed
- `commands/start-feature-team.md`: closed several gaps found in review —
  the `impl:<slug>` task-naming convention the `TaskCompleted` gate depends
  on was never actually instructed; the no-reviewer/crashed-reviewer path
  could deadlock the task list permanently; the reviewer was never told the
  exact task id needed for its PASS marker to match; FAIL routing didn't
  reference the shared protocol's 2-FAIL cap; the explorer-teammate
  framing contradicted the file's own header comment about subagent
  spawning; the native-plan-approval gate was unverifiable and is now
  secondary to the always-available prose rule.

### Changed
- Trimmed redundant/restated prose in `orchestrator.md` and
  `lead-programmer.md` (behavior unchanged, token cost per spawn reduced).

## [0.3.0] - 2026-07-09

Behavioral-drift hardening, prompted by an audit of which shared-protocol
rules were mechanically enforced vs. instruction-only, reviewed and
reprioritized by a second model pass.

### Added
- `templates/protocol-digest.md`: a short (~15-line) reminder of the
  highest-drift-risk rules (explorer routing, review ownership, the 2-FAIL
  cap, WIP sentinel legitimacy, the memory-grant caveat). `setup-personas`
  copies it to `.claude/protocol-digest.md`, version-stamped like
  `persona-protocol.md`, but does NOT import it into CLAUDE.md.
- `session-start.sh` now re-injects that digest via `additionalContext`, but
  only when the hook's `source` field is `resume` or `compact` — never
  `startup`/`clear`, where the full protocol is already freshly in context.
  This targets the exact moments a long-running session (the orchestrator's
  uncapped main session especially) is most likely to have summarized the
  protocol away. Mechanical timing of when the rules reappear, not more
  static prose to hope survives compaction.
- `hooks/scripts/reviewer-route-gate.sh`: a `PreToolUse` hook (matcher
  `Agent`) mechanically blocking lead-programmer from spawning the reviewer
  directly, closing the payload-attribution question this same section
  previously deferred (see below). Confirmed empirically, not assumed: a
  nested `Agent`-tool call's `PreToolUse` payload carries the calling
  subagent's `agent_type`/`agent_id` alongside the call's own
  `tool_input.subagent_type`, the same attribution `stop-gate.sh` already
  relies on for `SubagentStop`. Registered in `hooks.json` alongside
  `protected-paths.sh`. Only covers a direct `Agent`-tool spawn attempt, not
  `SendMessage` to an existing reviewer teammate in agent-teams mode — a
  different tool with a different payload shape, out of scope here.

### Changed
- `lead-programmer.md`: `tdd` and `diagnose` moved out of the `skills:`
  frontmatter (which preloads a skill's full body into every spawn
  regardless of whether the task needs it) and are now invoked on demand via
  the `Skill` tool instead — the body's "TDD-first" bullet is the trigger.
  `coding-discipline` stays preloaded (small, applies to every task). This
  was the largest identified per-spawn token cost on the system's
  highest-frequency persona; a one-line fix doesn't need the full TDD/diagnose
  choreography resident before it's asked for. The review-ownership bullet is
  now one sentence instead of six lines, since `reviewer-route-gate.sh` (see
  Added) backs it mechanically instead of by instruction alone. A
  maintainer-facing comment explaining the old `skills:`/`tools:` rationale
  was cut from the body (see this entry instead) now that the rationale it
  described no longer applies. Added a short "keep memory bounded" bullet
  (index file + topic files + periodic pruning) since `memory: project` notes
  otherwise accumulate with nothing pruning them.
- `setup-personas` step 3's placeholder-substitution instructions updated:
  `lead-programmer.md`'s `<MATTPOCOCK:tdd>`/`<MATTPOCOCK:diagnose>`
  placeholders now live in its body prose instead of its `skills:`
  frontmatter (per the change above); `planner.md`/`repo-historian.md` are
  unaffected. Step 10's hook-verification list gained a
  `reviewer-route-gate.sh` dry-run check matching the pattern used for the
  other hooks.
- The WIP sentinel (`.claude/wip-handoff.<agent-id>`) now requires non-empty
  content. A bare `touch` used to bypass the stop-gate silently and
  invisibly; `stop-gate.sh` now rejects empty sentinels (deletes but doesn't
  honor them, falling through to the normal check) and logs the stated
  reason plus a timestamp to `.claude/wip-audit.log` before honoring a valid
  one. Closes a silent escape hatch from the system's one blocking gate.
  `.claude/wip-audit.log` is gitignored by `setup-personas` like the other
  runtime-only files.

### Confirmed unchanged / deliberately deferred
- The payload-attribution probe from this section's earlier draft is
  resolved (see `reviewer-route-gate.sh` under Added) — `PreToolUse` does
  carry caller `agent_type`. That unblocks a spawn-matrix hook for review
  ownership (shipped) but a per-persona write-path allowlist is a separate,
  larger follow-up not attempted here.
- The 2-FAIL cap stays instruction-only in subagent-orchestrator mode for
  now; the proposed fix (reviewer writes a `.fail` marker mirroring the
  existing PASS-marker pattern) needs a stable per-unit key that
  subagent-orchestrator mode doesn't currently have.
- No `maxTurns` cap was added to `lead-programmer` yet, despite being the
  other uncapped, long-running persona alongside the orchestrator.

## [0.2.1] - 2026-07-04

### Fixed
- The orchestrator relayed the planner's "Open Questions" as plain
  conversational text with no structured mechanism, even though it runs as
  the main session (not a subagent) and can actually use `AskUserQuestion`.
  Confirmed via docs that subagents (including the planner itself) can never
  use `AskUserQuestion` regardless of tools list — this was the correct
  place to wire it in, and wasn't. Added `AskUserQuestion` to
  `orchestrator.md`'s tools and updated its relay instruction to use it for
  questions that reduce to discrete choices.

### Confirmed unchanged (a deliberate choice, not an oversight)
- `planner.md`'s grill-me trigger stays gated on "for any non-trivial task"
  rather than becoming unconditional — the orchestrator's routing table
  already filters out trivial work before it reaches the planner, so the
  gate is mostly redundant in practice but intentionally left as a second
  line of defense.

## [0.2.0] - 2026-07-04

Bug fixes plus a modularity/update-mechanism rebuild, prompted by a
follow-up review that read the shipped files fresh and asked two questions:
how to make the system more modular, and what's still missing.

### Fixed
- `task-gate.sh` never checked for `.claude/persona-config.json` and nothing
  ever created `.claude/reviewed/`, so the reviewer's PASS-marker `touch`
  would fail on the very first agent-teams completion. Now guarded on config
  presence, and `setup-personas` pre-creates the directory.
- `protected-paths.sh` case-matched project-root-relative glob patterns
  against typically-absolute file paths, so directory-anchored patterns
  (e.g. `supabase/migrations/*`) never matched anything. Paths are now
  normalized against `CLAUDE_PROJECT_DIR` before matching.
- `graph-update.sh` and `lint-on-edit.sh` interpolated the (untrusted) edited
  file path into a string passed to `eval`, allowing command injection via a
  crafted filename. Both now pass the file path as a positional parameter to
  `bash -c` instead.
- All five hook scripts assumed the working directory was the project root;
  they now anchor to `${CLAUDE_PROJECT_DIR:-.}` explicitly.
- `agent_id`/`task_id` values from hook JSON payloads are now sanitized
  before being used to build filesystem paths.
- `stop-gate.sh`'s `SubagentStop` scoping moved from a hardcoded
  `lead-programmer` matcher in `hooks.json` to a config-driven `gatedAgents`
  list in `persona-config.json` (confirmed empirically that the
  `SubagentStop` payload carries `agent_type`), so adding a future
  code-writing persona is a config edit, not a plugin file edit.
- `stop-gate.sh` now also checks whether `HEAD` moved since the session's
  baseline commit (recorded by the new `session-start.sh`), closing a gap
  where a lead-programmer that commits per-step (clean tree at handoff) would
  otherwise never actually trigger the check.
- `planner.md`, `lead-programmer.md`, and `reviewer.md` were missing `Skill`
  in their tools list, so they silently lost their preloaded skills
  (grill-me/to-issues, tdd/diagnose/coding-discipline, coding-discipline
  respectively) when run as agent-teams teammates. `repo-historian.md` had
  the same gap and is fixed too.

### Added
- Persona opt-out: `orchestrator`, `explorer`, `lead-programmer` are the
  minimum viable loop; `planner`, `repo-historian`, `reviewer`, `researcher`
  are now selected per-project by `setup-personas`' persona-selection wizard.
  Cross-references to optional personas are phrased conditionally throughout
  so skipping one degrades gracefully instead of hard-erroring. Skipping
  `reviewer` requires an explicit typed confirmation.
- Version-stamp comments on every ADAPT-copied file, plus a `--update` mode
  in `setup-personas` that re-syncs an already-adapted project against a
  newer plugin version — diffing before overwriting, never silently
  clobbering a local edit.
- A `SessionStart` hook (`session-start.sh`) that warns when a project's
  stamped plugin version is behind the installed plugin's current version.
- A 2-FAIL cap on the reviewer FAIL→fix→re-review loop — the orchestrator
  escalates to the user instead of re-delegating a third time.
- `maxTurns: 30` on `planner.md` and `reviewer.md` (the two Opus-tier
  personas), matching the cost-bounding pattern already used by
  `explorer.md`'s `maxTurns: 10`.
- `tests/validate.sh` + a GitHub Actions workflow validating the plugin's own
  files (bash syntax, JSON validity, agent frontmatter, cross-reference
  consistency).
- `CONTRIBUTING.md` and a bug-report issue template.
- README sections: removing/uninstalling, adding your own persona, and a
  cost-guidance paragraph.

## [0.1.0] - 2026-07-03

Initial release. Six-persona system (orchestrator + explorer/planner/
lead-programmer/repo-historian/reviewer as plugin agents, researcher as a
project-scoped template), coding-discipline skill, enforcement hooks, and the
setup-personas ADAPT skill. Built through two adversarial-critique passes and
one empirical smoke test confirming plugin agents are namespaced and the
mandatory agent-copy fix this required.
