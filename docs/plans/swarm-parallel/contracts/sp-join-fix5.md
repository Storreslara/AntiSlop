Unit: sp-join

## Objective
fix-of: 2026-11-20T21:53:04Z
diagnosis: none

Owner directive (2026-11-20, after FAIL 5): fix two git-config dependencies in `bin/wave-join.sh`; change nothing else.
1. Every `git diff` that builds the patch (and any that lists paths) runs with `--no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/` (path-listing ones need only `--no-ext-diff --no-renames`), so a user's `diff.noprefix=true` cannot make `git apply -p1` write a path the protected/scope checks did not see.
2. The dirty-tree check is `git status --porcelain --untracked-files=all`, so `status.showUntrackedFiles=no` cannot hide an untracked file from it.
Also run the script's other git calls under `-c core.quotepath=false` only if a case shows a need; do not widen.

Add (wj-12): with `git config diff.noprefix true`, the contract lists `x/hooks/hooks.json` (same content as `hooks/hooks.json`) and the branch edits it: the join must not change `hooks/hooks.json` (exit 1 or a `join: protected` line, nothing merged). Add (wj-13): with `git config status.showUntrackedFiles no` and an untracked `.env`, the join exits 2 `join: unmeasurable dirty tree`, nothing committed. Both written red first against the current script. Update the test header and the `sp-join` CHANGELOG clause to say exactly this and nothing false.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-swarm-parallel.md`; originals `contracts/sp-join.md`, `sp-join-fix1.md`..`fix4.md`.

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
   mutation: drop `--src-prefix`/`--dst-prefix` → (wj-12) FAIL; drop `--untracked-files=all` → (wj-13) FAIL.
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
