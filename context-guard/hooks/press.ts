export type Deps = {
  isWorking: () => boolean
  toast: (t: string) => void
  write: () => Promise<{ ok: boolean; reason?: string }>
  run: (c: string) => Promise<unknown>
  fill: (t: string) => Promise<unknown>
}

let busy = false

export async function pressHandoff(d: Deps): Promise<void> {
  if (d.isWorking()) return d.toast('Wait for the turn to finish')
  if (busy) return d.toast('Session handoff in progress')
  busy = true
  try {
    d.toast('Writing session handoff (up to 90 s)...')
    const r = await d.write()
    if (!r.ok) return d.toast(`Handoff not written: ${r.reason}`)
    try {
      await d.run('clear')
    } catch {
      await d.fill('/clear')
      d.toast('Press Enter to start the new session')
    }
  } finally {
    busy = false
  }
}
