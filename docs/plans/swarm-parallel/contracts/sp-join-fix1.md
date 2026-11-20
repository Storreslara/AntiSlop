Unit: sp-join

## Objective
fix-of: 2026-11-20T20:20:13Z
diagnosis: none

Fix three defects in `bin/wave-join.sh` (reviewer FAIL record `.claude/reviewed/sp-join.fail`); make no other change, keep (wj-1)-(wj-8) green, never weaken a case:
1. Renames bypass the protected and scope checks (`git diff --name-only` lists only the new path): add `--no-renames` to every `git diff` that lists paths or builds the patch, so the old path is checked and a protected or unlisted deletion is caught.
2. On a conflict `git reset --hard "$last"` also discards uncommitted edits to tracked `.claude/agent-memory/` files, which the dirty-tree check allows. Restore everything else to `$last` but leave those edits intact.
3. A failed `git commit` (rejecting pre-commit hook) is not checked: any failed commit prints `join: unmeasurable commit failed <unit|regen>`, resets nothing further, exit 2, never `join: merged` or `join: done`.

Add cases (wj-9) rename of a protected file into `.claude/` is `join: protected`, a rename of an unlisted file is `join: scope`, both exit 1 with nothing merged; (wj-10) an edited tracked `.claude/agent-memory/m.md` survives a conflict; (wj-11) a rejecting pre-commit hook gives exit 2 and no `join: done`. Register them in `tests/wave-join.test.sh` above `failures > 0`. Copy `.claude/bin/wave-join.sh`; add no CHANGELOG bullet beyond adding `sp-join-fix1`'s clause to the existing `sp-join` bullet.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; original `docs/plans/swarm-parallel/contracts/sp-join.md`.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `tests/wave-join.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-([1-9]|1[01])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `11`
   mutation: drop `--no-renames` from the scope loop → (wj-9) FAIL; reset --hard back → (wj-10) FAIL; ignore commit status → (wj-11) FAIL.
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
