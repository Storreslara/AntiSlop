# context-guard plan appendix

Moved out of `docs/plans/2026-11-23-context-guard.md` on 2026-11-23 to keep the plan under its size cap.

## Loose-parse audit (cg-handoff-doc fix2, 2026-11-23)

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

## cg-consume PASS notes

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

## cg-honest-docs (2026-11-23)

cg-command-name PASSed (2a0e3a0d). Its review found the manifest description ("Warns when the context window fills up")
and the unused `userConfig` `warnAtPercent`/`autoAtPercent` ("the handoff runs by itself") still promising the dropped
cg-threshold, and README line 13 advertising them. Owner: "Honest manifest + docs only", no behaviour change. Nothing
reads `userConfig`: `register` takes `on` only, no kit or repo test reads either key, and `tests/validate.sh` runs only
`claude plugin validate` and the tests. cg-scaffold's PASSed criterion 1 (prints the two defaults) is historical after
cg-honest-docs. The partial-move notice can be triggered by hand: replace the armed `handoff-<gen>.md` with a non-empty
directory and put an empty file `consumed/handoff-<gen>.md`; the md move fails (proved on the consume fixture:
notice shown, 0 loads, `armed` emptied). For the scribe (not edited here): `CONTEXT.md:617` (the context-guard command
is `/cg-handoff`, not `/handoff`); `.claude/wiki/changelog.md:18` (says the manifest and README still advertise the
settings; true until cg-honest-docs lands); `.claude/wiki/conventions.md:102` (names `/handoff` as a caller);
`CHANGELOG.md:5` (cg-scaffold bullet naming the two defaults; history).

## cg-honest-docs FAIL and claim audit (2026-11-23)

FAIL 2026-11-23T22:44:50Z (671b28d3): the manifest said the `/cg-handoff` command "write[s] a handoff document and
clear[s]"; it never clears. The wording came from spec-master's own contract Objective. Audit of every claim in the
writer's README, plugin.json, MANUAL-ACCEPTANCE and CHANGELOG against register.tsx, press.ts, handoff.ts,
consume-handoff.sh: **false**: the command clears (manifest); the CHANGELOG "say only what exists"; the Interop step
("press the button, then check a real `/clear` with a typed next.md": the button clears at once and sets a pending
next.md aside, so it cannot set that up). **Imprecise**: "loads the handoff once in the next session" (only on the next
`/clear`, and not when an antislop typed handoff is pending); "Then `/tui fullscreen` for clicks" next to a classic-click
check (clicking is unproven live in either renderer); Fork round trip "from the fork summary" (a degraded write has
none); README silent on a failed write (toast, no clear) and on hotkey `1`. **True**: `/cg-handoff disarm` cancels an
armed one (files to `disarmed/`, `armed` emptied); the partial-move setup; the launch line; the button dims during a
turn; no `userConfig` reader. Fix contract `cg-honest-docs-fix1.md`; the phrases live in `kit/honest-check.sh` (kit
edit done 2026-11-23).

## cg-newest-wins (2026-11-23)

cg-honest-docs PASSed (b5dc3176). Its review found the docs said "unless an antislop typed handoff is pending, which
wins", but every write (button and `/cg-handoff`, `handoff.ts` `setAsideNext`) moves a pending `next.md` aside first,
so the rule is **newest wins** (as OQ2 = A intended). Reproduced with `consume-fixture.sh` and the real consume hook,
both hook orders: typed, then write, then `/clear` → context-guard's loads, typed note in `.claude/handoff/superseded/`;
write, then typed, then `/clear` → typed loads, generation to the store's `superseded/`. `kit/honest-check.sh` now
pins the manifest exactly and checks README and MANUAL clause by clause (required facts, forbidden false words), so a
paraphrase that keeps the facts passes (tested); all 13 reviewer mutations plus the old rule now fail it (tested;
kit edits done 2026-11-23). Wording to fix elsewhere: plan D5's title "the typed handoff wins a tie" (read as newest
wins); `consume-handoff.sh:2` comment "yield to a typed next.md" (true of the hook alone; out of scope, code).
For the scribe: `CONTEXT.md:600` **session handoff** (add that a context-guard write sets a pending note aside, newest
wins); `docs/harness-glossary.md:3692` **armed generation** and `:3696` **context-guard store** (a later typed note
supersedes the armed generation; a write supersedes a pending note); `.claude/wiki/changelog.md:8` digest; `CONTEXT.md`
`handoff document` entry still naming `/handoff`.
