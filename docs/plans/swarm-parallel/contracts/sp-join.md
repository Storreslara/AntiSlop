Unit: sp-join

## Objective
Plan U7 (A4) of `docs/plans/2026-11-19-swarm-parallel.md`: `bin/wave-join.sh <baseline> <contract>:<branch>...`, stdout only.
- No args: `join: unmeasurable usage`; tree dirty bar `.claude/agent-memory/`, bad baseline, contract not at it: `join: unmeasurable <reason>`. Exit 2.
- First, per unit: `join: base <unit> <branch>` (baseline not an ancestor); per path in `git diff --name-only <baseline> <branch>` outside `.claude/`: `join: protected <unit> <path>` (`hooks/hooks.json`, `hooks/scripts/harness-integrity-gate.sh`), `join: scope <unit> <path>` (unlisted in the baseline's contract). Any: exit 1, nothing merged.
- Per unit: `git diff --binary <baseline> <branch> -- . ':!.claude'` into `git apply --3way --index`, commit `chore(wave-join): <branch> (<unit>)`, `join: merged <unit> <sha>`; else `join: conflict <unit> <path>` per path, reset to the last join commit, exit 1.
- Then `node bin/cli.js --update --force-render` if present, commit, `join: regenerated <sha|none>`; `git worktree remove` without `--force` (refused: `join: kept <branch>`), keep branches; `join: done units=<a>,<b>`, exit 0.
- Copy `.claude/bin/wave-join.sh`; both 100755; in `BIN_HELPER_FILES`.

`tests/wave-join.test.sh` (wj-1)-(wj-8), temp repos, above `failures > 0`, registered: merge two in order; conflict keeps the first; base; scope; protected; `.claude/` edits in both, stub `bin/cli.js` regenerates; unmeasurable; no worktree, branch kept. One `[Unreleased]` bullet naming `sp-join`, no `c41_pattern` phrase.

## Depends on
- sp-specwaves

## Tests that must stay green
Criterion 4's; edit none.

## Affected files
- `bin/wave-join.sh`
- `.claude/bin/wave-join.sh`
- `bin/cli.js`
- `.claude/persona-config.json`
- `tests/wave-join.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`

## Acceptance criteria
1. run: `o=$(bash tests/wave-join.test.sh 2>&1); r=$?; grep -oE '^OK +\(wj-[1-8]\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `8`
   mutation: let a conflict continue → (wj-2) FAIL.
2. run: `bash bin/wave-join.sh; echo $?`
   exit: 0
   stdout: `join: unmeasurable usage` then `2`
3. run: `grep -c 'bash tests/wave-join.test.sh' tests/validate.sh; grep -c "'wave-join.sh'" bin/cli.js`
   exit: 0
   stdout: `1` then `1`
   mutation: unregistered → `0`, exit 1.
4. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs; do bash tests/$t.test.sh >&/dev/null || echo $t; done; for m in prose code-hdg code-bin; do bash tests/escalation-retired.test.sh $m >&/dev/null || echo $m; done; for j in cli-hook-propagation cli-backfill protocol-cross-references; do node tests/$j.test.js >&/dev/null || echo $j; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
5. run: `cmp {,.claude/}bin/wave-join.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
