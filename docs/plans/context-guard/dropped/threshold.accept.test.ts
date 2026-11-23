// spec-master's acceptance test for cg-threshold. Criteria copy it into a temp copy
// of context-guard/tests and run `claude plugin test` there; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'
import { thresholdsOf } from '../hooks/threshold'

const CWD = '/work/p'
const ST = '/home/u/.claude/handoffs/-work-p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const band = (isWorking: boolean) => ({ component: 'AbovePrompt', surface: 'terminal', requestId: 'band', viewport: { columns: 180, rows: 48, isFullscreen: true }, props: { hasSurvey: false, isCollapsed: false, isWorking, maxRows: 20, bodyColumns: 100, scroll: { offset: 0, bodyRows: 19 }, view: {} } }) as any
const at = (percent?: number) => ({ context: percent === undefined ? { window: 1000000 } : { tokens: percent * 10000, window: 1000000, percent }, rateLimits: [], cost: { usd: 0 }, changed: ['context'] }) as any

type W = { ops: string[]; files: Map<string, string>; toasts: string[] }
function world(on: any): W {
  const s: W = { ops: [], files: new Map(), toasts: [] }
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('session.measure', ($: any, e: any) => e)
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: s.files.has(e.path) }))
  on('fs.read', ($: any, e: any) => ({ value: s.files.get(e.path) ?? '' }))
  on('fs.write', ($: any, e: any) => { s.ops.push(`write ${e.path}`); s.files.set(e.path, String(e.text ?? e.content ?? '')); return { value: undefined } })
  on('process.run', ($: any, e: any) => { s.ops.push(`run ${(e.argv ?? []).join(' ')}`); return { value: { exitCode: 0, stdout: '', stderr: '' } } })
  on('model.fork', () => ({ value: { isAnswered: true, text: 'SUMMARY-7' } }))
  on('ui.toast', ($: any, e: any) => { s.toasts.push(String(e.text)); return { value: undefined } })
  on('command.run', { command: 'clear' }, () => { s.ops.push('clear'); return { value: { text: '' } } })
  on('ui.render', () => ({ type: 'Text', children: [''] }))
  return s
}
const arms = (s: W) => s.ops.filter(o => o === `write ${ST}/armed`).length
async function settle() { for (let i = 0; i < 400; i++) await Promise.resolve() }
async function measure($: any, p?: number) { await $.session.measure(at(p)); await settle() }

describe('accept', () => {
  test('a measure with no percent does nothing', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await measure($); await measure($, undefined)
    expect(s.toasts).toEqual([]); expect(s.ops).toEqual([])
  })
  test('the warning shows once at 70', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await measure($, 69); expect(s.toasts).toEqual([])
    await measure($, 70); await measure($, 75)
    expect(s.toasts.filter(t => t.startsWith('Context at ')).length).toBe(1)
  })
  test('dropping below 70 re-arms the warning', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await measure($, 70); await measure($, 60); await measure($, 72)
    expect(s.toasts.filter(t => t.startsWith('Context at ')).length).toBe(2)
  })
  test('at 80 a handoff is written once and nothing clears', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await measure($, 80); await measure($, 85)
    expect(arms(s)).toBe(1); expect(s.ops).not.toContain('clear')
    expect(s.toasts.some(t => t.startsWith('Auto handoff written'))).toBe(true)
  })
  test('no auto-write while a turn is running', async ($, on) => {
    mock.clock(on); const s = world(on); await $.session.start(SESSION)
    await $.ui.render(band(true)); await measure($, 85); expect(arms(s)).toBe(0)
    await $.ui.render(band(false)); await measure($, 86); expect(arms(s)).toBe(1)
  })
  test('thresholdsOf falls back to 70 and 80 on bad values', () => {
    expect(thresholdsOf({})).toEqual({ warn: 70, auto: 80 })
    expect(thresholdsOf({ warnAtPercent: 'x', autoAtPercent: 200 } as any)).toEqual({ warn: 70, auto: 80 })
    expect(thresholdsOf({ warnAtPercent: 50, autoAtPercent: 60 } as any)).toEqual({ warn: 50, auto: 60 })
  })
})
