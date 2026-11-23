# S2: context-guard API spike (owner-run)

Plan `docs/plans/2026-11-23-context-guard.md`. Gates cg-writer (fork), cg-button (command.run, prompt.fill,
isWorking, click), cg-threshold (session.measure). cg-scaffold and cg-consume do not wait.

## Build the throwaway plugin (outside the repo)

```sh
mkdir -p /tmp/cg-spike/.claude-plugin /tmp/cg-spike/hooks
echo '{"name":"cg-spike","version":"0.0.1","description":"S2 spike","author":{"name":"owner"}}' > /tmp/cg-spike/.claude-plugin/plugin.json
echo '# cg-spike' > /tmp/cg-spike/README.md
cat > /tmp/cg-spike/hooks/hooks.json <<'EOF'
{"hooks":{"SessionStart":[{"matcher":"clear","hooks":[{"type":"command","command":"date -u +%FT%TZ >> /tmp/cg-spike-clear.log"}]}]},"modules":["./register.tsx"]}
EOF
cat > /tmp/cg-spike/hooks/register.tsx <<'EOF'
import type { Register } from 'claude-code'
const lines: string[] = []
async function log($: any, s: string) {
  lines.push(`${new Date().toISOString()} ${s}`)
  await $.ui.log(`cg-spike ${s}`, { to: 'debug' })
  try { await $.fs.write('/tmp/cg-spike.log', lines.join('\n') + '\n') } catch (err) { await $.ui.toast(`log write failed: ${err}`) }
}
export const register: Register = on => {
  on('session.measure', async ($, e, next) => { await log($, `measure event ${JSON.stringify(e).slice(0, 600)}`); return next(e) })
  on('ui.render', { component: 'AbovePrompt' }, async ($, e: any, next) => {
    const { Box, Button } = $.ui.resolve(e)
    void log($, `render isWorking=${JSON.stringify(e.props?.isWorking)} props=${Object.keys(e.props ?? {}).join(',')}`)
    return (
      <Box>
        <Button key="a" hotkey="1" onPress={async () => { try { const r = await $.command.run({ command: 'clear' }); await log($, `command.run returned ${JSON.stringify(r)}`) } catch (err) { await log($, `command.run threw ${err}`) } }}>A clear</Button>
        <Button key="b" hotkey="2" onPress={async () => { try { await $.prompt.fill({ text: '/clear' }); await log($, 'prompt.fill done') } catch (err) { await log($, `prompt.fill threw ${err}`) } }}>B fill</Button>
        <Button key="c" hotkey="3" onPress={async () => { const t = Date.now(); try { const r = await $.model.fork({ prompt: 'Reply with the single word OK.' }); await log($, `fork ${Date.now() - t}ms ${JSON.stringify(r).slice(0, 300)}`) } catch (err) { await log($, `fork threw ${err}`) } }}>C fork</Button>
        <Button key="d" hotkey="4" onPress={async () => { await $.ui.toast('toast works'); await log($, 'toast done') }}>D toast</Button>
      </Box>
    )
  })
}
EOF
claude plugin validate /tmp/cg-spike    # expect: Validation passed
```

## Run

1. `cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir /tmp/cg-spike --plugin-dir /home/sebas/AntiSlop --debug`
2. Record whether the band shows four buttons above the prompt, and whether two `--plugin-dir` flags both loaded (`/plugin` list).
3. Send "say hi" and wait for the reply. While a later reply streams, glance at `/tmp/cg-spike.log` for `isWorking=true`.
4. Classic renderer, empty prompt: press `4`, then `3` (wait for the `fork` line), then `2` (do not press Enter; clear the prompt), then `1`.
   Try clicking a button too. Record what happened and copy the log lines.
5. After `1`: did the conversation clear? Did `/tmp/cg-spike-clear.log` gain a line? Did antislop's Job 9 still run (no error)?
6. Run `/tui fullscreen` (restarts and resumes). Click `D toast` with the mouse. Record whether clicking works.
7. Let a few turns pass and copy one `measure event` line (the `context` part shows tokens, percent and window, if any).

## Record

Claude Code version: 2.1.330 (Claude Code)
Band drawn (classic / fullscreen): classic yes (owner screenshot); fullscreen not yet tried
Two --plugin-dir flags both loaded:
isWorking seen true during a turn: yes (log 16:18:50Z)
D toast: works (log 16:17:55Z)
C fork (ms, isAnswered, text): first try 7 ms nothing-to-fork on an EMPTY session; retest with content (log 16:20:30Z): 1569 ms, isAnswered true, text "OK", effort medium, usage input 16 / output 4 / cache_read 29136
B prompt.fill put /clear in the prompt: prompt.fill done (log 16:18:07Z, 16:18:18Z)
A command.run cleared the session (and what it returned or threw): returned {"text":""}, no throw (log 16:18:16Z)
SessionStart(clear) from the spike plugin ran: yes, /tmp/cg-spike-clear.log has 2026-11-23T16:18:16Z
Click works under classic / fullscreen:
measure event context shape: {context:{tokens:28706,window:1000000,percent:3}, rateLimits:[{kind,percentUsed,resetsAt}], cost:{usd}, changed:[...]}; first event before any turn has only window

One line per gate, each `proceed` or `revise`:
fork: proceed
clear: proceed
measure: proceed
