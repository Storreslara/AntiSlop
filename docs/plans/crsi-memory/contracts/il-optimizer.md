Unit: il-optimizer

## Objective
Plan U8, D8.
- `agents/improvement-optimizer.md`: `model: sonnet`, `tools: Read, Grep, Glob`, no `memory:`. Body: from the prompt's digest, return proposals as text (problem id, diff, `--predict`, `--direction`, why); never edit, run or apply.
- `commands/improvement-review.md`: run `collect`, `rescore`, `digest` via `node .claude/bin/improvement-ledger.js`; spawn `improvement-optimizer` if present (else: install it via `--personas=`); `propose` each diff from a temp file; `decide` per the owner's answer and reason.
- `digest [--max-bytes <n>]` (default 8000): totals, then attempts newest first (status, predicted, verdict, reason), at most n bytes; if cut, last line `truncated: <k> attempts`.
- Register it: `bin/cli.js` `OPTIONAL_PERSONAS`, `SLIM_TIER_PERSONAS`, ADAPT label; `tests/validate.sh` :326 loop; `tests/cli-backfill.test.js` slim-tier lists; `README.md` table.
- No bare `git apply` in any of these sources.

Cases above `failures > 0`: `(il-25)` frontmatter (`tools:` exactly `Read, Grep, Glob`, `model: sonnet`, no `memory:`); `(il-26)` 40 attempts: `--max-bytes 4000` is <=4000 bytes ending `truncated: <k> attempts`, k>0; 100000: no `truncated:`. One `[Unreleased]` bullet: `il-optimizer`.

## Retrieval
No tracker issue. Plan U8 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `agents/improvement-optimizer.md`
- `commands/improvement-review.md`
- `bin/improvement-ledger.js`
- `bin/cli.js`
- `tests/validate.sh`
- `tests/cli-backfill.test.js`
- `tests/improvement-ledger.test.sh`
- `README.md`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), via `--update --force-render` only

## Do NOT touch
- `hooks/`, `templates/`, `adapters/`, other `agents/`, the protocol matrix

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-9]|2[0-6])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   stdout: `24`, exit 0
   mutation: add `Bash` to `tools:` → (il-25) FAIL; ignore the cap → (il-26) FAIL.
2. run: `R=$PWD; T=$(mktemp -d); (cd $T && git init -q && HOME=$(mktemp -d) node $R/bin/cli.js --yes --personas=improvement-optimizer &>/dev/null); grep -cx '# Shared persona protocol (slim)' $T/.claude/agents/improvement-optimizer.md`
   stdout: `1`, exit 0
   mutation: not in `SLIM_TIER_PERSONAS` → `0`.
3. run: `F="commands/improvement-review.md agents/improvement-optimizer.md bin/improvement-ledger.js"; grep -c 'improvement-ledger.js propose' commands/improvement-review.md; grep -hE "git apply|['\"]apply['\"]" $F | grep -v -- '--check' | wc -l | tr -d ' '; grep -cE '^\| .improvement-optimizer. \| sonnet \|' README.md`
   stdout: `>=1`, `0`, `1`, exit 0
   mutation: a bare `git apply` line → second line `1`.
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
5. run: `bash tests/validate.sh >/dev/null 2>&1` (timeout 600000 ms, after the last commit)
   exit: 0
