# context-guard: a clickable handoff button (mod suite v3)

Date: 2026-11-23. Status: draft for owner approval. Supersedes the keybinding route of
`docs/plans/2026-11-23-mod-suite-v2.md` (v2-keybind-doc and S1 are marked superseded there). The owner's seven steps
(relayed by the coordinator, 2026-11-23) are the requirements; owner decisions: the plugin lives in `context-guard/`
in this repo with its own manifest, launched with `--plugin-dir`; antislop's typed handoff (`commands/handoff-clear.md`,
`session-start.sh` Job 9, `.claude/handoff/next.md`) stays as the fallback; the new store is
`~/.claude/handoffs/<project-key>/`.

## Goal

- G1. An `AbovePrompt` band shows one button, **New session with handoff** (hotkey `1`). (Fresh session dropped 2026-11-23.)
- G2. Pressing 1 writes a handoff (summary fork, 90 s cap, git-facts-only when degraded), arms it, then clears.
- G3. The next session after a clear receives the armed handoff once (`consume-handoff.sh`).
- G4. One `/clear` never loads both the antislop `next.md` and a context-guard generation.
- G5. `/handoff` writes one by hand (`/handoff disarm` cancels). Threshold auto-write: DROPPED (D10).
- G6. The handoff is the document in `docs/plans/context-guard/handoff-example.md`: code-collected facts plus a
  validated model summary, under the injection budget (cg-handoff-doc, D9). This is the main effort.

## What the investigation found (2026-11-23)

- **Function hooks are early access, off by default.** The reference README (code-modernization `hooks/README.md`,
  "Live progress pane") says to start with `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`; the variable is in the 2.1.330
  binary's env list. Without it the module never loads; the `SessionStart` command hook still runs.
- **API names exist in 2.1.330** (read from the binary's call table, not from docs): `command.run`, `prompt.fill`,
  `ui.toast`, `ui.render`, `session.measure`, `session.usage`, `model.fork`, `model.complete`, `command.register`,
  `store.get/set`, `fs.read/write`, `clock.after`.
  - `$.command.run` is a **call** (`command:{run:Ca("command.run",…)}`) with one guard: it refuses when called from a
    `command.run` hook holding the turn. Built-in hooks match `command.run` with `command: ["clear","resume"]`. Whether
    a call from `onPress` really clears the live session is unproven: S2.
  - `$.model.fork({ prompt, effort? })` forks the main thread with tools denied ("A model fork cannot use tools") and
    answers `{ isAnswered, text }` or `{ isAnswered: false, reason }`, e.g. `nothing-to-fork` before the first reply.
    No timeout argument was found; the 90 s cap is a race against `$.clock.after(90000)`.
  - `session.measure` is an **event** with fields `context`, `rateLimits`, `cost`, `changed`; the shape of `context`
    (tokens, percent, window) is unknown: S2.
- **Clicking needs the fullscreen renderer.** The binary's tip reads "Try the fullscreen renderer for flicker-free
  output and mouse support · /tui fullscreen" (or `CLAUDE_CODE_NO_FLICKER=1`). The reference README: band hotkeys work
  "from an empty prompt"; buttons are "pressed by clicking". Under the classic renderer the button is drawn but not
  clickable: press `1` with an empty prompt. S2 confirms both.
- **Tooling.** `claude plugin test <dir>` runs every `*.test.ts(x)` with the engine's own kit (`claude-code/testing`,
  `$`, `on`, `mock.clock`); it ran code-modernization's 143 tests offline in 3.6 s. `claude plugin validate <dir>`
  parses `modules` and rejects a syntax error in `register.tsx` or a missing module file (prototype, scratchpad).
  Runtimes: `node` v26 only (no bun, deno); no npm dependency is added. Shell tests run with `bash`.
- **Settings.** Plugin options are `userConfig` in `.claude-plugin/plugin.json` (code-modernization), set in `/config`
  or `pluginConfigs`; `register(on, raw)` receives them.
- **Registries.** `tests/trust-model-bijection.test.js` reads `hooks/scripts/*.sh` and il-8 reads `hooks/hooks.json`, both
  antislop's own; `context-guard/hooks/consume-handoff.sh` is a separate plugin's hook, so no trust-model row and no
  `GATES` entry apply. No `fileHashes` (antislop-shipped files only). `package.json` `files` omits `context-guard/`, so
  npm never ships it; constitution P3 and `version-stamp-check.sh` watch only `.claude-plugin/plugin.json`, so
  `context-guard/.claude-plugin/plugin.json` carries its own `0.1.0` and antislop is not bumped. `tests/validate.sh`
  does not see `context-guard/`; cg-scaffold wires it in.

## Decisions

1. **Layout.** `context-guard/.claude-plugin/plugin.json` (name `context-guard`, version `0.1.0`, `userConfig`),
   `context-guard/hooks/hooks.json` (`"modules": ["./register.tsx"]`, plus `SessionStart` matcher `clear` running
   `bash "${CLAUDE_PLUGIN_ROOT}/hooks/consume-handoff.sh"`), `context-guard/README.md`, `context-guard/CHANGELOG.md`,
   `context-guard/tests/`. Tests: `claude plugin test context-guard` and `bash context-guard/tests/*.test.sh`.
2. **Project key and store.** `<project-key>` = the project dir with every character outside `[A-Za-z0-9]` replaced by
   `-` (`/home/sebas/AntiSlop` gives `-home-sebas-AntiSlop`, as `~/.claude/projects/` names it); computed the same in
   shell and TS. Store `~/.claude/handoffs/<key>/`: `handoff-<gen>.md`, `handoff-<gen>.json`, `armed`, `consumed/`,
   `superseded/`, `disarmed/`. `<gen>` = UTC `%Y%m%dT%H%M%SZ` plus `-` and 6 random `[a-z0-9]`. Tests set `HOME` to a temp dir.
3. **Arming is last.** `writeHandoff($, source)` writes `.md` and `.json`, then `<gen>` into `armed`. It returns
   `{ ok, reason, degraded, path }`; any failure before arming leaves `armed` unchanged.
4. **Delivered once.** `consume-handoff.sh`, on `source == "clear"` only: read `armed`; move both files to `consumed/`;
   only if the move succeeded, empty `armed` and emit the JSON as `additionalContext`. Always exit 0.
5. **Interop rule (OQ2 = A, owner 2026-11-23): the typed handoff wins a tie, so one `/clear` loads one handoff.**
   Antislop's Job 9 is unchanged and always loads a pending `next.md`; both SessionStart(clear) hooks may run in
   either order or at once. So `consume-handoff.sh` yields (moves the generation to `superseded/`, empties `armed`,
   emits nothing) when `.claude/handoff/next.md` exists, or when a file in `.claude/handoff/consumed/` has a ctime
   (`stat -c %Z`, set by Job 9's rename) at or after the armed JSON's mtime. An mtime test was tried first and failed:
   Job 9's `mv` keeps the typed file's old mtime, so with Job 9 first and an older `next.md` both loaded (prototype,
   2026-11-23; the ctime rule gave 1 load in all 10 order-and-case runs). `writeHandoff` moves a pending `next.md` to
   `.claude/handoff/superseded/<gen>.md` (not `consumed/`, which would trip the rule) before arming. Cost: a typed
   handoff consumed in the same second as an arming drops that generation to `superseded/`; never a double load.
6. **Button 1 (`press1`)**, as the owner wrote it: guards (`isWorking`: toast "Wait for the turn to finish"; `busy`:
   toast "Session handoff in progress"), toast "Writing session handoff (up to 90 s)...", `await serial(() =>
   writeHandoff($, 'button'))`, on failure toast the reason and stop without clearing, on success
   `$.command.run({ command: 'clear' })`, on a throw `$.prompt.fill({ text: '/clear' })` plus a toast "Press Enter to
   start the new session"; `busy = false` in `finally`. If S2 shows `command.run` never clears, the button is the
   fallback path: one click (or `1`) plus one Enter. **Serialization lives in the callers only** (cg-writer FAIL
   2026-11-23T16:50:40Z): `writeHandoff` and `disarm` never call `serial`, because a nested `serial` never settles;
   `register.tsx` wraps both the `/handoff` command and the button's write. One button only (D10).
7. **Thresholds: DROPPED with cg-threshold (D10).** The `warnAtPercent`/`autoAtPercent` `userConfig` entries that
   cg-scaffold shipped are unused; removing them is a follow-up, not a unit.
8. **Every `run:` line is self-contained**, sources a committed fixture where one is needed, ends a final `grep -c`
   that may print `0` with `|| true`, and runs suites only after the unit's commit.
9. **The handoff document (cg-handoff-doc).** Target and exact fork prompt: `docs/plans/context-guard/handoff-example.md`.
   - Two parts, kept apart and labelled: **facts** collected by code (branch, HEAD, session-start HEAD and commits since,
     `git status --short`, diff stat, recent commits, the active plan's units from contracts and `.pass`/`.fail`
     markers, pending-review and WIP counts), written even when the fork fails; and the **summary**, the previous
     model's account, under nine fixed headings. `readFirst` tells the next session that facts are reliable and the
     summary is a lead to check before acting (OQ3).
   - Order puts Goal and Next step first and facts last (Liu et al., arXiv 2307.03172: middle of a long context is
     used worst). Headings: Goal, Done, In progress, Next step, Decisions, Open questions, Problems found, Tests and
     checks, Files in play. They extend the typed handoff's four (`commands/handoff-clear.md`: Work completed → Done,
     Open items → In progress + Open questions, Blockers and bugs → Problems found, Next step) with the decisions,
     constraints and tried-and-rejected items that compaction guidance says to keep (Anthropic, "Effective context
     engineering for AI agents"; Cognition, "Don't build multi-agents": record decisions, not only events).
   - From the `handoff` skill: reference artifacts by path or sha instead of copying them, and redact secrets.
   - Revised 2026-11-23 after the cg-handoff-doc FAIL (2026-11-23T18:09:58Z; fix contract `cg-handoff-doc-fix1.md`):
     a fact that cannot be read is `unknown (<reason>)` and listed under `facts.unreadable`, never `none`/`0`; the
     scrub covers names containing password/secret/token/api_key (`DB_PASSWORD=`, `client_secret:`, JSON keys),
     `sk-proj-`, Bearer tokens and URL credentials, and runs on the facts too; Goal and Next step have hard caps
     (600 and 1,500, owner: truncate with a warning, keep both); facts are bounded to 3,200 chars (strings 80, units
     in full up to 12, else counts plus 10 not-passed); the newer of a unit's `.pass`/`.fail` headers wins. Worst
     case (all caps, 60 units, 20 unknown shas, long commits and dirty files) is tested within 9,000; the PASSed
     consumer adds 59-61 chars of framing (`kit/framing.sh`: 9,000 → 9,061), so the injection stays under 10,000.
     Kit mutations now target `doc.ts`, where each check lives.
   - Validation in code: summary over 6,000 chars or missing a heading → degraded with the reason; every cited sha
     checked with `git cat-file -e`, unknown ones marked `[not found in git]`; secrets scrubbed (pattern list in the
     example); minified JSON within 9,000 chars, trimmed in a fixed order, Goal and Next step never cut. The budget
     comes from the binary: hook `additionalContext` over 10,000 chars is saved to a file and only previewed
     (`gPe=1e4`). Short beats long for recall (Chroma, "Context rot", 2025); no source gives a number.
   - The JSON is the record and is injected; the md is rendered from it. Faithfulness of summaries is thinly studied
     (researcher, 2026-11-23): grounding specifics in code-collected facts and verify-before-act are engineering
     choices, not measured results.
10. **Scope cut (owner, 2026-11-23): "1 but I just want New Session with Handoff, focus efforts on writing the ideal
   handoff doc".** Fresh session button, `pressFresh` and cg-threshold dropped (`docs/plans/context-guard/dropped/`
   holds the old contract and kit test). `disarm()` and `/handoff disarm` stay.

## Units

| id | does | waits on |
|----|------|----------|
| cg-hint-off | hide the status-line hint (`.statusline.handoffKey` = `""`) | - |
| cg-scaffold | manifest, hooks.json, stub module, README, CHANGELOG, validate.sh wiring | cg-hint-off |
| cg-consume | `consume-handoff.sh`, `consume-handoff.test.sh`, `interop.test.sh` | cg-scaffold |
| cg-consume-harden | ignore symlinks in the store; user-visible `systemMessage` on a partial move (PASS b1771605) | cg-consume |
| cg-writer | `hooks/handoff.ts` (`writeHandoff`, `serial`, `disarm`, `keyOf`), `/handoff [disarm]`, `writer.test.ts`; FAIL f0cf4d46, fix `cg-writer-fix1.md` | cg-consume-harden |
| cg-handoff-doc (PASS 877d654c) | `hooks/doc.ts`: facts, prompt, validation, scrub, budget, md render (D9) | cg-writer-fix1 PASS |
| cg-doc-status | unit status: clean PASS/FAIL or `conflicting`; real timestamps; positional commit; counts | cg-handoff-doc |
| cg-button | one button, `hooks/press.ts` (`pressHandoff`), `band.test.tsx`, `MANUAL-ACCEPTANCE.md` | cg-handoff-doc |
| cg-threshold | DROPPED 2026-11-23 (D10) | - |

Contracts: `docs/plans/context-guard/contracts/<id>.md` for each live unit, plus `cg-scaffold-fix1.md` and
`cg-writer-fix1.md`. Status 2026-11-23: cg-hint-off, cg-scaffold, cg-consume, cg-consume-harden PASS; cg-writer PASS
at fada4b90 (after fix1); the owner approved `handoff-example.md`; cg-handoff-doc FAILed at a1c62653
(2026-11-23T18:09:58Z) and again at 1362f207 (18:44:50Z) after fix1; `cg-handoff-doc-fix2.md` is to dispatch on
opus; cg-button follows it. The example's
fix-driven edits: readFirst names the `unknown (reason)` form; the md gains `- Unreadable: none.` and unit counts;
the JSON plan gains `counts` and `hidden`, facts gain `unreadable`; the pending-review line shows the count only. `kit/mutate.sh` now ends in
`exit 0` (cg-writer PASS note: it leaked the last `m … && echo` status, exit 1 with every mutant caught). cg-handoff-doc edits `handoff.ts` too, so it is
dispatched only after cg-writer-fix1 PASSes, on that final commit; its criteria assume the caller-side `serial`, the
`no project directory` guard and the `/handoff` texts. It retires two writer acceptance tests (free-form summary, `git`
field); `kit/accept.sh` drops them from that unit on.
S2 gates are all `proceed` (fork 1569 ms with content; `nothing-to-fork` on an empty session is a normal degraded case).
Order is strictly serial: cg-handoff-doc and cg-button both build on `handoff.ts` and edit `register.tsx`.
**Acceptance kit (spec-master, `docs/plans/context-guard/kit/`).** The test kit only lets `$` reach plugin code through
events, so each unit's interface is a committed acceptance test (`writer.accept.test.ts`, `writer-fix1.accept.test.ts`,
`doc.accept.test.ts`, `button.accept.test.tsx`); `accept.sh <unit>` and `mutate.sh <unit>` run them on a temp copy
of `context-guard/`, and `manual-check.sh` checks cg-button's MANUAL-ACCEPTANCE.md (click classic and fullscreen,
hotkey 1, the partial-move `systemMessage`, Job 9 interop on a real `/clear`, a fork round trip, handoff quality
against the example). Each ran green on a scratchpad prototype, and every mutation was seen to fail it.
Kit facts found on the way: a stand-in for a call answers `{ value }` (or `{ deny }`), `prompt.fill` answers
`{ isFilled }`, `session.measure` answers the event; `$.ui.toast(text)` takes a string; `$.process.run(argv, init)` is
positional and answers `{ exitCode, stdout, stderr }`; `$.ui.press` resolves after `onPress`; `$` may be passed only to
top-level functions. Not proven live (MANUAL-ACCEPTANCE): `process.run`, `fs.write` creating parents (the writer runs
`mkdir -p` first), `session.cwd`, clicking, the `systemMessage` notice.

cg-scaffold contract defect (2026-11-23, pre-review, no `.fail`): criterion 5 grepped `tests/validate.sh` stdout, which is
quiet by default (`Counts:` and `Full log:` only). `docs/plans/context-guard/contracts/cg-scaffold-fix1.md` reruns it with
`ANTISLOP_VALIDATE_VERBOSE=1` and adds a block-only mutation criterion; the writer's ec4ee3fe stands. Rule for later
contracts: a criterion that reads validate.sh output sets `ANTISLOP_VALIDATE_VERBOSE=1`; one that needs only the exit
code may stay quiet; every full run carries the 600000 ms timeout (a run takes about 4 minutes).

cg-consume PASS notes (`.claude/reviewed/cg-consume.pass`, 2026-11-23). Hardened by cg-consume-harden (owner): symlinks
in the store, and the silent drop on a partial move (now a `systemMessage`, the hook schema's user-visible field; verified
in the 2.1.330 binary, not yet seen live). Recorded as notes, no unit:
- cg-consume criterion 2's mutation line is wrong: with `: > armed` removed it prints `1`, not `2` (the JSON already
  moved, so `[ -s "$json" ]` exits). Fix that line to "→ criterion 1's armed bytes `3`" if the contract is reused.
- No test covers the generation-name guard (`../x`, `a/b`, `$(id)` all load nothing; deleting the guard passes every check).
- `tr -d '[:space:]'` strips inner spaces (`g 1` loads `g1`); harmless, only well-formed names in the store match.
- A missing store prints a bash redirection error on stderr (exit still 0).
- An unlistable (mode 300) `.claude/handoff/consumed/` hides Job 9's archive from the glob: 2 loads in a contrived setup.
- An empty typed `next.md` plus an armed generation gives 0 loads (`-e` yields, Job 9 skips empty text); `-s` would fix.
- `stat -c` is GNU-only; under BSD the hook yields whenever any consumed file exists (no double load, a dropped handoff).
- The fixture and tests leave their mktemp dirs under /tmp.
- Fixtures: `consume-fixture.sh` gained a `CG_HOOK` override (default unchanged) so tests can run a mutated copy;
  `hf.sh` adds outside files and an md-only failing `mv` shim for cg-consume-harden.

cg-handoff-doc FAIL 2 (2026-11-23T18:44:50Z, 1362f207): marker headers were read from any `PASS `/`FAIL ` line, so
review bodies (`FAIL — unit 128.`) set the verdict. Fix `cg-handoff-doc-fix2.md` (writer tier opus) fixes the grammar:
`.pass` header is line 1 `^PASS <id> <ISO> …`, `.fail` headers are whole lines `^FAIL <id> <ISO>$`, newest by
greatest timestamp, no valid header = `unknown (unparseable marker)`. All 825 `.pass` line 1s and 194 `.fail` line 1s in
this repo's `.claude/reviewed` match it (checked 2026-11-23); `kit/markers.fixture.ts` holds five real excerpts.
`kit/mutate.sh` now prints `no-change: <name>` when a mutation's target text is absent, so a mutation criterion
fails before the fix instead of passing vacuously.
cg-handoff-doc PASS (877d654c, opus). Its review found that "newest timestamp wins" reports FAIL for units that
ended in PASS, because some FAIL headers carry hand-typed later timestamps. Owner (2026-11-23): "say conflicting when
unsure". Unit **cg-doc-status** (`contracts/cg-doc-status.md`): only one marker → PASS or FAIL; both → PASS if the
`.pass` is newer than the newest FAIL header, or if the `.pass` names that FAIL's timestamp (244: "Re-verified … from
244.fail (2026-08-07T17:42:00Z)"); otherwise `conflicting (PASS and FAIL markers disagree; see .claude/reviewed/<id>.*)`.
Rejected as evidence: `git merge-base --is-ancestor <pass commit> HEAD` (it shows the passed work is in history, not
which verdict came last) and file mtimes (they agree with the PASS in all 10 cases here, but a copy or restore resets
them, so they cannot make a claim "sure"). Real corpus, 836 units: 818 PASS (816 by timestamp, 2 by citation: 244,
item19-3-close-registration-gap), 10 FAIL (fail only: 380, esc-chat-1-record, gh277, gh288-2, gh295-1b, gh403,
harness-integrity-gate-hardening, hdg-prose-2, label-ui, spec2-unitE), 8 conflicting (237, abt-u07, abt-u10,
abt-u15b, dash-rail-collapse-1, gh323, gh348-3, rv-harden2), 0 unknown. A genuine re-review FAIL after a PASS also
reads `conflicting`; the data cannot tell it from a hand-typed stamp, so the document says so. In the unit too: impossible
timestamps are not headers; the commit is the field right after the timestamp only; `conflicting` and `unknown` are
counted. Follow-ups from the PASS notes: a `-fixN` contract with no base hides that unit (omission), a trailing space
drops a FAIL header (0 real cases), the non-array `boundPlan` branch leaves `session` uncapped, and missing tests for
id-prefix anchoring, a missing `active-spec`, and the unknown count. Kit edits for this unit (`doc-status.accept.test.ts`,
`markers-status.fixture.ts`, two renamed expectations in `doc-fix1`/`doc-fix2`, runner entries) were done
2026-11-23 before any cg-doc-status writer ran; order is cg-doc-status, then cg-button.
Loose-parse audit of the unit (same defect class, found twice):
- Marker headers: wrong unit status. **Fixed in fix2.**
- `.pass` commit taken from anywhere in the file: a v2 marker (no `commit:` on line 1) could show a body sha as the
  unit's commit. **Fixed in fix2** (line 1 only).
- `active-spec` read with `plan=(\S+)` anywhere: a malformed or hostile pointer (`plan=../../etc`) became the active
  plan, and the pointer's session was dropped. **Fixed in fix2** (one-line grammar, path under `docs/plans/`,
  `plan.session` kept so the reader can see whose pointer it is). Follow-up, low: compare it with `$.session.id()`
  once a live run shows the two ids are the same kind.
- Contract ids from file names (`*.md` minus `-fix<N>`): a stray non-contract `.md` in `contracts/` becomes a unit.
  Follow-up, low (the folder holds only contracts by convention; reading each `Unit:` line would cost one read per unit).
- Sha detector `\b[0-9a-f]{7,40}\b` minus all-digit: hex-looking words (`defaced`, `deadbeef`) are checked and
  flagged `[not found in git]`; only noise, never a wrong state. Only the first 20 are checked. Follow-up, low.
- Scrub `ASSIGNMENT`: names containing `token` also redact harmless values (`max_tokens: 4000`): a lost detail, not a
  wrong fact. Follow-up, low.
- `parseSummary`: a repeated heading keeps only the last body, and `## ` inside a fenced block splits a section; the
  next session could miss part of a section. Follow-up, medium: treat a repeated heading as
  `summary-duplicate-headings` (degrade).
- Git output: `rev-parse --abbrev-ref` on a detached HEAD prints `HEAD` (true); `start..HEAD` after a rebase lists
  rewritten commits (true for the new history). Status lines and log lines are split on newlines only. No wrong fact found.
- Pending-review and WIP counts use the `.pending-review.` / `wip-handoff.` prefixes, which do not match
  `.pending-review-cleared.*`. No wrong fact found.

## Owner actions

- **S2** (before cg-writer): the throwaway plugin in `docs/plans/context-guard/spike-result.md`, under
  `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`, classic renderer and then `/tui fullscreen`. Records: does `command.run`
  clear; does `prompt.fill` put `/clear`; `model.fork` result and time; `session.measure` `context` shape;
  `e.props.isWorking`; click vs hotkey per renderer; two `--plugin-dir` flags together; both SessionStart(clear) hooks run.
- **Launch** once built: `cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir
  /home/sebas/AntiSlop/context-guard --plugin-dir /home/sebas/AntiSlop`, then `/tui fullscreen` for clicks. The second
  flag keeps the typed fallback: the installed antislop 0.31.155 has no Job 9 and no `/antislop:handoff-clear`.

## Waves

Serial (each unit depends on the previous). `bash .claude/bin/wave-proof.sh` on cg-scaffold and cg-consume
(325e7db6): exit 1, `proof: fail release-file cg-scaffold CHANGELOG.md`, `proof: fail lane`, write overlaps on
`context-guard/CHANGELOG.md` and `context-guard/hooks/consume-handoff.sh`, `proof: fail order cg-scaffold->cg-consume`.
- W0: cg-hint-off. W1: cg-scaffold. W2: cg-consume. W2b: cg-consume-harden (all PASS). W3: cg-writer (fix1). W4: cg-handoff-doc (PASS). W4b: cg-doc-status. W5: cg-button.

## Open Questions

None open. Earlier OQ1-3 answered 2026-11-23 (thresholds A, now dropped; interop A; hint hidden by cg-hint-off).
The handoff-document questions below were answered by the owner on 2026-11-23, all A (the recommended defaults, so
D9 and cg-handoff-doc stand as written): length A, user's words A, verify A. Kept for the record:
1. **Length.** (A, recommended) summary at most 4,000 chars asked, 6,000 enforced; injected JSON at most 9,000;
   (B) tighter, 2,000 asked / 3,000 enforced / 5,000 injected (context-rot evidence favours short, but less detail
   survives); (C) looser, 6,000 asked / 8,000 enforced / 9,500 injected.
2. **The user's own words.** (A, recommended) short quotes under Decisions only; (B) paraphrase, never quote;
   (C) a separate "User said" section with verbatim quotes of preferences and constraints.
3. **Verify before acting.** (A, recommended) `readFirst` tells the next session the summary is a lead and to check a
   claim before acting on it; (B) no instruction, trust the summary; (C) also require the next session's first turn to
   re-run the Tests and checks commands before any edit.

## Scribe update hint

After cg-consume: `CONTEXT.md` gains **armed generation** (the handoff `consume-handoff.sh` will deliver on the next
`/clear`) and **context-guard store**; **session handoff** gains a dated line that two stores exist and Decision 5's
rule picks one per `/clear`.
