import type { EngineInterface, Register } from 'claude-code'
import { pressHandoff } from './press'
import { disarm, noteStart, serial, setCwd, writeHandoff } from './handoff'

let isWorking = false
let registered = true

export const COMMAND = 'cg-handoff'

function press($: EngineInterface): Promise<void> {
  return pressHandoff({
    isWorking: () => isWorking,
    toast: t => void $.ui.toast(t),
    write: () => serial(() => writeHandoff($, 'button')),
    run: c => $.command.run({ command: c }),
    fill: t => $.prompt.fill({ text: t }),
  })
}

async function registerCommand($: EngineInterface): Promise<void> {
  try {
    await $.command.register({ name: COMMAND, description: 'Write a handoff for the next session, or disarm it.', argumentHint: '[disarm]' })
  } catch (error) {
    registered = false
    void $.ui.toast(`context-guard: /${COMMAND} is not available: ${String(error).split('\n')[0]}`)
  }
}

export const register: Register = on => {
  on('session.start', async ($, e: any, next) => {
    setCwd(e.cwd)
    await registerCommand($)
    await noteStart($)
    return next(e)
  })

  on('command.run', { command: COMMAND }, async ($, e: any, next) => {
    if (!registered) return next(e)
    if (String(e.args ?? '').trim() === 'disarm') {
      return { text: (await serial(() => disarm($))) ? 'Handoff disarmed' : 'No handoff armed' }
    }
    const r = await serial(() => writeHandoff($, 'command'))
    if (!r.ok) return { text: `Handoff not written: ${r.reason}` }
    return { text: `Handoff written: ${r.path}${r.degraded ? ` (degraded: ${r.reason})` : ''}` }
  })

  on('ui.render', { component: 'AbovePrompt' }, ($, e: any) => {
    isWorking = !!e.props.isWorking
    const { Box, Button } = $.ui.resolve(e)
    return (
      <Box>
        <Button key="handoff" hotkey="1" label="New session with handoff" dimColor={isWorking} onPress={() => press($)} />
      </Box>
    )
  })
}
