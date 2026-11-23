import { describe, expect, mock, test } from 'claude-code/testing'
import { keyOf, serial } from '../hooks/handoff'

describe('writer', () => {
  test('keyOf matches the consume hook rule', () => {
    expect(keyOf('/x/My Proj_1')).toBe('-x-My-Proj-1')
  })
  test('serial runs FIFO and a rejection does not block the next', async () => {
    const order: number[] = []
    const a = serial(async () => { order.push(1); throw new Error('boom') })
    const b = serial(async () => { order.push(2); return 'ok' })
    await expect(a).rejects.toThrow('boom')
    expect(await b).toBe('ok')
    expect(order).toEqual([1, 2])
  })
  for (const cwd of ['', undefined]) {
    test(`no project directory (${JSON.stringify(cwd)}) writes nothing`, async ($, on) => {
      mock.clock(on)
      const writes: string[] = []
      on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
      on('command.register', () => ({ value: undefined }))
      on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
      on('session.cwd', () => ({ value: cwd }))
      on('fs.exists', () => ({ value: false }))
      on('fs.write', ($: any, e: any) => { writes.push(String(e.path)); return { value: undefined } })
      on('process.run', () => ({ value: { exitCode: 0, stdout: '', stderr: '' } }))
      on('model.fork', () => ({ value: { isAnswered: false, reason: 'x' } }))
      await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '' } as any)
      const r: any = await $.command.run({ command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any)
      expect(r.text).toBe('Handoff not written: no project directory')
      expect(writes).toEqual([])
    })
  }
})
