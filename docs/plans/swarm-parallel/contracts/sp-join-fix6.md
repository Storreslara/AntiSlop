Unit: sp-join

## Objective
fix-of: 2026-11-20T22:09:43Z
diagnosis: none

Owner rule (2026-11-20, after FAIL 6), regen staging in `bin/wave-join.sh`; change nothing else except items 3 and 4:
1. After `node bin/cli.js --update --force-render` stage nothing with `git add -A`. List the changed paths (`git status --porcelain --untracked-files=all --no-renames`); a path is allowed only if it is a tracked file modified under `.claude/` (not `.claude/agent-memory/`) or `adapters/`, or a new file under `adapters/` or `.claude/{bin,hooks,agents,skills}/`. Stage only allowed paths, by name.
2. Any other changed path, or any protected path (`hooks/hooks.json`, `hooks/scripts/harness-integrity-gate.sh`): print `join: protected regen <path>` or `join: scope regen <path>`, remove what the regen changed (`git reset --hard "$last"` and delete only the untracked paths the listing showed), exit 1, no regen commit. Ignored files are never added, even when a merged unit un-ignored them in `.gitignore`.
3. Use `refs/heads/$b` in every call that names a branch (`merge-base`, `diff`), so a same-named tag cannot shadow it.
4. A failing regen command prints `join: unmeasurable regen failed`, resets as in 2, exit 2.

Add (wj-14) a branch empties `.gitignore` (listed) while an ignored `.env` exists: no `.env` in any commit; (wj-15) the stub `bin/cli.js` (listed, edited by the branch) writes `hooks/hooks.json`: exit 1, `join: protected regen hooks/hooks.json`, file unchanged, no regen commit; (wj-16) a stub regen that exits 1: exit 2; (wj-17) a tag named like the branch pointing elsewhere does not change the result. Written red first. (wj-6) keeps proving a normal regen of `.claude/` is committed. Update the header and the `sp-join` CHANGELOG clause with exactly this.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`..`fix5.md`.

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
   mutation: restore `git add -A` → (wj-14) and (wj-15) FAIL; bare `$b` → (wj-17) FAIL.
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
