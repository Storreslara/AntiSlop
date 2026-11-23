import type { EngineInterface, Register } from 'claude-code'
import { pressHandoff } from './press'
import { disarm, noteStart, serial, setCwd, writeHandoff } from './handoff'

let isWorking = false

function press($: EngineInterface): Promise<void> {
  return pressHandoff({
    isWorking: () => isWorking,
    toast: t => void $.ui.toast(t),
    write: () => serial(() => writeHandoff($, 'button')),
    run: c => $.command.run({ command: c }),
    fill: t => $.prompt.fill({ text: t }),
  })
}

export const register: Register = on => {
  on('session.start', async ($, e: any, next) => {
    setCwd(e.cwd)
    try {
      await $.command.register({ name: 'handoff', description: 'Write a handoff for the next session, or disarm it.', argumentHint: '[disarm]' })
    } catch (error) {
      void $.ui.toast(`context-guard: /handoff is not available (${String(error)})`)
    }
    await noteStart($)
    return next(e)
  })

  on('command.run', { command: 'handoff' }, async ($, e: any) => {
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
