// spec-master's acceptance test for cg-handoff-doc-fix1. Criteria copy it into a temp copy
// of context-guard/tests; never edit it in a unit. Target: docs/plans/context-guard/handoff-example.md.
import { describe, expect, mock, test } from 'claude-code/testing'
import { scrub } from '../hooks/doc'

const CWD = '/work/p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const RUN = { command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
const NINE = ['Goal', 'Done', 'In progress', 'Next step', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play']
const full = (over: Record<string, string> = {}) => NINE.map(h => `## ${h}\n${over[h] ?? 'none'}`).join('\n\n')
type O = { gitExit?: Record<string, number>; listThrows?: boolean; files?: Record<string, string>; log?: string; status?: string }
function world(on: any, text: string | null, o: O = {}) {
  const files = new Map<string, string>(Object.entries(o.files ?? {}))
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: files.has(e.path) || [...files.keys()].some(k => k.startsWith(e.path + '/')) }))
  on('fs.read', ($: any, e: any) => { if (!files.has(e.path)) throw new Error('ENOENT'); return { value: files.get(e.path) } })
  on('fs.list', ($: any, e: any) => { if (o.listThrows) throw new Error('EACCES'); return { value: [...new Set([...files.keys()].filter(k => k.startsWith(e.path + '/')).map(k => k.slice(e.path.length + 1).split('/')[0]))].sort().map(name => ({ name, kind: 'file', size: 1, isLink: false })) } })
  on('fs.write', ($: any, e: any) => { files.set(e.path, String(e.text)); return { value: undefined } })
  on('process.run', ($: any, e: any) => {
    const a: string[] = e.argv ?? []; const key = a.slice(1, 3).join(' ')
    const code = o.gitExit?.[key] ?? o.gitExit?.['*']
    if (a[0] === 'git' && code !== undefined && a[1] !== 'cat-file') return { value: { exitCode: code, stdout: '', stderr: 'fatal' } }
    const ok = (stdout: string) => ({ value: { exitCode: 0, stdout, stderr: '' } })
    if (key === 'rev-parse --abbrev-ref') return ok('main\n')
    if (key === 'rev-parse --short') return ok('1234567\n')
    if (key === 'log -1') return ok(`${(o.log ?? 'abc1234 feat: x').split('\n')[0]}\n`)
    if (key === 'status --short') return ok(o.status ?? ' M a.ts\n')
    if (key === 'diff --shortstat') return ok(' 1 file changed\n')
    if (a[1] === 'log') return ok((o.log ?? 'abc1234 feat: x') + '\n')
    if (a[1] === 'cat-file') return { value: { exitCode: /abc1234/.test(a[3] ?? '') ? 0 : 1, stdout: '', stderr: '' } }
    return ok('')
  })
  on('model.fork', () => ({ value: text === null ? { isAnswered: false, reason: 'nothing-to-fork' } : { isAnswered: true, text } }))
  return files
}
const pick = (f: Map<string, string>, re: RegExp) => [...f.entries()].find(([k]) => re.test(k))![1]
async function run($: any, on: any, text: string | null, o: O = {}) {
  mock.clock(on); const f = world(on, text, o); await $.session.start(SESSION); await $.command.run(RUN)
  return { f, md: pick(f, /handoff-.*\.md$/), jt: pick(f, /handoff-.*\.json$/), j: JSON.parse(pick(f, /handoff-.*\.json$/)) }
}
const UNK = /^unknown \(.+\)$/

describe('accept', () => {
  test('a failed git status is unknown, not none', async ($, on) => {
    const { j, md } = await run($, on, full(), { gitExit: { 'status --short': 128 } })
    expect(j.facts.dirty).toMatch(UNK); expect(j.facts.dirty).toContain('128')
    expect(j.facts.unreadable).toContain('dirty'); expect(md).not.toContain('Uncommitted: none')
  })
  test('every git fact that fails is unknown, and the doc is still written', async ($, on) => {
    const { j, f } = await run($, on, full(), { gitExit: { '*': 1 } })
    for (const k of ['branch', 'head', 'dirty', 'diffStat', 'recentCommits']) expect(String(j.facts[k])).toMatch(UNK)
    expect([...f.keys()].some(k => k.endsWith('/armed'))).toBe(true)
  })
  test('a failed fs.list makes the counts and the units unknown', async ($, on) => {
    const { j, md } = await run($, on, full(), { listThrows: true, files: { [`${CWD}/.claude/active-spec`]: 'session=s plan=docs/plans/p unit=u1\n', [`${CWD}/.claude/.pending-review.x`]: '1' } })
    expect(String(j.facts.pendingReview)).toMatch(UNK); expect(String(j.facts.wip)).toMatch(UNK); expect(String(j.facts.plan.units)).toMatch(UNK)
    expect(md).not.toContain('Pending review: 0'); expect(md).not.toContain('Units: none')
  })
  test('scrub removes the reviewed secret shapes and keeps the text around them', () => {
    const cases: [string, string][] = [
      ['DB_PASSWORD=hunter2 client_secret: s3cr3tval npm test', 'hunter2|s3cr3tval'],
      ['OPENAI_API_KEY=sk-proj-LEAKLEAKLEAKLEAKLEAK_x-y', 'LEAK'],
      ['access_token=tok123abc', 'tok123abc'], ['Authorization: Bearer abc.def-ghi_jkl123', 'abc.def-ghi_jkl123'],
      ['postgres://user:pa55word@db.local/app', 'pa55word'], ['export AWS_SECRET_ACCESS_KEY="wJalrXUtnFEMI"', 'wJalrXUtnFEMI'],
      ['{"password": "x1y2z3"}', 'x1y2z3'], ['apikey: zz99zz', 'zz99zz'], ['sk-ant-api03-' + 'Q'.repeat(30), 'Q'.repeat(30)],
    ]
    for (const [input, leak] of cases) expect(scrub(input)).not.toMatch(new RegExp(leak))
    expect(scrub('DB_PASSWORD=hunter2 client_secret: s3cr3tval npm test')).toContain('npm test')
    expect(scrub('postgres://user:pa55word@db.local/app')).toContain('db.local/app')
  })
  test('facts are scrubbed too', async ($, on) => {
    const { md, jt } = await run($, on, full(), { log: 'abc1234 ci: set OPENAI_API_KEY=sk-proj-LEAKLEAKLEAKLEAKLEAK', status: ' M https://u:hunter9@git.example/x\n' })
    for (const t of [md, jt]) { expect(t).not.toContain('LEAKLEAK'); expect(t).not.toContain('hunter9') }
  })
  test('Goal over 600 and Next step over 1500 are truncated with a warning', async ($, on) => {
    const { j } = await run($, on, full({ Goal: 'g'.repeat(700), 'Next step': 'n'.repeat(1600) }))
    expect(j.degraded).toBe(false)
    expect(j.summary.Goal).toBe('g'.repeat(600) + ' [truncated]'); expect(j.summary['Next step']).toBe('n'.repeat(1500) + ' [truncated]')
    expect(j.warnings.join(' ')).toContain('truncated summary Goal'); expect(j.warnings.join(' ')).toContain('truncated summary Next step')
  })
  test('the worst case stays within 9000 characters and the facts within 3200', async ($, on) => {
    const shas = Array.from({ length: 20 }, (_, i) => (0xdead000 + i).toString(16)).join(' ')
    const text = full({ Goal: 'g'.repeat(600), 'Next step': 'n'.repeat(1500), Done: shas + ' ' + 'd'.repeat(600), 'In progress': 'p'.repeat(700), Decisions: 'q'.repeat(700), 'Open questions': 'o'.repeat(500), 'Problems found': 'b'.repeat(500), 'Tests and checks': 't'.repeat(300), 'Files in play': 'f'.repeat(200) })
    expect(text.length).toBeLessThanOrEqual(6000)
    const files: Record<string, string> = { [`${CWD}/.claude/active-spec`]: 'session=s plan=docs/plans/p unit=u1\n' }
    for (let i = 1; i <= 60; i++) { files[`${CWD}/docs/plans/p/contracts/unit-number-${i}.md`] = 'x'; if (i <= 30) files[`${CWD}/.claude/reviewed/unit-number-${i}.pass`] = `PASS unit-number-${i} 2026-11-23T00:00:00Z commit: abc1234 criteria: x\n` }
    const log = Array.from({ length: 30 }, (_, i) => `abc1234 ${'s'.repeat(150)} ${i}`).join('\n')
    const status = Array.from({ length: 40 }, (_, i) => ` M src/${'p'.repeat(110)}-${i}.ts`).join('\n') + '\n'
    const { jt, j } = await run($, on, text, { files, log, status })
    expect(jt.trim().length).toBeLessThanOrEqual(9000); expect(JSON.stringify(j.facts).length).toBeLessThanOrEqual(3200)
    expect(j.facts.plan.counts).toEqual({ PASS: 30, FAIL: 0, open: 30 })
    expect(j.facts.plan.units.length).toBeLessThanOrEqual(10); expect(j.facts.plan.hidden).toBe(50)
    expect(j.summary.Goal).toBe('g'.repeat(600)); expect(j.summary['Next step']).toBe('n'.repeat(1500))
  })
  test('a newer .fail than the .pass is conflicting, and a newer .pass is PASS', async ($, on) => {
    const files = { [`${CWD}/.claude/active-spec`]: 'session=s plan=docs/plans/p unit=a\n', [`${CWD}/docs/plans/p/contracts/a.md`]: 'x', [`${CWD}/docs/plans/p/contracts/b.md`]: 'x',
      [`${CWD}/.claude/reviewed/a.pass`]: 'PASS a 2026-11-23T10:00:00Z commit: abc1234 criteria: x\n', [`${CWD}/.claude/reviewed/a.fail`]: 'FAIL a 2026-11-23T09:00:00Z\ntier: sonnet\n- d\n\nFAIL a 2026-11-23T11:00:00Z\ntier: sonnet\n- d\n',
      [`${CWD}/.claude/reviewed/b.fail`]: 'FAIL b 2026-11-23T10:00:00Z\ntier: sonnet\n- d\n', [`${CWD}/.claude/reviewed/b.pass`]: 'PASS b 2026-11-23T12:00:00Z commit: abc1234 criteria: x\n' }
    const { j } = await run($, on, full(), { files })
    expect(j.facts.plan.units).toEqual([['a', 'conflicting (PASS and FAIL markers disagree; see .claude/reviewed/a.*)', ''], ['b', 'PASS', 'abc1234']])
  })
})
