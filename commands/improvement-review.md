---
description: Review the improvement ledger. Collects signals, rescores applied attempts, prints a digest, then records each proposed diff and the human's decision.
---

Work from the repository root. Run each step and read its output before the next.

1. `node .claude/bin/improvement-ledger.js collect`
2. `node .claude/bin/improvement-ledger.js rescore`
3. `node .claude/bin/improvement-ledger.js digest` (add `--max-bytes <n>` to change the 8000-byte default)

Then spawn the `improvement-optimizer` persona if it is installed in this project, passing it the digest. It is read-only and answers with text proposals. If it is not installed, say so and name the install flag, `--personas=improvement-optimizer`, rather than drafting the proposals yourself.

For each proposal the persona returns, write its diff to a file and record it:

`node .claude/bin/improvement-ledger.js propose <problem-id> --patch <file> --predict <metric>:<up|down>[:<window>] [--direction tighten|loosen]`

Show the human each recorded attempt id with its diff and reason. Record their answer with `node .claude/bin/improvement-ledger.js decide <attempt-id> approve|reject|amend [--reason "<text>"]`. Applying an approved patch is the human's own step; nothing here applies it.
