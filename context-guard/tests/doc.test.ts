import { describe, expect, test } from 'claude-code/testing'
import { BUDGET, HEADINGS, SUMMARY_CAP, fitBudget, markShas, parseSummary, renderMd, scrub, shaTokens } from '../hooks/doc'

const mk = (over: any = {}) => ({
  schema: 'context-guard-handoff/1', gen: 'g1', created: '2026-11-23T17:15:02Z', source: 'button', project: '/p', degraded: false, reason: '',
  readFirst: 'READ-FIRST',
  summary: Object.fromEntries(HEADINGS.map(h => [h, `${h} body`])),
  facts: { branch: 'main', head: 'abc1234 s', sessionStart: '', commitsThisSession: [], dirty: [], diffStat: '', recentCommits: [], plan: null, pendingReview: 0, wip: 0 },
  warnings: [] as string[], ...over,
})

describe('doc', () => {
  test('constants', () => {
    expect([BUDGET, SUMMARY_CAP, HEADINGS.length]).toEqual([9000, 6000, 9])
  })
  test('parseSummary ignores unknown headings and keeps the reading order', () => {
    const p = parseSummary('## Extra\nz\n## Next step\nn\n## Goal\ng')
    expect(Object.keys(p.sections)).toEqual(['Goal', 'Next step'])
    expect(p.missing).toContain('Done')
  })
  test('scrub keeps the assignment key and redacts the value', () => {
    expect(scrub('api_key=zzz and token: abc')).toBe('api_key=[redacted:assignment] and token: [redacted:assignment]')
    expect(scrub('ordinary tokens are fine')).toBe('ordinary tokens are fine')
  })
  test('shaTokens finds hex tokens of 7 to 40 and skips pure digits', () => {
    expect(shaTokens('see abc1234 and deadbeef00 but 2026112 and abc12')).toEqual(['abc1234', 'deadbeef00'])
  })
  test('markShas marks only the unknown ones', () => {
    expect(markShas('a abc1234 b deadbee', new Set(['deadbee']), ' [not found in git]')).toBe('a abc1234 b deadbee [not found in git]')
  })
  test('fitBudget trims recent commits to 5 first and says so', () => {
    const d = mk(); d.facts.recentCommits = Array.from({ length: 10 }, (_, i) => `${i}000000 ${'s'.repeat(900)}`)
    const out = fitBudget(d)
    expect(out.facts.recentCommits.length).toBeLessThanOrEqual(5)
    expect(out.warnings.some((w: string) => w.startsWith('trimmed'))).toBe(true)
    expect(out.summary['Files in play']).toBe('Files in play body')
  })
  test('fitBudget leaves a small document alone', () => {
    expect(fitBudget(mk())).toEqual(mk())
  })
  test('renderMd of a degraded handoff replaces the summary and keeps the facts', () => {
    const out = renderMd(mk({ degraded: true, reason: 'timeout', summary: null }))
    expect(out).toContain('> Degraded handoff (timeout): facts only.')
    expect(out).toContain('abc1234 s')
    expect(out).not.toContain('### Goal')
  })
})
