import { describe, expect, test } from 'claude-code/testing'
import { pressHandoff } from '../hooks/press'

const BAND = { component: 'AbovePrompt', surface: 'terminal', requestId: 'band', viewport: { columns: 180, rows: 48, isFullscreen: true }, props: { hasSurvey: false, isWorking: false, maxRows: 20, bodyColumns: 100, scroll: { offset: 0, bodyRows: 19 }, view: {} } } as any
const find = (n: any, t: string): any[] => (n && typeof n === 'object' ? (n.type === t ? [n] : []).concat(...(Array.isArray(n.children) ? n.children : []).map((c: any) => find(c, t))) : [])

describe('band', () => {
  test('the AbovePrompt band draws the handoff button', async ($, on) => {
    on('ui.render', () => ({ type: 'Text', children: [''] }))
    const b = find(await $.ui.render(BAND), 'Button')
    expect(b.map(x => x.props.label)).toEqual(['New session with handoff'])
  })
  test('pressHandoff stops at the isWorking guard', async () => {
    const toasts: string[] = []
    await pressHandoff({ isWorking: () => true, toast: t => void toasts.push(t), write: async () => ({ ok: true }) as any, run: async () => {}, fill: async () => {} })
    expect(toasts).toEqual(['Wait for the turn to finish'])
  })
})
