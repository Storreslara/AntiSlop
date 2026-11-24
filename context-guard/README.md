# context-guard

A "New session with handoff" button above the prompt (hotkey `1` from an empty prompt) writes a handoff document and then clears the session. If the write fails, a toast shows `Handoff not written: <reason>` and the session is not cleared. If the clear fails, `/clear` is put in the prompt for you to press Enter.

`/cg-handoff` writes a handoff and arms it for the next `/clear` without clearing; `/cg-handoff disarm` cancels an armed one (its files move to `disarmed/`). On the next `/clear`, a SessionStart hook adds the handoff it armed to the new session once. The newest handoff wins: each write sets a pending `.claude/handoff/next.md` aside (to `superseded/`), and a `next.md` written later wins over it; exactly one handoff loads.

Early access: it needs function hooks.

Launch:

```
cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir /home/sebas/AntiSlop/context-guard --plugin-dir /home/sebas/AntiSlop
```

Clicking may need the fullscreen renderer (`/tui fullscreen`); this is unproven live. The second flag keeps the typed fallback.
