# S1 and L1: handoff key and live handoff under --plugin-dir

Owner-run, manual. Plan `docs/plans/2026-11-23-mod-suite-v2.md`. S1 gates v2-keybind-doc; L1 gates nothing
(`l1: lost` opens a keep-until-confirmed unit, Decision 6).

## S1: does a keybinding run the plugin command?

SUPERSEDED 2026-11-23: dropped by the owner; see `docs/plans/2026-11-23-context-guard.md`. Do not run.

1. `cd /home/sebas/AntiSlop && claude --plugin-dir /home/sebas/AntiSlop --debug`
2. In the debug log, find the line saying the `--plugin-dir` antislop overrides the installed version. Record it.
3. Type `/handoff` and read the autocomplete. Record the exact command name shown (expected `/antislop:handoff-clear`).
4. Run `/keybindings`. Into `~/.claude/keybindings.json` put (merge into an existing `bindings` array if the file has one):
   ```json
   {
     "$schema": "https://www.schemastore.org/claude-code-keybindings.json",
     "bindings": [
       { "context": "Chat", "bindings": { "ctrl+x h": "command:antislop:handoff-clear" } }
     ]
   }
   ```
   Save. The file is hot-reloaded; no restart.
5. Send one short message ("say hi"). Then, with the prompt empty, press `ctrl+x`, release, press `h` within 3 s.
6. Pass = the handoff-clear command runs and `.claude/handoff/next.md` appears with its four headings.
7. If it did not run: check the debug log for a keybinding warning and record it. Then try, one at a time:
   (a) `"ctrl+x h": "command:handoff-clear"`; (b) `"meta+h": "command:antislop:handoff-clear"`. Record each result.

Claude Code version:
Override log line:
Command name shown:
ctrl+x h namespaced:
fallback (a):
fallback (b):
`verdict: proceed` = step 6 passed with the exact step-4 snippet. Anything else is `verdict: revise` (note which fallback worked).
verdict: pending

## L1: live handoff round trip (consume-before-emit check)

Optional (2026-11-23): gates nothing. Run it with `/antislop:handoff-clear` typed instead of a key:
1. Do a little work (ask a question). Press the handoff key; wait for the model to finish writing `next.md`.
2. Note one line from its `## Work completed` section.
3. Type `/clear`. As the first message ask: "What does the session handoff say under Work completed?"
4. Pass = the reply contains the noted line, `.claude/handoff/next.md` is gone and one new file is in `.claude/handoff/consumed/`.
   Lost = the file was moved but the reply does not know the handoff.
5. Three trials.

Trial 1:
Trial 2:
Trial 3:
`l1: proceed` = 3 of 3 passed. `l1: lost` = any trial lost the handoff.
l1: pending
