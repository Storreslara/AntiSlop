import type { EngineInterface } from 'claude-code'

const TIMEOUT_MS = 90000
const ARMED = 'armed'
const SUPERSEDED = 'superseded'
const DISARMED = 'disarmed'
const PROMPT =
  'Write a handoff for the next session, as markdown with these sections: Work completed, Current state, Decisions made, Open questions, Next steps. Use no tools; answer from this conversation only.'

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

async function gitFacts($: EngineInterface, cwd: string) {
  const out = async (argv: string[]) => {
    try {
      return (await sh($, ['git', ...argv], cwd)).stdout.trim()
    } catch {
      return ''
    }
  }
  return { log: await out(['log', '--oneline', '-n', '10']), status: await out(['status', '--short']) }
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

const render = (summary: string, git: { log: string; status: string }, reason: string): string =>
  [
    reason ? `> Degraded handoff (${reason}): git facts only.\n` : summary,
    '## Git log\n' + git.log,
    '## Git status\n' + git.status,
  ].join('\n\n') + '\n'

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
  const git = await gitFacts($, cwd)
  const { text, reason } = await summarize($)
  const degraded = reason !== ''
  const json = { gen, source, degraded, reason, project: cwd, summary: text, git, created: new Date().toISOString() }
  await sh($, ['mkdir', '-p', store])
  await $.fs.write(`${store}/handoff-${gen}.md`, render(text, git, reason))
  await $.fs.write(`${store}/handoff-${gen}.json`, JSON.stringify(json, null, 2) + '\n')
  await setAsideNext($, cwd, gen)
  await $.fs.write(`${store}/${ARMED}`, gen + '\n')
  return { ok: true, reason, degraded, path: `${store}/handoff-${gen}.md` }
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
