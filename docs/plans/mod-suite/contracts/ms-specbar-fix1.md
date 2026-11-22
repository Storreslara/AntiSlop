Unit: ms-specbar

## Objective
fix-of: none (pre-review scope gap: criterion 6 of `ms-specbar.md` failed at 8c0f0f61; no `.fail` record exists)
diagnosis: none

Register the new hook in the two lists that enumerate every `hooks/scripts/*.sh`; change nothing else in the unit.
1. `docs/trust-model.md`: below the `agent-audit.sh` paragraph after the second table, add this paragraph verbatim (prose, not a table row, so `EXPECTED_SELF_REPORTED_COUNT` in `tests/trust-model-bijection.test.js` stays 10):
   `` `hooks/scripts/active-spec.sh` (unit ms-specbar) is an advisory recorder registered on `PreToolUse (Agent)`: it never blocks, writes only `.claude/active-spec` for the status-line spec bar, and asserts no trust claim, so it has no row above. ``
2. `bin/improvement-ledger.js` `GATES`: insert as the first entry (alphabetical) verbatim:
   `{ gate: 'active-spec.sh', rationale: 'Advisory recorder, not a gate: the status-line spec bar needs the plan this session is dispatching.', should_catch: 'Nothing: it never blocks; it only writes .claude/active-spec for an Agent dispatch whose first line is Unit: <id>.', log_source: null },`
   Copy to `.claude/bin/improvement-ledger.js` and update its `fileHashes` value in `.claude/persona-config.json`. `docs/trust-model.md` has no `.claude/` or `templates/` copy.
3. Append `; registered in the trust model and the ledger gates list (ms-specbar-fix1)` to the existing `ms-specbar` CHANGELOG bullet; no new bullet.
Commit before running criterion 4: `tests/abtest-arms.test.sh` checks `git diff --quiet HEAD -- hooks` and fails on any uncommitted `hooks/` edit.

## Retrieval
No tracker issue. Plan `docs/plans/2026-11-22-mod-suite.md`; original `docs/plans/mod-suite/contracts/ms-specbar.md` (its criteria 1-5 stay green).

## Affected files
- `docs/trust-model.md`
- `bin/improvement-ledger.js`
- `.claude/bin/improvement-ledger.js`
- `.claude/persona-config.json`
- `CHANGELOG.md`

## Do NOT touch
- `tests/`, `hooks/`, `bin/statusline.sh`, `agents/`, `templates/`, `docs/plans/mod-suite/`

## Acceptance criteria
1. run: `node tests/trust-model-bijection.test.js 2>&1 | grep -c '^FAIL' || true`
   exit: 0
   stdout: `0`
   mutation: paragraph removed → `1`.
2. run: `node bin/improvement-ledger.js gates --json | jq -r '.[]|select(.gate=="active-spec.sh")|(.rationale|length>0),(.should_catch|startswith("Nothing:"))'`
   exit: 0
   stdout: `true` then `true`
   mutation: entry removed → empty stdout.
3. run: `cmp bin/improvement-ledger.js .claude/bin/improvement-ledger.js && [ "$(jq -r '.fileHashes[".claude/bin/improvement-ledger.js"]' .claude/persona-config.json)" = "$(sha256sum .claude/bin/improvement-ledger.js | cut -d' ' -f1)" ] && echo ok`
   exit: 0
   stdout: `ok`
4. run: `bash tests/improvement-ledger.test.sh >/dev/null 2>&1 || echo il; bash tests/abtest-arms.test.sh >/dev/null 2>&1 || echo ab; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
