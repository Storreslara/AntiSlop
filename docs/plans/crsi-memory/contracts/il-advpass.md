Unit: il-advpass

## Objective
Plan unit `il-advpass` (after U4, before U5): let `advisory` record a PASS.
- PASS: `--classes` omitted, `''` or `none` records `"classes": []`. Any other value, a valid `CLASSES` name included, exits 2: a PASS has no failure classes.
- FAIL: unchanged; one or more labels, each a `CLASSES` name. Omitted, `''` or `none` exits 2.
- `--tier` stays required for both. An exit 2 writes nothing.
- `agents/reviewer.md`: "after the verdict, run" becomes "once the verdict is decided and before you return it, run" (one line); the parenthesis becomes "labels only; a PASS omits --classes". The final message stays ONLY the verdict block.

Nothing under `enforce` changes: (il-12) stays green. Cases `(ilp-1)`-`(ilp-4)` above `failures > 0`, under `off`: PASS omitted/`''`/`none` gives three `[]` lines; PASS `vacuous` or `bogus` exits 2; a missing `--tier` exits 2; FAIL omitted/`''`/`none` exits 2, nothing added. One `[Unreleased]` bullet: `il-advpass`.

Out of scope: validating arguments before reading the mode, the unlocked ledger append, the other `il-advisory.pass` notes, the adapter reviewer ports.

## Retrieval
No tracker issue. Plan unit `il-advpass` in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `agents/reviewer.md`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/agents/reviewer.md`, `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Do NOT touch
- `bin/outcome-classes.js`, `bin/cli.js`, `hooks/`, `templates/`, `adapters/`, `docs/`, other `agents/`, `tests/validate.sh`
- cases `(il-1)`-`(il-12)`, `(ilh-1)`-`(ilh-6)`; avoid the `c41_pattern` phrases

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(ilp-[1-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `4`
   mutation: still require `--classes` on PASS → (ilp-1) FAIL; take a class on PASS → (ilp-2) FAIL; take `none` on FAIL → (ilp-4) FAIL.
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\((il-([1-9]|1[012])|ilh-[1-6])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `18`
3. run: `f=agents/reviewer.md; grep -c 'improvement-ledger.js advisory' $f; grep -c 'once the verdict is decided and before you return it, run' $f; grep -c 'a PASS omits --classes' $f; grep -c 'after the verdict, run' $f; true`
   exit: 0
   stdout: `1` then `1` then `1` then `0`
   (baseline: `1`, `0`, `0`, `1`)
   mutation: keep the old wording → `1` then `0` then `0` then `1`.
4. run: `bash docs/plans/crsi-memory/criteria/il-advpass-pins.sh`
   exit: 0
   stdout: empty
   (tests reading `reviewer.md`, review-gating-off, harness-integrity-gate; about 1 min)
5. run: `node bin/cli.js --update >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
