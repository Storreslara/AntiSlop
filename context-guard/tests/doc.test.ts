import { describe, expect, test } from 'claude-code/testing'
import { BUDGET, CONFLICT, GOAL_CAP, HEADINGS, NEXT_CAP, SUMMARY_CAP, TRUNCATED, boundFacts, commitOf, countKey, capSummary, fitBudget, latest, markShas, parsePointer, parseSummary, passHeader, passWins, renderMd, scrub, scrubDeep, shaTokens, unitVerdict, unknown } from '../hooks/doc'

const mk = (over: any = {}) => ({
  schema: 'context-guard-handoff/1', gen: 'g1', created: '2026-11-23T17:15:02Z', source: 'button', project: '/p', degraded: false, reason: '',
  readFirst: 'READ-FIRST',
  summary: Object.fromEntries(HEADINGS.map(h => [h, `${h} body`])),
  facts: { branch: 'main', head: 'abc1234 s', sessionStart: '', commitsThisSession: [], dirty: [], diffStat: '', recentCommits: [], plan: null, pendingReview: 0, wip: 0, unreadable: [] },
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
  test('scrub redacts suffixed names, sk- with dashes, Bearer tokens and URL credentials', () => {
    expect(scrub('DB_PASSWORD=hunter2 client_secret: s3cr3t npm test')).toBe('DB_PASSWORD=[redacted:assignment] client_secret: [redacted:assignment] npm test')
    expect(scrub('{"password": "x y"}')).toBe('{"password": [redacted:assignment]}')
    expect(scrub('key sk-proj-' + 'A'.repeat(24))).toBe('key [redacted:api-key]')
    expect(scrub('Authorization: Bearer abc.def-ghi_jkl')).toBe('Authorization: [redacted:bearer]')
    expect(scrub('git clone https://u:pw@host/x')).toBe('git clone https://[redacted:url-credentials]host/x')
    expect(scrub('password:\n## In progress')).toBe('password:\n## In progress')
  })
  test('scrubDeep reaches strings in arrays and objects and leaves the rest', () => {
    expect(scrubDeep({ a: ['token=abc', 3], b: { c: null } })).toEqual({ a: ['token=[redacted:assignment]', 3], b: { c: null } })
  })
  test('unknown, passWins and latest compare timestamps as dates', () => {
    const [a, b] = ['2026-01-01T00:00:00Z', '2026-02-01T00:00:00.5Z']
    expect(unknown('git exit 128')).toBe('unknown (git exit 128)')
    expect([passWins('', ''), passWins(b, ''), passWins(b, a), passWins(a, b), passWins('', a)]).toEqual([false, true, true, false, false])
    expect(latest([b, a])).toBe(b); expect(latest([])).toBe('')
  })
  test('passHeader reads line 1 only, anchored on the id', () => {
    expect(passHeader('u.1', 'PASS u.1 2026-01-01T00:00:00Z commit: abcdef1234 criteria: x\n')).toEqual({ ts: '2026-01-01T00:00:00Z', commit: 'abcdef1' })
    expect(passHeader('u', 'PASS u 2026-01-01T00:00:00Z criteria: x\nsee commit: 1111111\n')).toEqual({ ts: '2026-01-01T00:00:00Z', commit: '' })
    expect([passHeader('u', 'note\nPASS u 2026-01-01T00:00:00Z'), passHeader('u.1', 'PASS ux1 2026-01-01T00:00:00Z'), passHeader('u', 'PASS u stands')]).toEqual([null, null, null])
  })
  test('unitVerdict ignores body lines starting with FAIL and says unknown for an unparseable marker', () => {
    const pass = 'PASS u 2026-01-02T00:00:00Z commit: abc1234\n\nPASS stands; FAIL none\n'
    const fail = 'FAIL u 2026-01-01T00:00:00Z\n\nFAIL — unit u.\nFAIL u 2026-03-01T00:00:00Z quoted\n'
    expect(unitVerdict('u', pass, fail)).toEqual(['u', 'PASS', 'abc1234'])
    expect(unitVerdict('u', pass, fail + 'FAIL u 2026-01-03T00:00:00Z\n')).toEqual(['u', CONFLICT('u'), ''])
    expect(unitVerdict('u', pass + 'fixes 2026-01-03T00:00:00Z', fail + 'FAIL u 2026-01-03T00:00:00Z\n')).toEqual(['u', 'PASS', 'abc1234'])
    expect(unitVerdict('u', '', fail)).toEqual(['u', 'FAIL', ''])
    expect(unitVerdict('u', '', '')).toEqual(['u', 'open', ''])
    expect(unitVerdict('u', '', 'FAIL — unit u.\n')).toEqual(['u', 'unknown (unparseable marker)', ''])
    expect(unitVerdict('u', 'PASS stands\n', '')).toEqual(['u', 'unknown (unparseable marker)', ''])
  })
  test('commitOf reads the field after the timestamp, countKey folds conflicting and unknown', () => {
    expect([commitOf('PASS u T commit: abcdef1234 x'), commitOf('PASS u T commit: none x commit: abcdef1 '), commitOf('PASS u T x')]).toEqual(['abcdef1', '', ''])
    expect([countKey(CONFLICT('u')), countKey(unknown('x')), countKey('FAIL')]).toEqual(['conflicting', 'unknown', 'FAIL'])
  })
  test('parsePointer accepts one session= plan= unit= line under docs/plans only', () => {
    expect(parsePointer('session=s plan=docs/plans/p unit=a\n')).toEqual({ session: 's', path: 'docs/plans/p', unit: 'a' })
    for (const t of ['plan=docs/plans/p unit=a', 'session=s plan=docs/plans/../x unit=a', 'session=s plan=/etc unit=a', 'session=s plan=docs/plans/p unit=a\nextra'])
      expect(parsePointer(t)).toBe(null)
  })
  test('capSummary cuts Goal and Next step only, with a warning', () => {
    const w: string[] = []
    const out = capSummary({ Goal: 'g'.repeat(GOAL_CAP + 1), 'Next step': 'n'.repeat(NEXT_CAP), Done: 'd'.repeat(5000) }, w)
    expect(out.Goal).toBe('g'.repeat(GOAL_CAP) + TRUNCATED)
    expect(out['Next step']).toHaveLength(NEXT_CAP); expect(out.Done).toHaveLength(5000)
    expect(w).toEqual([`truncated summary Goal ${GOAL_CAP + 1} to ${GOAL_CAP}`])
  })
  test('boundFacts caps lists and strings, keeps unknown strings and counts units', () => {
    const w: string[] = []
    const units = Array.from({ length: 20 }, (_, i) => [`u${i}`, i < 5 ? 'PASS' : 'open', ''])
    const f = { ...mk().facts, dirty: Array.from({ length: 12 }, (_, i) => `f${i}`), head: 'h'.repeat(200), recentCommits: unknown('git exit 1'), plan: { path: 'p', unit: 'u0', units } }
    const out = boundFacts(f, w)
    expect(out.dirty).toHaveLength(11); expect(out.dirty[10]).toBe('(+2 more)')
    expect(out.head).toHaveLength(80); expect(out.recentCommits).toBe('unknown (git exit 1)')
    expect(out.plan.counts).toEqual({ PASS: 5, FAIL: 0, open: 15 }); expect(out.plan.units).toHaveLength(10); expect(out.plan.hidden).toBe(10)
    expect(w).toContain('trimmed dirty 12 to 10')
  })
  test('boundFacts lists a plan of 12 units in full', () => {
    const units = Array.from({ length: 12 }, (_, i) => [`u${i}`, 'PASS', 'abc1234'])
    expect(boundFacts({ ...mk().facts, plan: { path: 'p', unit: 'u', units } }, []).plan).toMatchObject({ hidden: 0, units })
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
  test('renderMd shows readFirst, counts, the plan line, unreadable facts and warnings', () => {
    const plan = { path: 'p', unit: 'u1', counts: { PASS: 1, FAIL: 0, open: 1 }, units: [['u1', 'PASS', 'abc1234'], ['u2', 'open', '']], hidden: 0 }
    const facts = { ...mk().facts, pendingReview: 3, wip: 2, plan, dirty: unknown('git exit 128'), unreadable: ['dirty'] }
    const out = renderMd(mk({ facts, warnings: ['w1'] }))
    for (const t of ['READ-FIRST', 'Pending review: 3. WIP sentinels: 2.', 'Units (1 PASS, 0 FAIL, 1 open): u1 PASS abc1234; u2 open', 'Uncommitted: unknown (git exit 128).', 'Unreadable: dirty (git exit 128)', 'Warnings: w1']) expect(out).toContain(t)
  })
  test('renderMd lists conflicting and unknown counts only when non-zero', () => {
    const plan = { path: 'p', unit: 'u1', counts: { PASS: 0, FAIL: 0, open: 0, conflicting: 2, unknown: 1 }, units: [], hidden: 0 }
    expect(renderMd(mk({ facts: { ...mk().facts, plan } }))).toContain('Units (0 PASS, 0 FAIL, 0 open, 2 conflicting, 1 unknown):')
  })
  test('renderMd of a degraded handoff replaces the summary and keeps the facts', () => {
    const out = renderMd(mk({ degraded: true, reason: 'timeout', summary: null }))
    expect(out).toContain('> Degraded handoff (timeout): facts only.')
    expect(out).toContain('abc1234 s')
    expect(out).not.toContain('### Goal')
  })
})
