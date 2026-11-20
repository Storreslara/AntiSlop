Unit: sp-join

## Objective
fix-of: 2026-11-20T20:55:05Z
diagnosis: none

Fix the defect in `bin/wave-join.sh` (`.claude/reviewed/sp-join.fail`, latest block): a tracked-or-added `.claude/agent-memory/` file entered with `git add -N` is silently deleted when a join hits a conflict; neither saved patch records intent-to-add entries. This is the 3rd memory-edit defect, so simplify instead of widening the patch model:
- Before touching anything, a memory path that is staged or intent-to-add (`git diff --cached` or `git ls-files -s`/`--intent-to-add` shows it) prints `join: unmeasurable memory edits`, exit 2, nothing changed.
- Plain unstaged edits (tracked or untracked) to memory files are saved as a verbatim copy of `.claude/agent-memory` under the temp dir and put back byte for byte on EVERY exit: success, conflict, failed commit, SIGINT/SIGTERM (restore from the EXIT/INT/TERM trap). Delete the patch machinery (`mi`, `mw`, `memcheck`/`memback`) it replaces.
- Memory paths are never in a unit or regen commit. All other paths return to the last join commit on a conflict.
Keep (wj-1)-(wj-13) green; rewrite (wj-12)/(wj-13) to the new contract (staged now means exit 2, nothing changed) without weakening the unstaged cases. Add (wj-14): `git add -N` memory file gives exit 2 and the file is intact; (wj-15): SIGTERM mid-run (a pre-commit hook that kills the script) leaves memory edits as before. Every restore step must be pinned by a case: removing one makes a case fail.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`, `sp-join-fix2.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`
- `.claude/persona-config.json`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[0-5])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `15`
   mutation: skip the restore on the conflict path → (wj-10) FAIL; drop the trap restore → (wj-15) FAIL; allow `add -N` → (wj-14) FAIL.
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
