// spec-master's acceptance test for cg-writer-fix1 (defect 2: no project directory).
// Criteria copy it into a temp copy of context-guard/tests; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'
import { serial } from '../hooks/handoff'

const RUN = { command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
function world(on: any, startCwd: string, sessionCwd: string | undefined) {
  const writes: string[] = []
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: sessionCwd }))
  on('fs.exists', () => ({ value: false }))
  on('fs.read', () => ({ value: '' }))
  on('fs.list', () => ({ value: [] }))
  on('fs.write', ($: any, e: any) => { writes.push(String(e.path)); return { value: undefined } })
  on('process.run', ($: any, e: any) => { if ((e.argv ?? [])[0] === 'mkdir') writes.push(`mkdir ${e.argv.at(-1)}`); return { value: { exitCode: 0, stdout: '', stderr: '' } } })
  on('model.fork', () => ({ value: { isAnswered: false, reason: 'nothing-to-fork' } }))
  return { writes, start: { surface: 'terminal', isInteractive: true, cwd: startCwd } as any }
}

describe('accept', () => {
  test('an empty session.start cwd falls back to $.session.cwd()', async ($, on) => {
    mock.clock(on); const w = world(on, '', '/work/p'); await $.session.start(w.start)
    const r: any = await $.command.run(RUN)
    expect(String(r.text)).toStartWith('Handoff written: /home/u/.claude/handoffs/-work-p/')
    expect(w.writes).toContain('/home/u/.claude/handoffs/-work-p/armed')
  })
  test("no project directory ('') writes nothing", async ($, on) => {
    mock.clock(on); const w = world(on, '', ''); await $.session.start(w.start)
    const r: any = await $.command.run(RUN)
    expect(r.text).toBe('Handoff not written: no project directory'); expect(w.writes).toEqual([])
  })
  test('no project directory (undefined) writes nothing', async ($, on) => {
    mock.clock(on); const w = world(on, '', undefined); await $.session.start(w.start)
    const r: any = await $.command.run(RUN)
    expect(r.text).toBe('Handoff not written: no project directory'); expect(w.writes).toEqual([])
  })
  test('serial runs one task at a time and a rejection does not block the next', async () => {
    let live = 0; let max = 0; const tick = () => Promise.resolve().then(() => undefined)
    const task = async () => { live++; max = Math.max(max, live); await tick(); await tick(); live-- }
    const a = serial(task); const b = serial(async () => { throw new Error('x') }); const c = serial(task)
    await a; await b.catch(() => undefined); await c
    expect(max).toBe(1)
  })
})
