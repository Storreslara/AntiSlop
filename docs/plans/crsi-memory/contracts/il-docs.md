Unit: il-docs

## Objective
Plan U10. Last unit; every other unit has landed.
- `bin/improvement-ledger.js --help`: print one line, `subcommands: ` plus the dispatch table's keys, space-separated, in table order; exit 0. Derive it from the table, never a hand list.
- `docs/self-improvement-loops.md`: retitle to `# How this plugin improves itself: the three feedback loops` and mention Loop C in the intro. Add `## Loop C: the improvement ledger (every project)` before `## Where the loops meet`, stating in prose:
  - D2 ledger dir and files; D4 counts only. D4's escaped-defect rule must use the literals `escaped_defects`, `^fix\(<id>\)` and `committer date`
  - D5 verdicts, D6 held-out surfaces, D7 surface classes with `improvementLedger.openSurfaces`
  - D8 optimizer: the literal `tools: Read, Grep, Glob`, and that the persona never applies an edit (literal `never applies`)
  - D10: opt-in `improvementLedger.export` to `~/.claude/antislop-improvement-ledger/<project-id>.jsonl`, and the session-start prompt
  - usage: `/antislop:improvement-review`, plus a fenced block holding the exact `--help` line
- In Loop A, add one note line holding both `~/seb_claude_setup` and `~/AntiSlop` (the repo was renamed). Leave the rest of Loop A as is.
- `README.md` `## Docs`: one paragraph naming `/antislop:improvement-review` and `docs/self-improvement-loops.md`.

One `[Unreleased]` bullet: `il-docs`. Avoid the `c41_pattern` phrases of `tests/harness-integrity-gate.test.sh`.

## Retrieval
No tracker issue. Plan U10 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `docs/self-improvement-loops.md`
- `README.md`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `agents/`, `commands/`, `templates/`, `hooks/`, `bin/cli.js`, `tests/validate.sh`, `docs/plans/`

## Acceptance criteria
1. run: `bash docs/plans/crsi-memory/criteria/il-docs.sh`
   stdout: `6`
   exit: 0
   (baseline: `0`, exit 1)
   mutation: rename `export` in the doc's `subcommands:` line → `5`, exit 1; move `never applies` out of Loop C → `5`.
2. run: `D=docs/self-improvement-loops.md; grep -cx '# How this plugin improves itself: the three feedback loops' $D; grep -cE 'seb_claude_setup.*~/AntiSlop|~/AntiSlop.*seb_claude_setup' $D`
   stdout: `1` then `1`
   exit: 0
   (baseline: `0`, `0`)
   mutation: drop the note → second line `0`, exit 1.
3. run: `awk 'BEGIN{RS=""} /antislop:improvement-review/ && /self-improvement-loops\.md/{n++} END{print n+0}' README.md`
   stdout: `1`
   exit: 0
   (baseline: `0`)
   mutation: drop the doc path → `0`.
4. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-9]|2[0-8])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   stdout: `26`
   exit: 0
5. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
