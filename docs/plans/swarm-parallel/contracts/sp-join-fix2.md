Unit: sp-join

## Objective
fix-of: 2026-11-20T20:34:48Z
diagnosis: none

Fix one defect in `bin/wave-join.sh` (`.claude/reviewed/sp-join.fail`, latest block), the unmet part of fix1 item 2: a staged `.claude/agent-memory/` edit is swept into the first unit commit, and on a later conflict the memory patch (taken against HEAD) fails to apply as a whole, so every unstaged memory edit is lost silently. Required behaviour, any mechanism you choose:
- tracked `.claude/agent-memory/` edits (staged, unstaged, or both on one file) are never committed into a unit or regen commit;
- after a conflict, those edits are exactly as before the run (same index and worktree state per file), with all other paths back at the last join commit;
- if they cannot be preserved, print `join: unmeasurable memory edits` before touching anything, exit 2.
Keep (wj-1)-(wj-11) green and unweakened; make no other change.

Add (wj-12): staged edit to tracked `m.md` plus unstaged edit to tracked `n.md`, join two units that conflict on unit 2: both edits survive, no memory path in any unit commit (`git show --stat`). Add (wj-13): an edit that is both staged and further modified unstaged on one file survives a conflict. Register above `failures > 0` in `tests/wave-join.test.sh`. Copy `.claude/bin/wave-join.sh`; correct the `sp-join` CHANGELOG clause and the test header to match what is true.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `contracts/sp-join-fix1.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[0-3])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `13`
   mutation: restore with `reset --hard` plus a HEAD patch → (wj-12) FAIL; commit with `-a` → (wj-12) FAIL.
2. run: `bash bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `join: unmeasurable usage` then `2`
3. run: `cmp {,.claude/}bin/wave-join.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
4. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
