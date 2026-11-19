Unit: il-harden

## Objective
Plan unit `il-harden` (after U3, before U4). Harden `bin/improvement-ledger.js`:
- Validation pushes a violation, never throws, for a null `problems[]` element, a non-array `attempts` or a null attempt.
- Aliases live in a null-prototype map, so `__proto__` records an alias.
- One `loadLedger(root)` validates after every ledger load and exits 1 on a violation, writing nothing.
- One project root for `init`, `open-problem`, `collect`, `gates` and `gate-fp`: `--project <dir>` if given, else the git toplevel, else the cwd. Ledger, signals and `gate-fp.jsonl` resolve from it. `validate <file>` stays as given.
- `caught` counts only lines whose 2nd field is `denied` or `grant-denied` and 3rd is exactly `hook=<gate without .sh>`. Set `log_source: null` for `task-gate.sh` and `microworld-rerun.sh`: no line of theirs carries that field.
- `collect` never throws without git history (no repo, or no commits): `totals.escaped_defects` is `null`.

Cases `(ilh-1)`-`(ilh-6)` above `failures > 0`, in this order: the three validation inputs exit 1 naming `problems[0]`, no `TypeError`; `open-problem __proto__` twice keeps one problem and `.aliases | has("__proto__")`; a fixture `review-audit.log` with decoys (`asked`/`completed` lines, a `defer:` line naming both gates, `hook=harness-integrity-gate-x`) counts 1 and 1, and each measured gate's hook script holds the printf it counts; a corrupt ledger makes `open-problem` exit 1, file unchanged; from a git subdir every command uses the toplevel and no `sub/.claude` appears; `collect` without history exits 0 with `escaped_defects` null. One `[Unreleased]` bullet: `il-harden`.

## Retrieval
No tracker issue. Plan unit `il-harden` in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (via `--update`)

## Tests that read these files
`tests/validate.sh` runs the suite (read-only); no other test reads or pins them.

## Do NOT touch
- `bin/outcome-classes.js`, `bin/cli.js`, `hooks/` (read only), `agents/`, `templates/`, `docs/`, `tests/validate.sh`
- cases `(il-1)`-`(il-10)`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(ilh-[1-6]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `6`
   mutation: plain `{}` aliases → (ilh-2) FAIL; substring `caught` → (ilh-3) FAIL; cwd ledger path → (ilh-5) FAIL.
2. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10)\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `10`
3. run: `bash docs/plans/crsi-memory/criteria/il-harden-real-logs.sh`
   exit: 0
   stdout: `real-logs: ok`
   mutation: restore the substring count → `mismatch` lines, exit 1.
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
