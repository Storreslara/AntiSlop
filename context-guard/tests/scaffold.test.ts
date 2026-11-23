import { describe, expect, test } from 'claude-code/testing'

const BAND = {
  component: 'AbovePrompt',
  surface: 'terminal',
  requestId: 'band',
  viewport: { columns: 180, rows: 48, isFullscreen: true },
  props: { hasSurvey: false, isWorking: false, maxRows: 20, bodyColumns: 100, scroll: { offset: 0, bodyRows: 19 }, view: {} },
} as const

describe('scaffold', () => {
  test('the AbovePrompt stub passes the render through', async ($, on) => {
    on('ui.render', () => ({ type: 'Text', children: ['below'] }))

    expect(await $.ui.render(BAND)).toMatchObject({ type: 'Text', children: ['below'] })
  })
})
