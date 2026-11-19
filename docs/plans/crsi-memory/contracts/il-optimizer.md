Unit: il-optimizer

## Objective
Plan U8, D8.
- `agents/improvement-optimizer.md`: `model: sonnet`, `tools: Read, Grep, Glob`, no `memory:`. Body: proposals as text (problem id, diff, `--predict`, `--direction`, why); never edit, run or apply.
- `commands/improvement-review.md`: run `collect`, `rescore`, `digest` via `.claude/bin/improvement-ledger.js`; spawn `improvement-optimizer` if installed (else name `--personas=`); `propose` each diff, then `decide`.
- `digest [--max-bytes <n>]` (default 8000): totals, then attempts newest first (status, predicted, verdict, reason), <=n bytes; a cut ends `truncated: <k> attempts`.
- Register: `bin/cli.js` `OPTIONAL_PERSONAS`, `SLIM_TIER_PERSONAS`, ADAPT label, new `OPT_IN_PERSONAS` (`--yes` skips it; prompt default no); `tests/validate.sh` :326 loop; `tests/cli-backfill.test.js` slim lists; `README.md` table.
- In these sources: no bare `git apply`, no `c41_pattern` phrase (`tests/harness-integrity-gate.test.sh`).

Cases above `failures > 0`: `(il-25)` exact frontmatter; `(il-26)` 40 attempts: `--max-bytes 4000` cuts (k>0), 100000 does not. CHANGELOG bullet: `il-optimizer`.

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
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `hooks/`, `templates/`, `adapters/`, other `agents/`, the protocol matrix

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-9]|2[0-6])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   stdout: `24`
   exit: 0
   mutation: `Bash` in `tools:` → (il-25) FAIL; no cap → (il-26) FAIL.
2. run: `R=$PWD; i(){ T=$(mktemp -d); (cd $T && git init -q && HOME=$(mktemp -d) node $R/bin/cli.js --yes $1 &>/dev/null); }; i --personas=improvement-optimizer; grep -cx '# Shared persona protocol (slim)' $T/.claude/agents/improvement-optimizer.md; i; ls $T/.claude/agents | grep -cxE '(spec-master|improvement-optimizer)\.md'`
   stdout: `1` then `1`
   exit: 0
   mutation: not slim → first `0`; `--yes` installs it → second `2`.
3. run: `F="commands/improvement-review.md agents/improvement-optimizer.md bin/improvement-ledger.js"; grep -c 'improvement-ledger.js propose' commands/improvement-review.md; grep -hE "git apply|['\"]apply['\"]" $F | grep -v -- '--check' | wc -l | tr -d ' '; grep -cE '^\| .improvement-optimizer. \| sonnet \|' README.md`
   stdout: 1+, `0`, `1`
   exit: 0
   mutation: a bare `git apply` → second `1`.
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
