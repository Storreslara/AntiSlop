---
description: Write a session handoff to `.claude/handoff/next.md`, then tell the human to type `/clear`; the handoff loads automatically afterwards.
disable-model-invocation: true
---

Run this from the main session. Do not run `/clear` yourself: you cannot run `/clear`, because no hook, command or skill can.

1. Create `.claude/handoff/` if it is missing, and write `.claude/handoff/next.md`, overwriting any older file. It has exactly these headings, filled from this session:
   - `## Work completed`: commits by sha, units and their verdicts.
   - `## Open items`: open questions and unfinished units.
   - `## Blockers and bugs`: `.fail` records seen and bugs found.
   - `## Next step`: the one thing to do first in the next session.
2. Put no secrets in the file: no tokens, keys, passwords or credentials.
3. End by telling the human to type `/clear` themselves. After it, the handoff loads automatically.
