import type { EngineInterface } from 'claude-code'
import { NOT_FOUND, PROMPT, SUMMARY_CAP, boundFacts, capSummary, fitBudget, lastStamp, markShas, parseSummary, passWins, readFirst, renderMd, scrub, scrubDeep, shaTokens, unknown } from './doc'

const TIMEOUT_MS = 90000
const ARMED = 'armed'
const SUPERSEDED = 'superseded'
const DISARMED = 'disarmed'
type Result = { ok: boolean; reason: string; degraded: boolean; path: string }
type Run = { exitCode: number; stdout: string; stderr: string }

export const keyOf = (dir: string): string => dir.replace(/[^A-Za-z0-9]/g, '-')

let tail: Promise<unknown> = Promise.resolve()
export function serial<T>(fn: () => Promise<T>): Promise<T> {
  const next = tail.then(fn)
  tail = next.catch(() => {})
  return next
}

let sessionCwd = ''
export const setCwd = (cwd: string | undefined): void => {
  sessionCwd = cwd ?? ''
}

const newGen = (): string => {
  const stamp = new Date().toISOString().replace(/[-:]/g, '').replace(/\.\d+Z$/, 'Z')
  return `${stamp}-${(Math.random().toString(36) + '000000').slice(2, 8)}`
}

async function paths($: EngineInterface) {
  const cwd = sessionCwd || (await $.session.cwd())
  if (!cwd) throw new Error('no project directory')
  const home = (await $.env.get('HOME')) ?? ''
  return { cwd, store: `${home}/.claude/handoffs/${keyOf(cwd)}` }
}

function sh($: EngineInterface, argv: string[], cwd?: string): Promise<Run> {
  return $.process.run(argv, { cwd, timeoutMs: 15000 }) as Promise<Run>
}

const why = (e: unknown): string => String((e as any)?.message ?? e).split('\n')[0]

let startHead = ''
let startWhy = 'session start not seen'
export async function noteStart($: EngineInterface): Promise<void> {
  try {
    const r = await sh($, ['git', 'rev-parse', '--short', 'HEAD'], sessionCwd || undefined)
    startHead = r.exitCode === 0 ? r.stdout.trim() : ''
    startWhy = r.exitCode !== 0 ? `git exit ${r.exitCode}` : startHead ? '' : 'git printed nothing'
  } catch (e) {
    startHead = ''
    startWhy = why(e)
  }
}

async function got<T>(bad: string[], name: string, fn: () => Promise<T>): Promise<T | string> {
  try {
    return await fn()
  } catch (e) {
    bad.push(name)
    return unknown(why(e))
  }
}

async function gitText($: EngineInterface, cwd: string, argv: string[]): Promise<string> {
  const r = await sh($, ['git', ...argv], cwd)
  if (r.exitCode !== 0) throw new Error(`git exit ${r.exitCode}`)
  return r.stdout
}

const lines = (text: string): string[] => text.split('\n').filter(l => l.trim() !== '')

async function readIfExists($: EngineInterface, path: string): Promise<string> {
  return (await $.fs.exists(path)) ? String(await $.fs.read(path)) : ''
}

async function countFiles($: EngineInterface, dir: string, prefix: string): Promise<number> {
  return ((await $.fs.list(dir)) as { name: string }[]).filter(e => e.name.startsWith(prefix)).length
}

async function unitStatus($: EngineInterface, cwd: string, id: string): Promise<string[]> {
  const pass = await readIfExists($, `${cwd}/.claude/reviewed/${id}.pass`)
  const fail = await readIfExists($, `${cwd}/.claude/reviewed/${id}.fail`)
  if (passWins(lastStamp(pass, 'PASS'), lastStamp(fail, 'FAIL'))) return [id, 'PASS', (pass.match(/commit:\s*([0-9a-f]{7,40})/)?.[1] ?? '').slice(0, 7)]
  return [id, fail.trim() ? 'FAIL' : 'open', '']
}

async function unitList($: EngineInterface, cwd: string, path: string): Promise<string[][]> {
  const names = ((await $.fs.list(`${cwd}/${path}/contracts`)) as { name: string }[]).map(e => e.name)
  const ids = names.filter(n => n.endsWith('.md')).map(n => n.slice(0, -3)).filter(n => !/-fix\d+$/.test(n))
  const units: string[][] = []
  for (const id of ids) units.push(await unitStatus($, cwd, id))
  return units
}

async function planFacts($: EngineInterface, cwd: string, bad: string[]) {
  let spec = ''
  try {
    spec = await readIfExists($, `${cwd}/.claude/active-spec`)
  } catch (e) {
    bad.push('plan')
    return unknown(why(e))
  }
  const path = spec.match(/plan=(\S+)/)?.[1]
  if (!path) return null
  return { path, unit: spec.match(/unit=(\S+)/)?.[1] ?? '', units: await got(bad, 'plan units', () => unitList($, cwd, path)) }
}

async function gitFacts($: EngineInterface, cwd: string) {
  const bad: string[] = []
  const git = (name: string, argv: string[], pick: (t: string) => unknown = t => t.trim()) =>
    got(bad, name, async () => pick(await gitText($, cwd, argv)))
  const sessionStart = startHead || unknown(startWhy)
  if (!startHead) bad.push('sessionStart', 'commitsThisSession')
  return {
    branch: await git('branch', ['rev-parse', '--abbrev-ref', 'HEAD']),
    head: await git('head', ['log', '-1', '--format=%h %s']),
    sessionStart,
    commitsThisSession: startHead ? await git('commitsThisSession', ['log', '--oneline', `${startHead}..HEAD`], lines) : sessionStart,
    dirty: await git('dirty', ['status', '--short'], lines),
    diffStat: await git('diffStat', ['diff', '--shortstat', 'HEAD']),
    recentCommits: await git('recentCommits', ['log', '--oneline', '-n', '10'], lines),
    plan: await planFacts($, cwd, bad),
    pendingReview: await got(bad, 'pendingReview', () => countFiles($, `${cwd}/.claude`, '.pending-review.')),
    wip: await got(bad, 'wip', () => countFiles($, `${cwd}/.claude`, 'wip-handoff.')),
    unreadable: bad,
  }
}

async function summarize($: EngineInterface): Promise<{ text: string; reason: string }> {
  const timeout = new Promise<{ isAnswered: false; reason: string }>(res => {
    $.clock.after(TIMEOUT_MS, () => res({ isAnswered: false, reason: 'timeout' }))
  })
  try {
    const r: any = await Promise.race([$.model.fork({ prompt: PROMPT }), timeout])
    return r?.isAnswered ? { text: String(r.text ?? ''), reason: '' } : { text: '', reason: String(r?.reason || 'unanswered') }
  } catch {
    return { text: '', reason: 'fork-error' }
  }
}

async function unknownShas($: EngineInterface, cwd: string, sections: Record<string, string>): Promise<Set<string>> {
  const bad = new Set<string>()
  for (const sha of shaTokens(Object.values(sections).join('\n')).slice(0, 20)) {
    try {
      if ((await sh($, ['git', 'cat-file', '-e', `${sha}^{commit}`], cwd)).exitCode !== 0) bad.add(sha)
    } catch {
      bad.add(sha)
    }
  }
  return bad
}

async function checkSummary($: EngineInterface, cwd: string, text: string, reason: string) {
  const warnings: string[] = []
  if (reason) return { summary: null, reason, warnings }
  if (text.length > SUMMARY_CAP) return { summary: null, reason: 'summary-over-cap', warnings }
  const parsed = parseSummary(scrub(text))
  if (parsed.missing.length) return { summary: null, reason: `summary-missing-headings: ${parsed.missing.join(',')}`, warnings }
  const capped = capSummary(parsed.sections, warnings)
  const bad = await unknownShas($, cwd, capped)
  const summary: Record<string, string> = {}
  for (const [h, body] of Object.entries(capped)) summary[h] = markShas(body, bad, NOT_FOUND)
  if (bad.size) warnings.push(`shas not found in git: ${[...bad].join(', ')}`)
  return { summary, reason: '', warnings }
}

async function setAsideNext($: EngineInterface, cwd: string, gen: string): Promise<void> {
  const next = `${cwd}/.claude/handoff/next.md`
  if (!(await $.fs.exists(next))) return
  const dir = `${cwd}/.claude/handoff/${SUPERSEDED}`
  await sh($, ['mkdir', '-p', dir])
  await sh($, ['mv', '-f', next, `${dir}/${gen}.md`])
}

async function write($: EngineInterface, source: string): Promise<Result> {
  const { cwd, store } = await paths($)
  const gen = newGen()
  const raw = await gitFacts($, cwd)
  const fork = await summarize($)
  const checked = await checkSummary($, cwd, fork.text, fork.reason)
  const created = new Date().toISOString().replace(/\.\d+Z$/, 'Z')
  const degraded = checked.reason !== ''
  const facts = boundFacts(scrubDeep(raw), checked.warnings)
  const doc = fitBudget({
    schema: 'context-guard-handoff/1', gen, created, source, project: cwd, degraded, reason: checked.reason,
    readFirst: readFirst(created, source), summary: checked.summary, facts, warnings: checked.warnings,
  })
  await sh($, ['mkdir', '-p', store])
  await $.fs.write(`${store}/handoff-${gen}.md`, renderMd(doc))
  await $.fs.write(`${store}/handoff-${gen}.json`, JSON.stringify(doc) + '\n')
  await setAsideNext($, cwd, gen)
  await $.fs.write(`${store}/${ARMED}`, gen + '\n')
  return { ok: true, reason: checked.reason, degraded, path: `${store}/handoff-${gen}.md` }
}

export function writeHandoff($: EngineInterface, source: string): Promise<Result> {
  return write($, source).catch(err => ({ ok: false, reason: String(err?.message ?? err), degraded: false, path: '' }))
}

export async function disarm($: EngineInterface): Promise<boolean> {
  const { store } = await paths($)
  let gen = ''
  try {
    gen = String(await $.fs.read(`${store}/${ARMED}`)).trim()
  } catch {}
  if (!gen) return false
  const dir = `${store}/${DISARMED}`
  await sh($, ['mkdir', '-p', dir])
  await sh($, ['mv', '-f', `${store}/handoff-${gen}.json`, `${store}/handoff-${gen}.md`, `${dir}/`])
  await $.fs.write(`${store}/${ARMED}`, '')
  return true
}
