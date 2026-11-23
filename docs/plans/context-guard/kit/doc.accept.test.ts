// spec-master's acceptance test for cg-handoff-doc. Criteria copy it into a temp copy
// of context-guard/tests and run `claude plugin test` there; never edit it in a unit.
// The target document is docs/plans/context-guard/handoff-example.md.
import { describe, expect, mock, test } from 'claude-code/testing'
import { BUDGET, HEADINGS, PROMPT, fitBudget, parseSummary, scrub } from '../hooks/doc'

const CWD = '/work/p'
const ST = '/home/u/.claude/handoffs/-work-p'
const SESSION = { surface: 'terminal', isInteractive: true, cwd: CWD } as any
const RUN = { command: 'cg-handoff', args: '', origin: { kind: 'composer' }, presentation: { isFullscreen: true, columns: 180 } } as any
const NINE = ['Goal', 'Done', 'In progress', 'Next step', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play']
const full = (over: Record<string, string> = {}) => NINE.map(h => `## ${h}\n${over[h] ?? `${h.toUpperCase().replace(/ /g, '-')}-7`}`).join('\n\n')
const KNOWN = 'abc1234'

type W = { files: Map<string, string>; prompts: string[] }
function world(on: any, fork: () => any, extra: Record<string, string> = {}): W {
  const s: W = { files: new Map(Object.entries(extra)), prompts: [] }
  on('session.start', ($: any, e: any) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: undefined }))
  on('env.get', ($: any, e: any) => ({ value: e.name === 'HOME' ? '/home/u' : undefined }))
  on('session.cwd', () => ({ value: CWD }))
  on('fs.exists', ($: any, e: any) => ({ value: s.files.has(e.path) || [...s.files.keys()].some(k => k.startsWith(e.path + '/')) }))
  on('fs.read', ($: any, e: any) => { if (!s.files.has(e.path)) throw new Error('ENOENT'); return { value: s.files.get(e.path) } })
  on('fs.list', ($: any, e: any) => ({ value: [...new Set([...s.files.keys()].filter(k => k.startsWith(e.path + '/')).map(k => k.slice(e.path.length + 1).split('/')[0]))].sort().map(name => ({ name, kind: 'file', size: 1, isLink: false })) }))
  on('fs.write', ($: any, e: any) => { s.files.set(e.path, String(e.text)); return { value: undefined } })
  on('process.run', ($: any, e: any) => {
    const a = (e.argv ?? []).join(' '); const ok = (stdout: string) => ({ value: { exitCode: 0, stdout, stderr: '' } })
    if (a === 'git rev-parse --abbrev-ref HEAD') return ok('feat/x\n')
    if (a === 'git rev-parse --short HEAD') return ok('9828264\n')
    if (a === 'git log -1 --format=%h %s') return ok(`${KNOWN} feat: add x\n`)
    if (a === 'git status --short') return ok(' M a.ts\n?? b.md\n')
    if (a === 'git log --oneline -n 10') return ok(`${KNOWN} feat: add x\n1111111 fix: y\n2222222 docs: z\n`)
    if (a === 'git diff --shortstat HEAD') return ok(' 1 file changed, 2 insertions(+)\n')
    if (a.startsWith('git log --oneline ') && a.endsWith('..HEAD')) return ok(`${KNOWN} feat: add x\n`)
    if (a.startsWith('git cat-file -e ')) return { value: { exitCode: a.includes(KNOWN) ? 0 : 1, stdout: '', stderr: '' } }
    return ok('')
  })
  on('model.fork', ($: any, e: any) => { s.prompts.push(String(e.prompt)); return fork() })
  return s
}
const json = (s: W) => JSON.parse([...s.files.entries()].find(([k]) => /handoff-.*\.json$/.test(k))![1])
const jsonText = (s: W) => [...s.files.entries()].find(([k]) => /handoff-.*\.json$/.test(k))![1]
const md = (s: W) => [...s.files.entries()].find(([k]) => /handoff-.*\.md$/.test(k))![1]
async function handoff($: any, on: any, text: string | null, extra: Record<string, string> = {}) {
  mock.clock(on)
  const s = world(on, () => ({ value: text === null ? { isAnswered: false, reason: 'nothing-to-fork' } : { isAnswered: true, text } }), extra)
  await $.session.start(SESSION); await $.command.run(RUN); return s
}

describe('accept', () => {
  test('the prompt lists the nine headings in order and the rules', () => {
    expect(HEADINGS).toEqual(NINE)
    let at = -1
    for (const h of NINE) { const i = PROMPT.indexOf(`## ${h}\n`); expect(i).toBeGreaterThan(at); at = i }
    for (const r of ['only memory', 'Never guess', '"unknown"', '4000 characters', 'commit shas']) expect(PROMPT).toContain(r)
  })
  test('parseSummary splits the sections and names the missing ones', () => {
    expect(parseSummary(full())).toMatchObject({ sections: { Goal: 'GOAL-7', 'Next step': 'NEXT-STEP-7' }, missing: [] })
    expect(parseSummary('## Goal\ng').missing).toEqual(NINE.filter(h => h !== 'Goal'))
  })
  test('scrub redacts every listed secret pattern', () => {
    const secrets = ['sk-ant-api03-' + 'a'.repeat(40), 'sk-' + 'b'.repeat(40), 'ghp_' + 'c'.repeat(36), 'github_pat_' + 'd'.repeat(30), 'AKIA' + 'E'.repeat(16), 'xoxb-' + '1'.repeat(20), 'eyJ' + 'f'.repeat(20) + '.' + 'g'.repeat(20) + '.' + 'h'.repeat(20), '-----BEGIN RSA PRIVATE KEY-----\nMIIE\n-----END RSA PRIVATE KEY-----']
    const out = scrub(secrets.join('\n') + '\npassword: hunter2\napi_key=zzz999')
    for (const x of [...secrets, 'hunter2', 'zzz999']) expect(out).not.toContain(x)
    expect((out.match(/\[redacted:/g) ?? []).length).toBeGreaterThanOrEqual(10)
  })
  test('fitBudget keeps the JSON within BUDGET and Goal and Next step whole', () => {
    expect(BUDGET).toBe(9000)
    const big = { schema: 'context-guard-handoff/1', summary: Object.fromEntries(NINE.map(h => [h, h + ' ' + 'x'.repeat(1400)])), facts: { dirty: Array.from({ length: 60 }, (_, i) => ` M src/file-${i}.ts`), recentCommits: Array.from({ length: 10 }, (_, i) => `${i}${'0'.repeat(6)} ${'s'.repeat(70)}`) }, warnings: [] as string[] } as any
    const out = fitBudget(big)
    expect(JSON.stringify(out).length).toBeLessThanOrEqual(9000)
    expect(out.summary.Goal).toBe(big.summary.Goal); expect(out.summary['Next step']).toBe(big.summary['Next step'])
    expect(out.warnings.some((w: string) => w.startsWith('trimmed'))).toBe(true)
  })
  test('facts are collected by code from git', async ($, on) => {
    const s = await handoff($, on, full())
    expect(json(s).facts).toMatchObject({ branch: 'feat/x', head: `${KNOWN} feat: add x`, sessionStart: '9828264', dirty: [' M a.ts', '?? b.md'], diffStat: '1 file changed, 2 insertions(+)' })
    expect(json(s).facts.recentCommits).toHaveLength(3); expect(json(s).facts.commitsThisSession).toEqual([`${KNOWN} feat: add x`])
    expect(json(s)).toMatchObject({ schema: 'context-guard-handoff/1', degraded: false, reason: '' })
    expect(json(s).readFirst).toContain('FACTS were collected by code')
  })
  test('a degraded handoff keeps the facts and says why', async ($, on) => {
    const s = await handoff($, on, null)
    expect(json(s)).toMatchObject({ degraded: true, reason: 'nothing-to-fork', summary: null })
    expect(json(s).facts.head).toBe(`${KNOWN} feat: add x`)
    expect(md(s)).toContain('> Degraded handoff (nothing-to-fork)'); expect(md(s)).toContain(`${KNOWN} feat: add x`)
  })
  test('a summary missing headings degrades with their names', async ($, on) => {
    const s = await handoff($, on, '## Goal\nonly a goal')
    expect(json(s).degraded).toBe(true); expect(json(s).reason).toStartWith('summary-missing-headings: ')
    expect(json(s).reason).toContain('Next step')
  })
  test('a summary over 6000 characters degrades', async ($, on) => {
    const s = await handoff($, on, full({ Done: 'x'.repeat(6100) }))
    expect(json(s)).toMatchObject({ degraded: true, reason: 'summary-over-cap', summary: null })
  })
  test('a cited sha git does not know is flagged, a known one is not', async ($, on) => {
    const s = await handoff($, on, full({ Done: `- shipped ${KNOWN} and deadbee` }))
    expect(json(s).summary.Done).toContain('deadbee [not found in git]'); expect(json(s).summary.Done).not.toContain(`${KNOWN} [not found`)
    expect(json(s).warnings.join(' ')).toContain('deadbee')
  })
  test('secrets in the summary reach neither file', async ($, on) => {
    const s = await handoff($, on, full({ Decisions: 'token sk-ant-api03-' + 'q'.repeat(40) + ' and password: hunter2' }))
    for (const f of [md(s), jsonText(s)]) { expect(f).not.toContain('q'.repeat(40)); expect(f).not.toContain('hunter2') }
  })
  test('the md shows every summary section and fact that the json holds', async ($, on) => {
    const s = await handoff($, on, full())
    for (const v of Object.values(json(s).summary) as string[]) expect(md(s)).toContain(v)
    for (const v of [json(s).facts.head, json(s).facts.branch, ...json(s).facts.dirty.map((d: string) => d.trim())]) expect(md(s)).toContain(v)
  })
  test('the written JSON is minified, valid and within budget', async ($, on) => {
    const s = await handoff($, on, full())
    expect(jsonText(s).length).toBeLessThanOrEqual(9000); expect(jsonText(s)).not.toContain('\n  ')
    expect(s.files.get(`${ST}/armed`)?.trim()).toBe(json(s).gen)
  })
  test('the active plan and unit statuses come from the contracts and markers', async ($, on) => {
    const s = await handoff($, on, full(), {
      [`${CWD}/.claude/active-spec`]: 'session=s plan=docs/plans/p unit=u2\n',
      [`${CWD}/docs/plans/p/contracts/u1.md`]: 'Unit: u1', [`${CWD}/docs/plans/p/contracts/u2.md`]: 'Unit: u2', [`${CWD}/docs/plans/p/contracts/u2-fix1.md`]: 'Unit: u2',
      [`${CWD}/.claude/reviewed/u1.pass`]: `PASS u1 2026-11-23T00:00:00Z commit: ${KNOWN}def criteria: x\n`,
    })
    expect(json(s).facts.plan).toMatchObject({ path: 'docs/plans/p', unit: 'u2', units: [['u1', 'PASS', KNOWN], ['u2', 'open', '']], counts: { PASS: 1, FAIL: 0, open: 1 }, hidden: 0 })
  })
})
