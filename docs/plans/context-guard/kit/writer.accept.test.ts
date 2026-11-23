// spec-master's acceptance test for cg-writer. Criteria copy it into a temp copy
// of context-guard/tests and run `claude plugin test` there; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'
import { keyOf } from '../hooks/handoff'

const CWD = '/work/p'
const ST = '/home/u/.claude/handoffs/-work-p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const run = (args = '') => ({ command: 'cg-handoff', args, origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } }) as any

type W = { ops: string[]; files: Map<string, string>; failWrite?: RegExp; nextMd?: boolean; forks: number; maxForks: number }
function world(on: any, fork: () => any, w: Partial<W> = {}): W {
  const s: W = { ops: [], files: new Map(), forks: 0, maxForks: 0, ...w }
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: e.path === `${CWD}/.claude/handoff/next.md` ? !!s.nextMd : s.files.has(e.path) }))
  on('fs.read', ($: any, e: any) => ({ value: s.files.get(e.path) ?? '' }))
  on('fs.write', ($: any, e: any) => {
    if (s.failWrite?.test(e.path)) throw new Error('disk full')
    s.ops.push(`write ${e.path}`); s.files.set(e.path, String(e.text ?? e.content ?? '')); return { value: undefined }
  })
  on('process.run', ($: any, e: any) => {
    const argv: string[] = e.argv ?? e[0] ?? []
    s.ops.push(`run ${argv.join(' ')}`)
    if (argv[0] === 'git') return { value: { exitCode: 0, stdout: argv[1] === 'log' ? 'abc123 feat: GITLOG-7\n' : ' M GITSTATUS-7\n', stderr: '' } }
    return { value: { exitCode: 0, stdout: '', stderr: '' } }
  })
  on('model.fork', async () => { s.forks++; s.maxForks = Math.max(s.maxForks, s.forks); try { return await fork() } finally { s.forks-- } })
  return s
}
const json = (s: W) => JSON.parse([...s.files.entries()].find(([k]) => /handoff-.*\.json$/.test(k))?.[1] ?? '{}')
const md = (s: W) => [...s.files.entries()].find(([k]) => /handoff-.*\.md$/.test(k))?.[1] ?? ''
const GEN = /^\d{8}T\d{6}Z-[a-z0-9]{6}$/

describe('accept', () => {
  test('answered fork writes md and json, then arms last', async ($, on) => {
    mock.clock(on); const s = world(on, () => ({ value: { isAnswered: true, text: '## Work completed\nSUMMARY-7' } }))
    await $.session.start(SESSION)
    const r: any = await $.command.run(run())
    expect(String(r.text)).toStartWith('Handoff written: ')
    const writes = s.ops.filter(o => o.startsWith('write '))
    expect(writes.at(-1)).toBe(`write ${ST}/armed`)
    const gen = s.files.get(`${ST}/armed`)!.trim()
    expect(gen).toMatch(GEN)
    expect(writes).toContain(`write ${ST}/handoff-${gen}.json`); expect(writes).toContain(`write ${ST}/handoff-${gen}.md`)
    expect(json(s)).toMatchObject({ gen, source: 'command', degraded: false, reason: '', project: CWD })
    expect(md(s)).toContain('SUMMARY-7'); expect(md(s)).toContain('GITLOG-7')
  })
  test('nothing-to-fork writes a degraded handoff with git facts', async ($, on) => {
    mock.clock(on); const s = world(on, () => ({ value: { isAnswered: false, reason: 'nothing-to-fork' } }))
    await $.session.start(SESSION)
    const r: any = await $.command.run(run())
    expect(String(r.text)).toContain('degraded: nothing-to-fork')
    expect(json(s)).toMatchObject({ degraded: true, reason: 'nothing-to-fork', summary: '' })
    expect(json(s).git.log).toContain('GITLOG-7'); expect(json(s).git.status).toContain('GITSTATUS-7')
    expect(s.files.get(`${ST}/armed`)!.trim()).toMatch(GEN)
  })
  test('a fork still running at 90 s gives a degraded handoff', async ($, on) => {
    const clock = mock.clock(on); const s = world(on, () => new Promise(() => {}))
    await $.session.start(SESSION)
    let r: any; const p = $.command.run(run()).then(x => { r = x })
    await clock.advance(89_999); await Promise.resolve()
    expect(r).toBe(undefined)
    await clock.advance(1); for (let i = 0; i < 20 && r === undefined; i++) await Promise.resolve()
    expect(String(r?.text)).toContain('degraded: timeout')
    expect(json(s)).toMatchObject({ degraded: true, reason: 'timeout' })
    void p
  })
  test('a failed json write leaves armed unwritten', async ($, on) => {
    mock.clock(on); const s = world(on, () => ({ value: { isAnswered: true, text: 'x' } }), { failWrite: /\.json$/ })
    await $.session.start(SESSION)
    const r: any = await $.command.run(run())
    expect(String(r.text)).toStartWith('Handoff not written: ')
    expect(s.files.has(`${ST}/armed`)).toBe(false)
  })
  test('a pending typed next.md is set aside before arming', async ($, on) => {
    mock.clock(on); const s = world(on, () => ({ value: { isAnswered: true, text: 'x' } }), { nextMd: true })
    await $.session.start(SESSION)
    await $.command.run(run())
    const gen = s.files.get(`${ST}/armed`)!.trim()
    const mv = s.ops.findIndex(o => o === `run mv -f ${CWD}/.claude/handoff/next.md ${CWD}/.claude/handoff/superseded/${gen}.md`)
    expect(mv).toBeGreaterThan(-1)
    expect(mv).toBeLessThan(s.ops.indexOf(`write ${ST}/armed`))
  })
  test('disarm moves the generation and empties armed', async ($, on) => {
    mock.clock(on); const s = world(on, () => ({ value: { isAnswered: true, text: 'x' } }))
    await $.session.start(SESSION)
    await $.command.run(run()); const gen = s.files.get(`${ST}/armed`)!.trim()
    const r: any = await $.command.run(run('disarm'))
    expect(r.text).toBe('Handoff disarmed')
    expect(s.files.get(`${ST}/armed`)).toBe('')
    expect(s.ops).toContain(`run mv -f ${ST}/handoff-${gen}.json ${ST}/handoff-${gen}.md ${ST}/disarmed/`)
  })
  test('serial: a second write waits for the first', async ($, on) => {
    mock.clock(on); const pend: ((v: unknown) => void)[] = []
    const s = world(on, () => new Promise(res => { pend.push(res) }))
    await $.session.start(SESSION)
    let done = 0
    $.command.run(run()).then(() => { done++ }); $.command.run(run()).then(() => { done++ })
    for (let i = 0; i < 2000 && done < 2; i++) { while (pend.length) pend.shift()!({ value: { isAnswered: true, text: 'x' } }); await Promise.resolve() }
    expect(done).toBe(2)
    expect(s.maxForks).toBe(1)
  })
  test('project key replaces every non-alphanumeric character', () => {
    expect(keyOf('/home/sebas/AntiSlop')).toBe('-home-sebas-AntiSlop')
    expect(keyOf('/a b/c.d_e')).toBe('-a-b-c-d-e')
  })
})
