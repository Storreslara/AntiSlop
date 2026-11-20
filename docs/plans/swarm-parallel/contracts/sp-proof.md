Unit: sp-proof

## Objective
Plan U4 of `docs/plans/2026-11-19-swarm-parallel.md` plus:
- Usage `wave-proof.sh [--join-owns <path>]... <contract>...`. Files via `us_entries` (as unit-size.sh); `## Depends on`: `- <unit-id>` bullets.
- Every pass skips `.claude/` paths. Release files: `CHANGELOG.md`, `.claude-plugin/plugin.json`, `package.json`.
- A test (`git ls-files tests`) names a path if it holds the full path or basename as a fixed string.
- `proof:` lines go to stdout (criteria 2-3).
- Pairs in argument order, a line per pair and path; pass ids comma-joined.
- Unmeasurable: no contract, `missing <path>`, no `Unit:` or entries, no unit-size.sh.
- gating-off: `.reviewGating.mode` is `off` in `${CLAUDE_PROJECT_DIR:-<top>}/.claude/persona-config.json`.
- Both copies 100755.

(wp-1)-(wp-9) in `tests/wave-proof.test.sh`, throwaway repo, above `failures > 0`: pass, width, gating-off, lane, release-file, write-overlap, test-read (path, basename), registry and `--join-owns`, order. One `[Unreleased]` bullet naming `sp-proof`, no `c41_pattern` phrase.

## Depends on
- sp-stamp

## Tests that must stay green
Criterion 5's suites read these; edit none.

## Affected files
- `bin/wave-proof.sh`
- `.claude/bin/wave-proof.sh`
- `bin/cli.js`
- `.claude/persona-config.json`
- `tests/wave-proof.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `bin/unit-size.sh`, `hooks/scripts/lib/unit-scope.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-proof.test.sh 2>&1); r=$?; grep -oE '^OK +\(wp-[1-9]\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `9`
   mutation: skip test-read → (wp-7) FAIL.
2. run: `bash bin/wave-proof.sh /nonexistent.md; echo $?`
   exit: 0
   stdout: `proof: unmeasurable missing /nonexistent.md` then `2`
3. run: `d=$(mktemp -d); c=docs/plans/swarm-parallel/contracts; CLAUDE_PROJECT_DIR=$d bash bin/wave-proof.sh $c/sp-flags.md $c/sp-stamp.md | grep -c '^proof: fail write-overlap sp-flags:sp-stamp hooks/scripts/lib/stop-gate-core.sh$'; find "$d" -mindepth 1 | wc -l`
   exit: 0
   stdout: `1` then `0`
   mutation: skip overlap → `0` first; writes under `$d` → nonzero last.
4. run: `grep -c 'bash tests/wave-proof.test.sh' tests/validate.sh; grep -c "'wave-proof.sh'" bin/cli.js`
   exit: 0
   stdout: `1` then `1`
   mutation: not in `BIN_HELPER_FILES` → `0`, exit 1.
5. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs unit-size; do bash tests/$t.test.sh >&/dev/null || echo $t; done; for m in prose code-hdg code-bin; do bash tests/escalation-retired.test.sh $m >&/dev/null || echo $m; done; for j in cli-hook-propagation cli-backfill orchestrator-model protocol-cross-references; do node tests/$j.test.js >&/dev/null || echo $j; done` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
7. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
