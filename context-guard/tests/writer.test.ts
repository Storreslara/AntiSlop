import { describe, expect, test } from 'claude-code/testing'
import { keyOf, serial } from '../hooks/handoff'

describe('writer', () => {
  test('keyOf matches the consume hook rule', () => {
    expect(keyOf('/x/My Proj_1')).toBe('-x-My-Proj-1')
  })
  test('serial runs FIFO and a rejection does not block the next', async () => {
    const order: number[] = []
    const a = serial(async () => { order.push(1); throw new Error('boom') })
    const b = serial(async () => { order.push(2); return 'ok' })
    await expect(a).rejects.toThrow('boom')
    expect(await b).toBe('ok')
    expect(order).toEqual([1, 2])
  })
})
