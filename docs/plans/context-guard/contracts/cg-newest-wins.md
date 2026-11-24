Unit: cg-newest-wins

## Objective
Plan `2026-11-23-context-guard` D5 (owner 2026-11-23). Docs only, no code. The real rule is **newest wins**: every write (button and `/cg-handoff`, `handoff.ts` `setAsideNext`) moves a pending `.claude/handoff/next.md` to `.claude/handoff/superseded/<gen>.md`; a `next.md` written later wins at `/clear` (`consume-handoff.sh` yields). Both orders proven on the real hook (`consume-fixture.sh`). `kit/honest-check.sh` (spec-master's) checks every phrase below; read it first.
- `plugin.json` `description`, exactly: `A "New session with handoff" button that writes a handoff document and then clears the session; /cg-handoff writes one and arms it for the next /clear without clearing, and /cg-handoff disarm cancels an armed one. On the next /clear, a SessionStart hook adds the handoff it armed to the new session once. The newest handoff wins: each write sets a pending .claude/handoff/next.md aside, and a next.md written later wins over it.`
- README, button paragraph: hotkey `1`; writes, then clears the session; a failed write toasts `Handoff not written: <reason>` and the session is not cleared; if the clear fails, `/clear` is put in the prompt for you to press Enter. Command paragraph: arms without clearing; `disarm` cancels (files move to `disarmed/`); loads once on the next `/clear`; the newest-wins rule (each write sets a pending `next.md` aside; one written later wins). Keep "unproven live"; avoid "armed handoff" (glossary).
- MANUAL-ACCEPTANCE `## Interop with antislop Job 9`: step (a) `/antislop:handoff-clear`, `/cg-handoff`, `/clear` → "the context-guard handoff loads", typed note in `.claude/handoff/superseded/`; step (b) `/cg-handoff`, `/antislop:handoff-clear`, `/clear` → "the typed handoff loads", generation in the store's `superseded/`; exactly one delivered.
- One `context-guard/CHANGELOG.md` bullet naming `cg-newest-wins` and "newest". Commit before criterion 4.

## Depends on
- cg-honest-docs

## Affected files
- `context-guard/.claude-plugin/plugin.json`
- `context-guard/README.md`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `context-guard/hooks/`, `context-guard/tests/`, `docs/plans/`, `.claude-plugin/`

## Acceptance criteria
1. run: `bash docs/plans/context-guard/kit/honest-check.sh`
   exit: 0
   stdout: empty
   mutation: each of the reviewer's 13 mutations and the old "which wins" rule prints a line (all 14 seen failing).
2. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md; claude plugin validate context-guard >/dev/null 2>&1 || echo validate-plugin; claude plugin test context-guard >/dev/null 2>&1 || echo tests`
   exit: 0
   stdout: empty
3. run: `git diff --quiet b5dc3176 HEAD -- context-guard/hooks context-guard/tests || echo code-changed`
   exit: 0
   stdout: empty
4. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
