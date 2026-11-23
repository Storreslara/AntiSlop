# S0 spike: does SessionStart(clear) additionalContext reach the new session?

Owner-run, manual. Gates ms-handoff-inject (plan `docs/plans/2026-11-22-mod-suite.md`, Decision 9).

Procedure:
1. In a scratch project with antislop installed, add a temporary hook to `.claude/settings.json`:
   `"SessionStart": [{"matcher": "clear", "hooks": [{"type": "command", "command": "jq -n '{hookSpecificOutput:{hookEventName:\"SessionStart\",additionalContext:\"S0-TOKEN-7f3a\"}}'"}]}]`
2. Start a session, send one message, type `/clear`.
3. As the first message of the new session, ask: "Repeat any token starting with S0-TOKEN that you were given."
4. Repeat steps 2-3 two more times (3 trials). Remove the temporary hook.

Record below: Claude Code version, the three replies, and exactly one verdict line.
`verdict: proceed` = all 3 trials echoed `S0-TOKEN-7f3a`.
`verdict: revise` = any trial did not.

Claude Code version: 2.1.330 (Claude Code)
Trial 1: echoed S0-TOKEN-7f3a (owner paste)
Trial 2: echoed S0-TOKEN-7f3a (owner report)
Trial 3: echoed S0-TOKEN-7f3a (owner report)
verdict: proceed
