Unit: il-gates

## Objective
Plan U3, D10 (Gates) in `docs/plans/2026-11-19-crsi-memory.md`. Add a gate table as a constant in `bin/improvement-ledger.js`, so it ships with the script. It has one entry per distinct `hooks/scripts/*.sh` command registered in `hooks/hooks.json`, with these fields:
- `gate`: the script basename
- `rationale`
- `should_catch`
- `log_source`: a `.claude/`-relative log path, or null when the gate writes no log

Add `gates [--json] [--project <dir>]`. It prints each entry with:
- `caught`: lines in `log_source` naming the gate, or `null` when `log_source` is null; never `0` for an unmeasured gate
- `false_positives`: lines in `gate-fp.jsonl` for that gate

Add `gate-fp <gate> <ref> --reason "<text>"`, which appends `{ts, gate, ref, reason}` to `.claude/improvement-ledger/gate-fp.jsonl`. A missing `--reason`, an unknown gate, or a reason over 200 bytes exits 2 and writes nothing.

Add cases `(il-8)`-`(il-10)` above the suite's `failures > 0` exit. `(il-8)` computes the expected set from `hooks/hooks.json` with `jq` at test time; never pin a count. Add one `[Unreleased]` bullet naming `il-gates`.

## Retrieval
No tracker issue. Plan U3 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), only via `node bin/cli.js --update --force-render`

## Do NOT touch
- `hooks/` (read `hooks/hooks.json` only), `bin/cli.js`, `tests/validate.sh`, `agents/`, `templates/`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-(8|9|10)\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `3`
   mutation: blank one entry's `rationale` → (il-8) FAIL; remove one table entry → (il-8) FAIL (set inequality).
2. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-9\)'`
   exit: 0
   stdout: `1`; the case asserts `caught` is JSON `null` for a `log_source: null` gate
   mutation: default `caught` to `0` → `0`, exit 1.
3. run: `bash tests/improvement-ledger.test.sh 2>&1 | grep -cE '^OK +\(il-10\)'`
   exit: 0
   stdout: `1`; the case asserts exit 2 and an absent or unchanged `gate-fp.jsonl`
   mutation: make `--reason` optional → `0`, exit 1.
4. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-[1-7]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `7`
5. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
