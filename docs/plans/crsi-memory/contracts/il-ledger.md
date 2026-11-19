Unit: il-ledger

## Objective
Plan U1, D1-D3 in `docs/plans/2026-11-19-crsi-memory.md`. Move `CLASSES`, `readMarkers` and `failClasses` out of `scripts/unit-outcomes.js` into a new shipped module `bin/outcome-classes.js`, and have unit-outcomes `require('../bin/outcome-classes.js')`. Its output must be byte-identical. `tests/unit-outcomes.test.js` copies the script alone to a temp dir (era-null cutover test); also copy `bin/outcome-classes.js` to `<tmp>/bin/`.

Add `bin/improvement-ledger.js` with three subcommands:
- `init`: creates `.claude/improvement-ledger/ledger.json` as `{next_id:1, aliases:{}, problems:[]}`
- `validate <file>`: exit 1 on a schema violation
- `open-problem "<root cause>"`: an identical name merges into the existing entry and records the alias

Schema: each attempt needs `predicted`, and any string field over 200 bytes is a violation. Ship both files via `BIN_HELPER_FILES`, and add `{{DOTDIR}}/improvement-ledger/` to `OPERATIONAL_GITIGNORE_PATTERNS`. Create `tests/improvement-ledger.test.sh` with cases `(il-1)`-`(il-4)` above its `failures > 0` exit, printing `OK   (il-n) ...` or `FAIL (il-n) ...`, and register it in `tests/validate.sh`. Add one `[Unreleased]` bullet naming `il-ledger`.

## Retrieval
No tracker issue. Plan U1 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/outcome-classes.js`
- `scripts/unit-outcomes.js`
- `tests/unit-outcomes.test.js`
- `bin/improvement-ledger.js`
- `bin/cli.js`
- `.gitignore`
- `tests/improvement-ledger.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/bin/outcome-classes.js`, `.claude/persona-config.json` (fileHashes), only via `node bin/cli.js --update --force-render`

## Do NOT touch
- `hooks/`, `agents/`, `templates/`, `adapters/`, `docs/audits/`, `docs/plans/`

## Acceptance criteria
1. run: `bash docs/plans/crsi-memory/criteria/il-ledger-parity.sh 065ebad4 && node tests/unit-outcomes.test.js >/dev/null`
   exit: 0
   stdout: `parity: 356 lines`
   mutation: change the `vacuous` keyword in `bin/outcome-classes.js` → `parity: outputs differ`, exit 1.
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
   mutation: drop the 200-byte check → (il-4) FAIL, exit 1; drop the alias write → (il-3) FAIL.
3. run: `R=$PWD; T=$(mktemp -d); H=$(mktemp -d); (cd $T && git init -q && HOME=$H node $R/bin/cli.js --yes >/dev/null 2>&1); ls $T/.claude/bin/improvement-ledger.js $T/.claude/bin/outcome-classes.js >/dev/null && grep -cx '.claude/improvement-ledger/' $T/.gitignore`
   exit: 0
   stdout: `1`
   mutation: drop `outcome-classes.js` from `BIN_HELPER_FILES` → `ls` fails, exit 2.
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory' && git check-ignore -q .claude/improvement-ledger/x`
   exit: 0 (after the last commit)
5. run: `bash tests/validate.sh >/dev/null 2>&1` (timeout 600000 ms, after the last commit)
   exit: 0
