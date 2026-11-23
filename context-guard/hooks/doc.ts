export const BUDGET = 9000
export const SUMMARY_CAP = 6000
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
  ['api-key', /sk-[A-Za-z0-9]{20,}/g],
  ['github-token', /gh[pousr]_[A-Za-z0-9]{36,}/g],
  ['github-pat', /github_pat_[A-Za-z0-9_]{22,}/g],
  ['aws-key', /AKIA[0-9A-Z]{16}/g],
  ['slack-token', /xox[baprs]-[A-Za-z0-9-]{10,}/g],
  ['jwt', /eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/g],
]
const ASSIGNMENT = /\b(password|passwd|secret|token|api_key)(\s*[:=]\s*)\S+/gi

export function scrub(text: string): string {
  let out = text
  for (const [kind, re] of SECRETS) out = out.replace(re, `[redacted:${kind}]`)
  return out.replace(ASSIGNMENT, '$1$2[redacted:assignment]')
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
  `Session handoff from ${created} (${source}). FACTS were collected by code from git and .claude at write time and are reliable. SUMMARY is the previous model's account: treat it as a lead, and check a claim (git log, the file, the test) before acting on it. Start with Next step.`

const size = (d: any): number => JSON.stringify(d).length
const SHORT = 120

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

const line = (xs: string[], none = 'none'): string => (xs.length ? xs.join('; ') : none)

function factLines(f: any): string[] {
  const plan = f.plan
  const units = plan ? plan.units.map((u: string[]) => `${u[0]} ${u[1]}${u[2] ? ' ' + u[2] : ''}`) : []
  return [
    `- Branch: ${f.branch}. HEAD: ${f.head}`,
    `- Commits this session (since ${f.sessionStart || 'unknown'}): ${line(f.commitsThisSession)}`,
    `- Uncommitted: ${line(f.dirty)}. Diff vs HEAD: ${f.diffStat || 'none'}.`,
    `- Recent commits: ${line(f.recentCommits)}`,
    `- Active plan: ${plan ? `${plan.path} (unit ${plan.unit}). Units: ${line(units)}` : 'none'}`,
    `- Pending review: ${f.pendingReview}. WIP sentinels: ${f.wip}.`,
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
