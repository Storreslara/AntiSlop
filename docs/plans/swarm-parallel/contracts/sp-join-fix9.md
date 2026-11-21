Unit: sp-join

## Objective
fix-of: 2026-11-21T01:10:43Z
diagnosis: none

Owner, 2026-11-20 (FAIL 9): rewrite `bin/wave-join.sh` and `tests/wave-join.test.sh` wholesale as a plumbing join (U7/A4); keep registrations, copy, hash and the `sp-join` CHANGELOG bullet saying only this.
- `wave-join.sh <id> <baseline> <contract>:<branch>...`. First unset every `GIT_*` but `GIT_{AUTHOR,COMMITTER}_{NAME,EMAIL,DATE}`; git runs with `-c core.hooksPath=/dev/null -c core.ignorecase=false -c apply.whitespace=nowarn`. Names `diff-tree -r -z --no-renames --name-only`; branch `refs/heads/<b>`.
- Exit 2 `join: unmeasurable <reason>`: usage, id not `[A-Za-z0-9._-]+`, `refs/heads/wave/<id>` exists, bad baseline or not in HEAD, no branch, contract not at baseline, commit-tree/update-ref fails, result path unchecked.
- Exit 1: base/scope/protected for all units before any merge; `join: conflict <unit> <path>`.
- Temp index (`GIT_INDEX_FILE` in mktemp), `read-tree` HEAD; per unit `diff-tree -p --binary --no-renames --src-prefix=a/ --dst-prefix=b/ <baseline> <b>` into `apply --3way --cached --exclude='.claude/*'` (conflicts: `ls-files -u`); `write-tree`; its `diff-tree` to the parent names only checked paths; `commit-tree`, subject `chore(wave-join): <b> (<unit>)`; last `update-ref refs/heads/wave/<id> <sha> ""`.
- Exit 0: `join: merged <unit> <sha>` each, `join: ref wave/<id> <sha>`, `join: regen needed`, `join: worktree <unit> <path> <branch>` each, `join: done units=<a>,<b>`. Exit 1/2: no `merged` line, no ref.
- Writes only temp files, objects, that ref; no dirty check.
Cases (wj-1)-(wj-15): appendix table, each with an unchanged snapshot.

## Retrieval
Plan U7/A4; appendix "sp-join redesign".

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
   mutation: drop `GIT_INDEX_FILE` → (wj-2) FAIL.
2. run: `grep -v '^ *#' bin/wave-join.sh | grep -cE '(^|[^[:alnum:]_-])g(it)?( -c [^ ]+)* (add|commit|merge|reset|checkout|clean|update-index|branch|tag|worktree (add|remove|prune|move))( |$)|--index( |$)'`
   exit: 1
   stdout: `0`
   mutation: add `git reset -q --hard` → `1`.
3. run: `bash bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `join: unmeasurable usage` then `2`
4. run: `cmp {,.claude/}bin/wave-join.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
   mutation: edit the copy only → exit 1.
5. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
