---
name: feedback-criterion-exit-code-every-file
description: A criterion's exit code must reflect every file it checks (chain with &&, no `for ...; done` or `;`), and every stated mutation result must be one I ran
metadata:
  type: feedback
---

Chain every per-file check in a criterion with `&&` so the exit code reflects
each file, and write a `mutation:` result only after running that mutation.

**Why:** the reviewer's hl-gaps PASS (2026-11-25) carried two NOTE[spec]s on my
contract. Criterion 1 was `for f in A B; do ... | grep -c X; done`: the loop's
exit is the LAST grep's, so a stale first file printed `0` then `1` and exited
0, caught only by stdout. Criterion 2 was `tests && for ...; done; ! grep -qF
old ...`: a failing test short-circuited only the loop, then the trailing
`! grep` ran alone and exited 0, so my stated mutation result ("exit 1") was
wrong. I had written it from reasoning, not from a run.

**How to apply:** write `grep A && grep B && ! grep old A B`, never a `for`
loop or a `;` after a gate. In the contract, label a verified result
`mutation (run):` and verify it in a scratch worktree (`git worktree add
--detach`), committing the change there first: validate.sh's abtest-arms check
fails on uncommitted edits. hl-notes (2026-11-26) was written this way. See
[[feedback-verify-own-criteria-nonvacuous]].
