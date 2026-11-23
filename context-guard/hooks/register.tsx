import type { Register } from 'claude-code'
import { disarm, noteStart, serial, setCwd, writeHandoff } from './handoff'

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

  on('ui.render', { component: 'AbovePrompt' }, ($, e, next) => next(e))
}
