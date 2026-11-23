// spec-master's acceptance test for cg-command-name. Criteria copy it into a temp copy of context-guard/tests;
// never edit it in a unit. The host refuses `$.command.register` for a name a command or skill already holds
// (2.1.331: "refused: it is the <kind> /<name>"), as it did for /handoff against the `handoff` skill.
import { describe, expect, mock, test } from 'claude-code/testing'

const CWD = '/work/p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const BAND = { component: 'AbovePrompt', surface: 'terminal', requestId: 'band', viewport: { columns: 180, rows: 48, isFullscreen: true }, props: { hasSurvey: false, isCollapsed: false, isWorking: false, maxRows: 20, bodyColumns: 100, scroll: { offset: 0, bodyRows: 19 }, view: {} } } as any
const cmd = (command: string, args = '') => ({ command, args, origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } }) as any
function world(on: any, refuse: boolean) {
  const s = { ops: [] as string[], toasts: [] as string[], names: [] as string[] }
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', ($: any, e: any) => { s.names.push(e.name); return refuse ? { deny: `it is the skill /${e.name}` } : { value: { command: e.name } } })
  on('command.run', { command: 'handoff' }, () => ({ text: 'SKILL-7' }))
  on('command.run', { command: 'cg-handoff' }, () => ({ text: 'OTHER-7' }))
  on('ui.toast', ($: any, e: any) => { s.toasts.push(String(e.text)); return { value: undefined } })
  on('ui.render', () => ({ type: 'Text', children: [''] }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', () => ({ value: false }))
  on('fs.read', () => { throw new Error('ENOENT') })
  on('fs.list', () => ({ value: [] }))
  on('fs.write', ($: any, e: any) => { s.ops.push(`write ${e.path}`); return { value: undefined } })
  on('process.run', ($: any, e: any) => { s.ops.push(`run ${(e.argv ?? []).join(' ')}`); return { value: { exitCode: 0, stdout: 'abc1234\n', stderr: '' } } })
  on('model.fork', () => ({ value: { isAnswered: false, reason: 'nothing-to-fork' } }))
  return s
}
const buttons = (n: any): any[] => (!n || typeof n !== 'object' ? [] : (n.type === 'Button' ? [n] : []).concat(...(Array.isArray(n.children) ? n.children : []).map(buttons)))
async function settle() { for (let i = 0; i < 200; i++) await Promise.resolve() }

describe('accept', () => {
  test('the command is registered as /cg-handoff', async ($, on) => {
    mock.clock(on); const s = world(on, false); await $.session.start(SESSION)
    expect(s.names).toEqual(['cg-handoff'])
    const r: any = await $.command.run(cmd('cg-handoff')); expect(String(r.text)).toStartWith('Handoff written: ')
  })
  test('a refused registration still draws the button, runs noteStart and toasts one line', async ($, on) => {
    mock.clock(on); const s = world(on, true); await $.session.start(SESSION); await settle()
    expect(s.ops).toContain('run git rev-parse --short HEAD')
    expect(buttons(await $.ui.render(BAND)).map(b => b.props.key)).toEqual(['handoff'])
    expect(s.toasts).toHaveLength(1); expect(s.toasts[0]).toStartWith('context-guard: /cg-handoff is not available: ')
    expect(s.toasts[0]).not.toContain('\n')
  })
  test('the handoff skill (/handoff) is never answered by context-guard', async ($, on) => {
    mock.clock(on); world(on, false); await $.session.start(SESSION)
    const r: any = await $.command.run(cmd('handoff')); expect(r.text).toBe('SKILL-7')
  })
  test('a refused /cg-handoff is left to whoever holds the name', async ($, on) => {
    mock.clock(on); const s = world(on, true); await $.session.start(SESSION)
    const r: any = await $.command.run(cmd('cg-handoff')); expect(r.text).toBe('OTHER-7')
    expect(s.ops.filter(o => o.startsWith('write '))).toEqual([])
  })
  test('/cg-handoff disarm keeps its meaning', async ($, on) => {
    mock.clock(on); world(on, false); await $.session.start(SESSION)
    const r: any = await $.command.run(cmd('cg-handoff', 'disarm')); expect(r.text).toBe('No handoff armed')
  })
})
