---
name: project-persona-prose-units-never-wave
description: Two units editing different agents/*.md files always fail wave-proof test-read; omnibus pin tests read every persona file, so splitting cannot fix it
metadata:
  type: project
---
Two units that edit different persona files (e.g. `agents/orchestrator.md` and `agents/spec-master.md`) always fail
`wave-proof.sh` with `test-read`. Measured 2026-11-24: 9 tests read both files (prompt-diet-pins, scope-libs,
cli-backfill, unit-size, unit-scope-prose, knowledge-writes, persona-prose-pins, escalation-retired, writer-tier-consistency).
Also, until hl-wave-small lands, any wave with fewer than 2 medium/full units fails `lane`.

**Why:** a spec that promises a wave on persona-prose units makes a promise the proof will refuse.

**How to apply:** run the proof on every candidate pair before writing `## Waves`. Put persona-prose units in serial order,
or in a wave with non-persona units only. Relaxing test-read for omnibus tests is an open design question (plan harness-lanes-waves, A1).
