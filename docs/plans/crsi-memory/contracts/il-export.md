Unit: il-export

## Objective
Plan U5, D4 and D10 (Export). Add `export [--project <dir>]` to `bin/improvement-ledger.js`.
- Enabled only when `.improvementLedger.export` in `<project>/.claude/persona-config.json` is JSON `true`. Otherwise print `export: off`, exit 0, create nothing.
- Target: `$HOME/.claude/antislop-improvement-ledger/<project-id>.jsonl`. `<project-id>` is the first 12 hex characters of sha256 of `fs.realpathSync(<project>)`.
- Each run rewrites the target from `signals.jsonl`, one line per snapshot, projected onto this whitelist (no pass-through):
  - top level: `ts`, `plugin_version`, `gating_mode`, `totals`, `units`
  - each `units[]` row: `id`, `first_ts`, `pass_ts`, `fail_blocks`, `fail_classes`, `tier`, `refutation`
- No `signals.jsonl`: print `export: no signals`, exit 0, create nothing.

In `templates/persona-config.schema.json`, add `improvementLedger` (object) with `export` (boolean, default false). Add cases `(il-13)`-`(il-15)` above the `failures > 0` exit; each sets `HOME=$(mktemp -d)`. Add one `[Unreleased]` bullet naming `il-export`.

## Retrieval
No tracker issue. Plan U5 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `templates/persona-config.schema.json`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), only via `node bin/cli.js --update --force-render`

## Do NOT touch
- `bin/cli.js`, `bin/outcome-classes.js`, `tests/validate.sh`, `hooks/`, `agents/`

## Acceptance criteria
1. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-13\)'`
   exit: 0
   stdout: `1`; key absent, then `false`: `export: off` and no `$HOME/.claude/antislop-improvement-ledger/`
   mutation: treat an absent key as true → `0`, exit 1.
2. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-14\)'`
   exit: 0
   stdout: `1`; the fixture's `signals.jsonl` carries an extra top-level and unit-row key `defects: "SECRET-DEFECT-TEXT"`; after two runs the export has `signals.jsonl`'s line count, every `jq 'keys'` set is within the whitelist, and no `SECRET-DEFECT-TEXT`
   mutation: copy lines verbatim → `0`, exit 1; append instead of rewrite → `0`.
3. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-15\)'`
   exit: 0
   stdout: `1`; the file name equals `$(printf %s "$(realpath "$T")" | sha256sum | cut -c1-12).jsonl`
   mutation: name the file by basename → `0`, exit 1.
4. run: `jq -e '.properties.improvementLedger.properties.export | .type == "boolean" and .default == false' templates/persona-config.schema.json`
   exit: 0
   stdout: `true`
   mutation: set `default` to true → `false`, exit 1.
5. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10)\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `10`
6. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
