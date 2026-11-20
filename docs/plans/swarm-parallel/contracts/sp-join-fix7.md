Unit: sp-join

## Objective
fix-of: 2026-11-20T22:32:58Z
diagnosis: none

Owner decision (2026-11-20, after FAIL 7): move regeneration out of the join. `bin/wave-join.sh` only merges; it never runs `bin/cli.js` and never stages by pattern. Required:
- Delete the whole regen step from `bin/wave-join.sh`: the `bin/cli.js` call, `listing`, `unignored`, `regen_check`, `regen_undo`, the allowed-path rules and the `join: regenerated` line. After the last merge commit the script prints `join: regen needed` (only when at least one unit merged), then the worktree lines and `join: done units=<a>,<b>`, exit 0. The orchestrator runs `node bin/cli.js --update --force-render` as a separate step afterwards (plan A4, amended by the scribe).
- Keep everything else unchanged: whole-tree dirty check, `--no-renames` and the config-proof diff flags, `refs/heads/$b`, failed commit -> exit 2, base/scope/protected checks before any merge, conflict reset to the last join commit, worktree removal without `--force`.
- Tests: delete the cases that exist only for regen ((wj-14), (wj-15), (wj-16) and the regen parts of (wj-6)/(wj-8)); keep the tag case as (wj-14) and renumber; (wj-6) keeps proving two units whose branches edit `.claude/` land no `.claude/` change, and now also that `join: regen needed` is printed and no regen command ran (a stub `bin/cli.js` that writes a marker file must leave none). The file ends at (wj-14).
- Header comment, test header and the `sp-join` CHANGELOG clause say exactly this and nothing else.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`..`fix6.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[0-4])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `14`
   mutation: run the stub regen again → (wj-6) FAIL.
2. run: `grep -cE 'cli\.js|force-render|git add -A|regen_' bin/wave-join.sh`
   exit: 1
   stdout: `0`
   mutation: leave one regen call → `1`, exit 0.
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
