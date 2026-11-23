export const BUDGET = 9000
export const SUMMARY_CAP = 6000
export const GOAL_CAP = 600
export const NEXT_CAP = 1500
export const FACTS_CAP = 3200
export const ITEM_CAP = 80
export const COMMITS_CAP = 8
export const DIRTY_CAP = 10
export const RECENT_CAP = 5
export const UNITS_LIST_ALL = 12
export const UNITS_SHOWN = 10
export const NOT_FOUND = ' [not found in git]'
export const TRUNCATED = ' [truncated]'
export const unknown = (reason: string): string => `unknown (${reason})`
export const passWins = (p: string, f: string): boolean => p !== '' && (f === '' || Date.parse(p) > Date.parse(f))
export const CONFLICT = (id: string): string => `conflicting (PASS and FAIL markers disagree; see .claude/reviewed/${id}.*)`
export const countKey = (s: string): string => (s.startsWith('conflicting (') ? 'conflicting' : s.startsWith('unknown (') ? 'unknown' : s)
export const commitOf = (first: string): string => (first.match(/^PASS \S+ \S+ commit: ([0-9a-f]{7,40})(?= |$)/)?.[1] ?? '').slice(0, 7)
const realTs = (t: string): boolean => !Number.isNaN(Date.parse(t)) && new Date(t).toISOString().slice(0, 19) === t.slice(0, 19)
const TS = '\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}(\\.\\d+)?Z'
const esc = (s: string): string => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
const passRe = (id: string): RegExp => new RegExp(`^PASS ${esc(id)} (${TS})( .*)?$`)
const failRe = (id: string): RegExp => new RegExp(`^FAIL ${esc(id)} (${TS})$`, 'gm')
export const latest = (xs: string[]): string => xs.sort((a, b) => Date.parse(a) - Date.parse(b)).pop() ?? ''

export function passHeader(id: string, text: string): { ts: string; commit: string } | null {
  const first = text.split('\n')[0] ?? ''
  const m = first.match(passRe(id))
  return m && realTs(m[1]) ? { ts: m[1], commit: commitOf(first) } : null
}

export function unitVerdict(id: string, pass: string, fail: string): string[] {
  const p = passHeader(id, pass)
  const fails = [...fail.matchAll(failRe(id))].map(m => m[1]).filter(realTs)
  if ((pass.trim() && !p) || (fail.trim() && !fails.length)) return [id, unknown('unparseable marker'), '']
  const f = latest(fails)
  if (p && passWins(p.ts, f)) return [id, 'PASS', p.commit]
  if (p && f) {
    if (pass.includes(f)) return [id, 'PASS', p.commit]
    return [id, CONFLICT(id), '']
  }
  return [id, f ? 'FAIL' : 'open', '']
}

const POINTER = /^session=(\S+) plan=(docs\/plans\/(?!\.)[A-Za-z0-9_-][A-Za-z0-9._-]*) unit=(\S+)$/
export function parsePointer(text: string): { session: string; path: string; unit: string } | null {
  const m = text.replace(/\r?\n$/, '').match(POINTER)
  return m ? { session: m[1], path: m[2], unit: m[3] } : null
}

export const HEADINGS = ['Goal', 'Done', 'In progress', 'Next step', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play']
const ORDER = ['Goal', 'Next step', 'In progress', 'Done', 'Decisions', 'Open questions', 'Problems found', 'Tests and checks', 'Files in play']

export const PROMPT = `
You are writing the handoff that the next session will read as its only memory of this one. It cannot ask you anything. Use no tools; answer only from this conversation.
Write markdown with exactly these nine headings, in this order, and nothing before the first one:
## Goal

## Done

## In progress

## Next step

## Decisions

## Open questions

## Problems found

## Tests and checks

## Files in play

Rules:
- Be specific and verifiable: cite commit shas, file paths, unit ids, commands and their exit codes or verdicts. Do not describe what you can cite.
- Goal: the user's goal and how they will judge it done, in one or two lines.
- Done: only what is finished, each line with its proof (sha, PASS verdict, test result).
- In progress: what is half-done and exactly where it stopped.
- Next step: exactly one concrete action (a command, or a file and what to change).
- Decisions: what was decided and by whom (user or agent); quote the user's own words for preferences and constraints, briefly.
- Open questions: what is undecided, with the options.
- Problems found: blockers, bugs, surprises, and approaches tried and rejected, with why.
- Tests and checks: the last result of each command run, as command -> result.
- Files in play: paths being changed or that matter next.
- Write "none" when a section is empty and "unknown" when you do not know. Never guess a sha, path or result.
- No secrets, no transcript excerpts, no pleasantries. At most 8 bullets per section and 4000 characters in total.`.trimStart()

const SECRETS: [string, RegExp][] = [
  ['private-key', /-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----/g],
  ['anthropic-key', /sk-ant-[A-Za-z0-9_-]{20,}/g],
  ['api-key', /sk-[A-Za-z0-9_-]{20,}/g],
  ['bearer', /\bBearer +[A-Za-z0-9._~+\/=-]{10,}/gi],
  ['url-credentials', /(?<=:\/\/)[^\s\/:@]+:[^\s\/@]+@/g],
  ['github-token', /gh[pousr]_[A-Za-z0-9]{36,}/g],
  ['github-pat', /github_pat_[A-Za-z0-9_]{22,}/g],
  ['aws-key', /AKIA[0-9A-Z]{16}/g],
  ['slack-token', /xox[baprs]-[A-Za-z0-9-]{10,}/g],
  ['jwt', /eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/g],
]
const ASSIGNMENT = /((?:password|passwd|secret|token|api_?key)[A-Za-z0-9_.-]*["']?[ \t]*[:=][ \t]*)("[^"\n]*"|'[^'\n]*'|[^\s"']+)/gi

export function scrub(text: string): string {
  let out = text
  for (const [kind, re] of SECRETS) out = out.replace(re, `[redacted:${kind}]`)
  return out.replace(ASSIGNMENT, '$1[redacted:assignment]')
}

export function scrubDeep(v: any): any {
  if (typeof v === 'string') return scrub(v)
  if (Array.isArray(v)) return v.map(scrubDeep)
  if (v && typeof v === 'object') return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, scrubDeep(x)]))
  return v
}

export function capSummary(sections: Record<string, string>, warnings: string[]): Record<string, string> {
  const out = { ...sections }
  for (const [h, n] of [['Goal', GOAL_CAP], ['Next step', NEXT_CAP]] as const) {
    if (out[h].length <= n) continue
    warnings.push(`truncated summary ${h} ${out[h].length} to ${n}`)
    out[h] = out[h].slice(0, n) + TRUNCATED
  }
  return out
}

export function parseSummary(text: string): { sections: Record<string, string>; missing: string[] } {
  const found: Record<string, string> = {}
  const parts = text.split(/^## +(.+?) *$/m)
  for (let i = 1; i < parts.length; i += 2) if (HEADINGS.includes(parts[i])) found[parts[i]] = parts[i + 1].trim()
  const sections: Record<string, string> = {}
  for (const h of ORDER) if (h in found) sections[h] = found[h]
  return { sections, missing: HEADINGS.filter(h => !(h in found)) }
}

const SHA = /\b[0-9a-f]{7,40}\b/g
export const shaTokens = (text: string): string[] => [...new Set(text.match(SHA) ?? [])].filter(t => !/^\d+$/.test(t))

export const markShas = (text: string, unknown: Set<string>, mark: string): string =>
  text.replace(SHA, t => (unknown.has(t) ? t + mark : t))

export const readFirst = (created: string, source: string): string =>
  `Session handoff from ${created} (${source}). FACTS were collected by code from git and .claude at write time and are reliable; one that could not be read says unknown (reason). SUMMARY is the previous model's account: treat it as a lead, and check a claim (git log, the file, the test) before acting on it. Start with Next step.`

const size = (d: any): number => JSON.stringify(d).length
const SHORT = 120

const cap = (s: any): any => (typeof s === 'string' && s.length > ITEM_CAP ? s.slice(0, ITEM_CAP - 3) + '...' : s)

function boundPlan(p: any, k: number, warns: string[]): any {
  if (!Array.isArray(p.units)) return { ...p, path: cap(p.path), unit: cap(p.unit) }
  const counts: Record<string, number> = { PASS: 0, FAIL: 0, open: 0 }
  for (const u of p.units) {
    const k = countKey(u[1])
    if (k in counts || k === 'conflicting' || k === 'unknown') counts[k] = (counts[k] ?? 0) + 1
  }
  const all = p.units.length <= UNITS_LIST_ALL
  const shown = all ? p.units : p.units.filter((u: string[]) => u[1] !== 'PASS').slice(0, Math.floor(UNITS_SHOWN / k))
  if (!all) warns.push(`trimmed plan units ${p.units.length} to ${shown.length}`)
  return { path: cap(p.path), unit: cap(p.unit), session: cap(p.session), counts, units: shown.map((u: string[]) => u.map(cap)), hidden: p.units.length - shown.length }
}

function bound(f: any, k: number, warns: string[]): any {
  const list = (key: string, n: number): any => {
    const xs = f[key]
    if (!Array.isArray(xs)) return xs
    const m = Math.floor(n / k)
    if (xs.length <= m) return xs.map(cap)
    warns.push(`trimmed ${key} ${xs.length} to ${m}`)
    return [...xs.slice(0, m).map(cap), `(+${xs.length - m} more)`]
  }
  return {
    ...f, branch: cap(f.branch), head: cap(f.head), sessionStart: cap(f.sessionStart), diffStat: cap(f.diffStat),
    commitsThisSession: list('commitsThisSession', COMMITS_CAP), dirty: list('dirty', DIRTY_CAP), recentCommits: list('recentCommits', RECENT_CAP),
    plan: f.plan && typeof f.plan === 'object' ? boundPlan(f.plan, k, warns) : f.plan,
  }
}

export function boundFacts(f: any, warnings: string[]): any {
  for (let k = 1; ; k *= 2) {
    const warns: string[] = []
    const out = bound(f, k, warns)
    if (size(out) <= FACTS_CAP || k >= 8) { warnings.push(...warns); return out }
  }
}

export function fitBudget(input: any): any {
  const d = structuredClone(input)
  const f = d.facts ?? {}
  const cut = (what: string, from: number, to: number) => d.warnings.push(`trimmed ${what} ${from} to ${to}`)
  const shrink = (key: string, n: number) => {
    if (size(d) <= BUDGET || !Array.isArray(f[key]) || f[key].length <= n) return
    const from = f[key].length
    f[key] = f[key].slice(0, n)
    cut(key, from, n)
  }
  shrink('recentCommits', 5); shrink('dirty', 15); shrink('recentCommits', 3); shrink('dirty', 5)
  if (size(d) > BUDGET && f.commitsThisSession?.length > 10) {
    const from = f.commitsThisSession.length
    f.commitsThisSession = [...f.commitsThisSession.slice(0, 10), `(+${from - 10} more)`]
    cut('commitsThisSession', from, 10)
  }
  for (const h of [...ORDER].reverse()) {
    if (size(d) <= BUDGET) break
    const s = d.summary?.[h]
    if (h === 'Goal' || h === 'Next step' || typeof s !== 'string' || s.length <= SHORT) continue
    d.summary[h] = s.slice(0, SHORT) + ' [trimmed]'
    cut(`summary ${h}`, s.length, SHORT)
  }
  return d
}

const line = (xs: string[] | string, none = 'none'): string => (typeof xs === 'string' ? xs : xs.length ? xs.join('; ') : none)

function planLine(p: any): string {
  if (!p) return 'none'
  if (typeof p === 'string') return p
  const head = `${p.path} (unit ${p.unit}).`
  if (!Array.isArray(p.units)) return `${head} Units: ${p.units}`
  const units = p.units.map((u: string[]) => `${u[0]} ${u[1]}${u[2] ? ' ' + u[2] : ''}`)
  return `${head} Units (${p.counts.PASS} PASS, ${p.counts.FAIL} FAIL, ${p.counts.open} open${p.counts.conflicting ? `, ${p.counts.conflicting} conflicting` : ''}${p.counts.unknown ? `, ${p.counts.unknown} unknown` : ''}): ${line(units)}${p.hidden ? ` (+${p.hidden} more)` : ''}`
}

function factLines(f: any): string[] {
  const why = (n: string): string => String(n === 'plan units' ? f.plan?.units : f[n]).replace(/^unknown /, '')
  return [
    `- Branch: ${f.branch}. HEAD: ${f.head}`,
    `- Commits this session (since ${f.sessionStart}): ${line(f.commitsThisSession)}`,
    `- Uncommitted: ${line(f.dirty)}. Diff vs HEAD: ${f.diffStat || 'none'}.`,
    `- Recent commits: ${line(f.recentCommits)}`,
    `- Active plan: ${planLine(f.plan)}`,
    `- Pending review: ${f.pendingReview}. WIP sentinels: ${f.wip}.`,
    `- Unreadable: ${line((f.unreadable ?? []).map((n: string) => `${n} ${why(n)}`))}`,
  ]
}

export function renderMd(d: any): string {
  const head = [`# Session handoff ${d.gen}`, '', d.readFirst, '']
  const body = d.degraded
    ? [`> Degraded handoff (${d.reason}): facts only. Ask the user what the goal and next step are.`]
    : ['## Summary (previous model)', '', ...ORDER.filter(h => h in (d.summary ?? {})).flatMap(h => [`### ${h}`, d.summary[h], ''])]
  const facts = ['', '## Facts (collected by code)', '', ...factLines(d.facts), `- Warnings: ${line(d.warnings)}`]
  return [...head, ...body, ...facts].join('\n') + '\n'
}
