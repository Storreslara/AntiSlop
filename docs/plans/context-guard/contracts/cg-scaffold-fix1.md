Unit: cg-scaffold

## Objective
fix-of: none (pre-review contract defect: criterion 5 of cg-scaffold.md greps the quiet validate.sh stdout)
diagnosis: none

Contract-only. `tests/validate.sh` is quiet by default (prints only `Counts:` and `Full log:`); `ANTISLOP_VALIDATE_VERBOSE=1` (`tests/validate.sh:20`) prints the full stream. The writer's commit ec4ee3fe (base dda9c86a) stands: no code change, route to review. Criteria 1-4 are the original's, unchanged; 5 replaces original criterion 5, and 6 proves 5 can fail without a second full run. Precheck still runs the original's criterion 5 from the baseline; its fail line is expected, not a FAIL ground.

## Retrieval
Plan `docs/plans/2026-11-23-context-guard.md`; original `docs/plans/context-guard/contracts/cg-scaffold.md`.

## Affected files
- `context-guard/.claude-plugin/plugin.json`
- `context-guard/hooks/hooks.json`
- `context-guard/hooks/register.tsx`
- `context-guard/hooks/consume-handoff.sh`
- `context-guard/README.md`
- `context-guard/CHANGELOG.md`
- `context-guard/tests/scaffold.test.ts`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- any file: this fix edits nothing; the list above is the original scope, kept for the precheck scope check

## Acceptance criteria
1. run: `jq -r '.name, .version, .userConfig.warnAtPercent.default, .userConfig.autoAtPercent.default' context-guard/.claude-plugin/plugin.json`
   exit: 0
   stdout: `context-guard` then `0.1.0` then `70` then `80`
2. run: `jq -r '.modules[0], (.hooks.SessionStart[] | select(.matcher == "clear") | .hooks[0].command)' context-guard/hooks/hooks.json; git ls-files -s context-guard/hooks/consume-handoff.sh | cut -c1-6`
   exit: 0
   stdout: `./register.tsx` then `bash "${CLAUDE_PLUGIN_ROOT}/hooks/consume-handoff.sh"` then `100755`
3. run: `claude plugin validate context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `rc=0`
   mutation: delete `context-guard/hooks/register.tsx` → `rc=1`.
4. run: `claude plugin test context-guard 2>&1 | grep -cxE ' 0 fail'; claude plugin test context-guard >/dev/null 2>&1; echo rc=$?`
   exit: 0
   stdout: `1` then `rc=0`
   mutation: a syntax error in `register.tsx` → `rc=1`.
5. run: `o=$(ANTISLOP_VALIDATE_VERBOSE=1 bash tests/validate.sh 2>&1); printf '%s\n' "$o" | grep -cxE 'OK   context-guard: (plugin validate|plugin test|shell tests)'; printf '%s\n' "$o" | grep -c '^FAIL' || true` (Bash tool timeout 600000)
   exit: 0
   stdout: `3` then `0`
6. run: `b=$(awk '/^echo "== context-guard:/{f=1} f{print} f&&/^fi$/{exit}' tests/validate.sh); X=$(mktemp -d); printf '#!/bin/sh\nexit 1\n' > $X/claude; chmod +x $X/claude; bash -c "fail=0; $b" | grep -cxE 'OK   context-guard: (plugin validate|plugin test|shell tests)'; PATH=$X:$PATH bash -c "fail=0; $b" | grep -cxE 'FAIL context-guard: (plugin validate|plugin test)'`
   exit: 0
   stdout: `3` then `2`
   mutation: the block alone, with a `claude` shim that exits 1, prints two `FAIL` lines; in a full run that makes criterion 5 print fewer than `3` OK lines and a non-zero FAIL count.
