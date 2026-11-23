# context-guard

A "New session with handoff" button above the prompt, and `/cg-handoff [disarm]` to write a handoff for the next session or disarm it. It also has a SessionStart(clear) consumer that loads the handoff once in the next session. Early access: it needs function hooks.

Launch:

```
cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir /home/sebas/AntiSlop/context-guard --plugin-dir /home/sebas/AntiSlop
```

Then `/tui fullscreen` for clicks. The second flag keeps the typed fallback.
