// spec-master's acceptance test for cg-doc-status. Criteria copy it and markers-status.fixture.ts into a temp
// copy of context-guard/tests; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'
import { STATUS_MARKERS } from './markers-status.fixture'

const CWD = '/work/p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const RUN = { command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
const FULL = ['Goal', 'Done', 'In progress', 'Next step', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play'].map(h => `## ${h}\nnone`).join('\n\n')
const R = `${CWD}/.claude/reviewed`, C = `${CWD}/docs/plans/p/contracts`
const CONF = (id: string) => `conflicting (PASS and FAIL markers disagree; see .claude/reviewed/${id}.*)`
const ts = (h: number) => `2026-11-23T${String(h).padStart(2, '0')}:00:00Z`
function world(on: any, extra: Record<string, string>) {
  const files = new Map<string, string>(Object.entries({ [`${CWD}/.claude/active-spec`]: 'session=s1 plan=docs/plans/p unit=a\n', ...extra }))
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: files.has(e.path) || [...files.keys()].some(k => k.startsWith(e.path + '/')) }))
  on('fs.read', ($: any, e: any) => { if (!files.has(e.path)) throw new Error('ENOENT'); return { value: files.get(e.path) } })
  on('fs.list', ($: any, e: any) => ({ value: [...new Set([...files.keys()].filter(k => k.startsWith(e.path + '/')).map(k => k.slice(e.path.length + 1).split('/')[0]))].sort().map(name => ({ name, kind: 'file', size: 1, isLink: false })) }))
  on('fs.write', ($: any, e: any) => { files.set(e.path, String(e.text)); return { value: undefined } })
  on('process.run', () => ({ value: { exitCode: 0, stdout: 'abc1234 x\n', stderr: '' } }))
  on('model.fork', () => ({ value: { isAnswered: true, text: FULL } }))
  return files
}
async function plan($: any, on: any, extra: Record<string, string>) {
  mock.clock(on); const f = world(on, extra); await $.session.start(SESSION); await $.command.run(RUN)
  const j = JSON.parse([...f.entries()].find(([k]) => /handoff-.*\.json$/.test(k))![1])
  return { p: j.facts.plan, md: [...f.entries()].find(([k]) => /handoff-.*\.md$/.test(k))![1] }
}
const unit = (id: string, pass?: string, fail?: string) => ({ [`${C}/${id}.md`]: 'x', ...(pass ? { [`${R}/${id}.pass`]: pass } : {}), ...(fail ? { [`${R}/${id}.fail`]: fail } : {}) })

describe('accept', () => {
  test('real markers: a .pass naming the FAIL it fixed is PASS; a newer FAIL it does not name is conflicting', async ($, on) => {
    const m = STATUS_MARKERS; const { p, md } = await plan($, on, { ...unit('128', m['128.pass'], m['128.fail']), ...unit('244', m['244.pass'], m['244.fail']), ...unit('abt-u07', m['abt-u07.pass'], m['abt-u07.fail']), ...unit('abt-u10', m['abt-u10.pass'], m['abt-u10.fail']) })
    expect(p.units.map((u: string[]) => u.slice(0, 2))).toEqual([['128', 'PASS'], ['244', 'PASS'], ['abt-u07', CONF('abt-u07')], ['abt-u10', CONF('abt-u10')]])
    expect(p.counts).toMatchObject({ PASS: 2, FAIL: 0, open: 0, conflicting: 2 }); expect(md).toContain('2 conflicting')
  })
  test('pass-then-fail without a citation is conflicting; fail-then-pass is PASS; fail only is FAIL', async ($, on) => {
    const { p } = await plan($, on, { ...unit('a', `PASS a ${ts(10)} commit: abc1234 criteria: x\n`, `FAIL a ${ts(11)}\ntier: opus\n- d\n`), ...unit('b', `PASS b ${ts(12)} commit: abc1234 criteria: x\n`, `FAIL b ${ts(11)}\ntier: opus\n- d\n`), ...unit('c', undefined, `FAIL c ${ts(11)}\ntier: opus\n- d\n`) })
    expect(p.units).toEqual([['a', CONF('a'), ''], ['b', 'PASS', 'abc1234'], ['c', 'FAIL', '']])
  })
  test('the commit is the field right after the timestamp, nowhere else', async ($, on) => {
    const { p } = await plan($, on, { ...unit('a', `PASS a ${ts(10)} commit: none criteria: git show commit: deadbee1 x\n`), ...unit('b', `PASS b ${ts(10)} criteria: grep ' commit: abcdef1 ' log\n`), ...unit('c', `PASS c ${ts(10)} commit: abc1234 criteria: x\n`) })
    expect(p.units).toEqual([['a', 'PASS', ''], ['b', 'PASS', ''], ['c', 'PASS', 'abc1234']])
  })
  test('impossible timestamps are not headers', async ($, on) => {
    const { p } = await plan($, on, { ...unit('a', `PASS a ${ts(10)} commit: abc1234 criteria: x\n`, `FAIL a ${ts(12)}\n\nFAIL a 2026-13-45T99:99:99Z\n\nFAIL a ${ts(8)}\n`), ...unit('b', 'PASS b 2026-02-30T10:00:00Z commit: abc1234 criteria: x\n'), ...unit('c', `PASS c ${ts(10)} commit: abc1234 criteria: x\n`, 'FAIL c 2026-13-45T99:99:99Z\n') })
    expect(p.units).toEqual([['a', CONF('a'), ''], ['b', 'unknown (unparseable marker)', ''], ['c', 'unknown (unparseable marker)', '']])
    expect(p.counts).toMatchObject({ conflicting: 1, unknown: 2 })
  })
})
