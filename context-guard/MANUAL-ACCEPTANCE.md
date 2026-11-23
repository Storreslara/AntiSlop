# context-guard manual acceptance

Live checks the automated tests cannot cover. Run each in a real Claude Code session and fill the `Result:` line (pass, fail, or notes).

## Launch

1. `cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir /home/sebas/AntiSlop/context-guard --plugin-dir /home/sebas/AntiSlop`.
2. Expect the band above the prompt to show one button, "New session with handoff", and no startup toast error.

Result:

## Click (classic renderer)

1. In the classic renderer, click the button while idle. Then record whether the click works at all; clicking is unproven live in either renderer.
2. Expect the toast "Writing session handoff (up to 90 s)...", then the session clears and the handoff is delivered.
3. Click it during a turn: expect "Wait for the turn to finish", and the label dims.

Result:

## Click (fullscreen renderer)

1. Run `/tui fullscreen`, then repeat the click steps from the classic section. Then record whether the click works here.
2. If it works, expect the same toasts, the same clear, and the band still drawn.

Result:

## Hotkey 1 from an empty prompt

1. With an empty prompt and an idle session, press `1`.
2. Expect the same behaviour as a click. With text in the prompt, `1` must type the character instead.

Result:

## Partial-move notice

This is a known hard step. Manual setup:

1. Run `/cg-handoff` (it arms, no clear).
2. In `~/.claude/handoffs/<project-key>/`, replace `handoff-<gen>.md` with a non-empty directory of that name, and create an empty file `consumed/handoff-<gen>.md`.
3. Run `/clear`: the md move fails.
4. Expect a `systemMessage` notice that the handoff was partially archived, nothing loaded, and `armed` emptied.

Result:

## Interop with antislop Job 9

1. With antislop installed, run `/cg-handoff` (it arms, no clear), then `/antislop:handoff-clear` to leave an antislop typed handoff pending, then `/clear`. The button is no use here: it clears at once and sets a pending `next.md` aside.
2. Expect context-guard to yield to the typed handoff, and to deliver nothing twice. Repeat with an antislop consumed handoff present instead.

Result:

## Fork round trip

1. Press the button in a session with real history; time the write.
2. Expect `handoff-<gen>.md` and `.json` written within 90 s (a degraded git-facts handoff is allowed when the fork does not answer), `armed` written last, and a clear that follows only after the write succeeds.
3. Check `$.fs.list` returns dotfiles such as `.pending-review.*`: the handoff's pending-review count must match the files in `.claude/`.

Result:

## Handoff quality

1. Read the written handoff after a real work session.
2. Compare it against `docs/plans/context-guard/handoff-example.md`: nine headings, facts correct, no secrets, a usable Next step.

Result:

## Command name

1. Run `/cg-handoff`: it appears in the command list and writes a handoff. Run `/handoff`: it still runs the `handoff` skill, not context-guard.
2. Expect no toast on start; if the host refuses the name, expect one toast `context-guard: /cg-handoff is not available: <reason>` and the button still drawn.

Result:
