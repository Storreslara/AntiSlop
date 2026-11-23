// spec-master's acceptance test for cg-handoff-doc-fix2 (marker and pointer grammar).
// Criteria copy it and markers.fixture.ts into a temp copy of context-guard/tests; never edit it in a unit.
import { describe, expect, mock, test } from 'claude-code/testing'
import { REAL_MARKERS } from './markers.fixture'

const CWD = '/work/p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const RUN = { command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
const NINE = ['Goal', 'Done', 'In progress', 'Next step', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play']
const FULL = NINE.map(h => `## ${h}\nnone`).join('\n\n')
const SPEC = `${CWD}/.claude/active-spec`
const R = `${CWD}/.claude/reviewed`
const C = `${CWD}/docs/plans/p/contracts`
function world(on: any, extra: Record<string, string>) {
  const files = new Map<string, string>(Object.entries(extra))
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
  mock.clock(on); const f = world(on, { [SPEC]: 'session=s1 plan=docs/plans/p unit=a\n', ...extra })
  await $.session.start(SESSION); await $.command.run(RUN)
  const j = JSON.parse([...f.entries()].find(([k]) => /handoff-.*\.json$/.test(k))![1])
  const md = [...f.entries()].find(([k]) => /handoff-.*\.md$/.test(k))![1]
  return { p: j.facts.plan, md, j }
}
const ts = (h: number) => `2026-11-23T${String(h).padStart(2, '0')}:00:00Z`

describe('accept', () => {
  test("real markers: a .fail body line starting with FAIL is not a header", async ($, on) => {
    const extra: Record<string, string> = {}
    for (const id of ['128', '150', '238', 'gh138', 'hcb-step5-measure']) {
      extra[`${C}/${id}.md`] = `Unit: ${id}`; extra[`${R}/${id}.pass`] = REAL_MARKERS[`${id}.pass`]; extra[`${R}/${id}.fail`] = REAL_MARKERS[`${id}.fail`]
    }
    const { p, md } = await plan($, on, extra)
    expect(p.units.map((u: string[]) => u.slice(0, 2))).toEqual([['128', 'PASS'], ['150', 'PASS'], ['238', 'PASS'], ['gh138', 'PASS'], ['hcb-step5-measure', 'PASS']])
    expect(p.units.find((u: string[]) => u[0] === 'gh138')[2]).toBe('15c67d7')
    expect(p.units.find((u: string[]) => u[0] === '128')[2]).toBe('')
    expect(md).toContain('5 PASS')
  })
  test('a newer real FAIL header after an older .pass is conflicting; the greatest timestamp decides', async ($, on) => {
    const { p } = await plan($, on, { [`${C}/a.md`]: 'x', [`${R}/a.pass`]: `PASS a ${ts(10)} commit: abc1234 criteria: x\n`, [`${R}/a.fail`]: `FAIL a ${ts(11)}\ntier: opus\n- d\n\nFAIL a ${ts(9)}\ntier: sonnet\n- d\n` })
    expect(p.units).toEqual([['a', 'conflicting (PASS and FAIL markers disagree; see .claude/reviewed/a.*)', '']])
  })
  test('a header-shaped body line for another id is ignored', async ($, on) => {
    const { p } = await plan($, on, { [`${C}/a.md`]: 'x', [`${R}/a.pass`]: `PASS a ${ts(10)} commit: abc1234 criteria: x\n`, [`${R}/a.fail`]: `FAIL a ${ts(9)}\ntier: sonnet\n- d\nFAIL b ${ts(12)}\nFAIL a ${ts(12)} quoted in prose\n` })
    expect(p.units).toEqual([['a', 'PASS', 'abc1234']])
  })
  test('a .pass whose line 1 is not its header, or names another id, is unknown, not open', async ($, on) => {
    const { p } = await plan($, on, { [`${C}/a.md`]: 'x', [`${C}/b.md`]: 'x', [`${R}/a.pass`]: `notes first\nPASS a ${ts(10)} commit: abc1234 criteria: x\n`, [`${R}/b.pass`]: `PASS c ${ts(10)} commit: abc1234 criteria: x\n` })
    expect(p.units).toEqual([['a', 'unknown (unparseable marker)', ''], ['b', 'unknown (unparseable marker)', '']])
  })
  test('the commit comes from line 1 of the .pass only', async ($, on) => {
    const { p } = await plan($, on, { [`${C}/a.md`]: 'x', [`${R}/a.pass`]: `PASS a ${ts(10)} criteria: bash x.sh\nNon-blocking notes:\nsee commit: 1111111 for the old shape\n` })
    expect(p.units).toEqual([['a', 'PASS', '']])
  })
  test('an active-spec that is not one session= plan= unit= line is unknown, and a valid one keeps its session', async ($, on) => {
    const bad = await plan($, on, { [SPEC]: 'plan=../../etc unit=x\n' })
    expect(String(bad.p)).toMatch(/^unknown \(.+\)$/); expect(bad.j.facts.unreadable).toContain('plan')
  })
  test('a valid active-spec records the pointer session', async ($, on) => {
    const { p } = await plan($, on, { [`${C}/a.md`]: 'x' })
    expect(p).toMatchObject({ path: 'docs/plans/p', unit: 'a', session: 's1' })
  })
})
