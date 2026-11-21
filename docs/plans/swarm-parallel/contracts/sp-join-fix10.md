Unit: sp-join

## Objective
fix-of: 2026-11-21T02:11:01Z
diagnosis: none

Owner directive (2026-11-20, after FAIL 10): close the one hole left in the plumbing-only `bin/wave-join.sh` (`.claude/reviewed/sp-join.fail`, latest block); change nothing else. `git apply --3way --cached` writes to the user's work tree when both sides add the same file: b1 and b2 each add `d/new` with different content gives `join: conflict` but leaves an untracked `d/new` (it creates parent directories and writes a symlink if the added file is one); and a file the user deleted locally comes back when the branch adds the same path HEAD added after the baseline.
- Run every `git apply` (and any other call that could read or write a work tree) with `GIT_WORK_TREE` pointing at an empty directory under the script's temp dir, so no path of the real work tree can be created, written or resurrected. Keep `GIT_INDEX_FILE` the temp index. Then re-audit every other git call for work-tree access and list what you checked.
- Tests: add (wj-16) two units add the same listed path with different content (one a symlink in a second case): exit 1, `join: conflict`, no ref, and the snapshot (index bytes, refs, worktree list, hash and listing of every work-tree path including directories) is unchanged; (wj-17) HEAD adds `d/new` after the baseline, the user deletes it locally, the branch adds it too: the file stays deleted. Both red first against the current script. The file ends at (wj-17).
- Header, test header and the `sp-join` CHANGELOG clause say exactly this and nothing false.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; `contracts/sp-join-fix9.md` and the "sp-join redesign" section of `docs/plans/swarm-parallel/appendix.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[0-7])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `17`
   mutation: drop the scratch `GIT_WORK_TREE` → (wj-16) and (wj-17) FAIL.
2. run: `grep -q 'GIT_WORK_TREE' bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `0`
   mutation: remove it → `1`.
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
