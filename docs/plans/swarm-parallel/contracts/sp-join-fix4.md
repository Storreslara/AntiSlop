Unit: sp-join

## Objective
fix-of: 2026-11-20T21:15:34Z
diagnosis: none

Owner directive (2026-11-20, ladder exhausted after four FAILs): drop the `.claude/agent-memory` tolerance from `bin/wave-join.sh` instead of patching its preserve/restore logic. Required:
- The dirty-tree check covers the WHOLE tree, `.claude/agent-memory` included (staged, unstaged, untracked, intent-to-add, deleted): any change prints `join: unmeasurable dirty tree`, exit 2, nothing touched. The orchestrator commits or stashes memory before a join.
- Delete all memory handling: the staged/ita refusal, the `cp -a` copy, `memback`, `memstate` use in the script, the INT/TERM traps added for it, and the `.claude/agent-memory` exclusions in the regen step. Keep the cleanup of the temp dir.
- Keep everything else: renames (`--no-renames`), failed commit -> exit 2, scope, protected, base, conflict reset. The script never deletes or rewrites a file it did not merge.
Tests: replace (wj-10), (wj-12)-(wj-15) by: (wj-10) an unstaged edit to a tracked memory file, an untracked memory file, a deleted memory directory and a `git add -N` memory file each give exit 2 and the same state afterwards (`status --porcelain` and file md5s), HEAD unchanged; (wj-11) the existing failed-commit case stays. Keep (wj-1)-(wj-9) and (wj-11); the file may end at (wj-11). Update the test header and the `sp-join` CHANGELOG clause to say exactly this and nothing false.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`..`fix3.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[01])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `11`
   mutation: make the dirty check skip `.claude/agent-memory` → (wj-10) FAIL.
2. run: `grep -cE 'agent-memory|memback|cp -a' bin/wave-join.sh`
   exit: 1
   stdout: `0`
   mutation: leave one memory exclusion → `1`, exit 0.
3. run: `bash bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `join: unmeasurable usage` then `2`
4. run: `cmp {,.claude/}bin/wave-join.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
