// spec-master's acceptance test for cg-button. Criteria copy it into a temp copy
// of context-guard/tests and run `claude plugin test` there; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'

const CWD = '/work/p'
const ST = '/home/u/.claude/handoffs/-work-p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const band = (isWorking: boolean) => ({ component: 'AbovePrompt', surface: 'terminal', requestId: 'band', viewport: { columns: 180, rows: 48, isFullscreen: true }, props: { hasSurvey: false, isCollapsed: false, isWorking, maxRows: 20, bodyColumns: 100, scroll: { offset: 0, bodyRows: 19 }, view: {} } }) as any
const HANDOFF = { command: 'handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
const PRESS = (key: string) => ({ plugin: 'context-guard', key }) as any

type W = { ops: string[]; files: Map<string, string>; toasts: string[]; fills: string[]; pend: ((v: unknown) => void)[] }
function world(on: any, o: { failJson?: boolean; clearThrows?: boolean; holdFork?: boolean } = {}): W {
  const s: W = { ops: [], files: new Map(), toasts: [], fills: [], pend: [] }
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: s.files.has(e.path) }))
  on('fs.read', ($: any, e: any) => ({ value: s.files.get(e.path) ?? '' }))
  on('fs.write', ($: any, e: any) => { if (o.failJson && /\.json$/.test(e.path)) return { deny: 'disk full' }; s.ops.push(`write ${e.path}`); s.files.set(e.path, String(e.text ?? e.content ?? '')); return { value: undefined } })
  on('process.run', ($: any, e: any) => { s.ops.push(`run ${(e.argv ?? []).join(' ')}`); return { value: { exitCode: 0, stdout: '', stderr: '' } } })
  on('model.fork', () => o.holdFork ? new Promise(res => s.pend.push(res)) : { value: { isAnswered: true, text: 'SUMMARY-7' } })
  on('ui.toast', ($: any, e: any) => { s.toasts.push(String(e.text)); return { value: undefined } })
  on('prompt.fill', ($: any, e: any) => { s.fills.push(String(e.text)); return { isFilled: true } })
  on('command.run', { command: 'clear' }, () => { s.ops.push('clear'); if (o.clearThrows) throw new Error('no clear'); return { value: { text: '' } } })
  on('ui.render', () => ({ type: 'Text', children: [''] }))
  return s
}
function buttons(n: any): any[] { if (!n || typeof n !== 'object') return []; const kids = Array.isArray(n.children) ? n.children : []; return (n.type === 'Button' ? [n] : []).concat(...kids.map(buttons)) }
async function settle(done: () => boolean) { for (let i = 0; i < 2000 && !done(); i++) await Promise.resolve() }

describe('accept', () => {
  test('the band shows two buttons, hotkeys 1 and 2', async ($, on) => {
    mock.clock(on); world(on); await $.session.start(SESSION)
    const b = buttons(await $.ui.render(band(false)))
    expect(b.map(x => [x.props.key, x.props.hotkey, x.props.dimColor])).toEqual([['handoff', '1', false], ['fresh', '2', false]])
    expect(b.map(x => x.props.label)).toEqual(['New session with handoff', 'Fresh session'])
    expect(buttons(await $.ui.render(band(true))).map(x => x.props.dimColor)).toEqual([true, true])
  })
  test('press 1 during a turn only toasts', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await $.ui.render(band(true)); await $.ui.press(PRESS('handoff')); await settle(() => s.toasts.length > 0)
    expect(s.toasts).toEqual(['Wait for the turn to finish']); expect(s.ops).toEqual([])
  })
  test('press 1 writes and arms, then clears', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await $.ui.render(band(false)); await $.ui.press(PRESS('handoff')); await settle(() => s.ops.includes('clear'))
    expect(s.toasts[0]).toBe('Writing session handoff (up to 90 s)...')
    expect(s.ops.indexOf('clear')).toBeGreaterThan(s.ops.indexOf(`write ${ST}/armed`))
    expect(s.ops.indexOf(`write ${ST}/armed`)).toBeGreaterThan(-1)
  })
  test('a failed write toasts the reason and does not clear', async ($, on) => {
    mock.clock(on); const s = world(on, { failJson: true }); await $.session.start(SESSION)
    await $.ui.render(band(false)); await $.ui.press(PRESS('handoff')); await settle(() => s.toasts.length > 1)
    for (let i = 0; i < 200; i++) await Promise.resolve()
    expect(s.toasts[1]).toStartWith('Handoff not written: '); expect(s.ops).not.toContain('clear')
  })
  test('a clear that throws falls back to filling /clear', async ($, on) => {
    mock.clock(on); const s = world(on, { clearThrows: true }); await $.session.start(SESSION)
    await $.ui.render(band(false)); await $.ui.press(PRESS('handoff')); await settle(() => s.fills.length > 0 && s.toasts.length > 1)
    expect(s.fills).toEqual(['/clear']); expect(s.toasts.at(-1)).toBe('Press Enter to start the new session')
  })
  test('a second press while busy toasts and does not write twice', async ($, on) => {
    mock.clock(on); const s = world(on, { holdFork: true }); await $.session.start(SESSION)
    await $.ui.render(band(false)); const p1 = $.ui.press(PRESS('handoff')); await settle(() => s.pend.length > 0)
    const p2 = $.ui.press(PRESS('handoff')); await settle(() => s.toasts.length > 1)
    expect(s.toasts[1]).toBe('Session handoff in progress')
    s.pend.shift()!({ value: { isAnswered: true, text: 'x' } }); await settle(() => s.ops.includes('clear'))
    expect(s.ops.filter(o => o === `write ${ST}/armed`).length).toBe(1)
    await p1; await p2
    const p3 = $.ui.press(PRESS('handoff')); await settle(() => s.pend.length > 0)
    expect(s.pend.length).toBe(1)
    s.pend.shift()!({ value: { isAnswered: true, text: 'x' } }); await p3
  })
  test('press 2 disarms, then clears', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await $.command.run(HANDOFF); expect(s.files.get(`${ST}/armed`)?.trim()).toMatch(/Z-/)
    await $.ui.render(band(false)); await $.ui.press(PRESS('fresh')); await settle(() => s.ops.includes('clear'))
    expect(s.files.get(`${ST}/armed`)).toBe('')
    expect(s.ops.indexOf('clear')).toBeGreaterThan(s.ops.lastIndexOf(`write ${ST}/armed`))
  })
})
