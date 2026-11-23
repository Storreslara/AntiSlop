Unit: cg-honest-docs

## Objective
fix-of: 2026-11-23T22:44:50Z
diagnosis: none

Fix the `.fail`: the description said `/cg-handoff` clears; it never does (it returns text). That wording came from spec-master's original Objective; this replaces it. Every required and forbidden phrase is in spec-master's `kit/honest-check.sh` (criterion 6):
- `plugin.json` `description` = the script's `DESC` exactly (button writes, then clears; `/cg-handoff` arms without clearing; `disarm` cancels; next `/clear` adds it once unless an antislop typed handoff is pending).
- README: the same, plus hotkey `1`, a failed write toasts `Handoff not written: <reason>` and does not clear, and "Clicking may need the fullscreen renderer" (unproven live) instead of "for clicks".
- MANUAL-ACCEPTANCE: Interop runs `/cg-handoff`, `/antislop:handoff-clear`, `/clear` (the button clears at once); Fork round trip allows a degraded write; the classic click step says "record whether" the click works.
- CHANGELOG: the bullet says `/cg-handoff` never clears.
Commit before criterion 5.

## Affected files
- `context-guard/.claude-plugin/plugin.json`
- `context-guard/README.md`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `context-guard/hooks/`, `context-guard/tests/`, `docs/plans/`, `.claude-plugin/`

## Acceptance criteria
Criteria 1-5 are the original's (mutations in `cg-honest-docs.md`).
1. run: `cd context-guard; for f in README.md MANUAL-ACCEPTANCE.md .claude-plugin/plugin.json; do grep -ciE 'warnAtPercent|autoAtPercent|warns when|runs by itself|fills up' $f || true; done; jq -r '(.userConfig // {}) | length' .claude-plugin/plugin.json; jq -r .description .claude-plugin/plugin.json | grep -c cg-handoff`
   exit: 0
   stdout: `0` then `0` then `0` then `0` then `1`
2. run: `r=$(grep -m1 '^cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude ' context-guard/README.md); [ -n "$r" ] && awk '/^## Launch$/{f=1;next} /^## /{f=0} f' context-guard/MANUAL-ACCEPTANCE.md | grep -qF "\`$r\`" && echo same`
   exit: 0
   stdout: `same`
3. run: `s=$(awk '/^## Partial-move notice$/{f=1;next} /^## /{f=0} f' context-guard/MANUAL-ACCEPTANCE.md); for p in '/cg-handoff' 'consumed/handoff-' 'known hard step'; do printf '%s\n' "$s" | grep -qF -- "$p" || echo "$p"; done`
   exit: 0
   stdout: empty
4. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md; claude plugin validate context-guard >/dev/null 2>&1 || echo validate-plugin; claude plugin test context-guard >/dev/null 2>&1 || echo tests`
   exit: 0
   stdout: empty
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash docs/plans/context-guard/kit/honest-check.sh`
   exit: 0
   stdout: empty
   mutation: the old description (`… command that write a handoff document and clear …`) → prints `manifest: description is not the prescribed sentence`.
