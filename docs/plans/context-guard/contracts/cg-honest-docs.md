Unit: cg-honest-docs

## Objective
Plan `2026-11-23-context-guard` D7/D10 (owner 2026-11-23: "Honest manifest + docs only"). No behaviour change: no code reads `userConfig` (`register` takes `on` only).
- `context-guard/.claude-plugin/plugin.json`: drop `userConfig` (both entries, so the object goes); `description` says what exists: a "New session with handoff" button and a `/cg-handoff [disarm]` command that write a handoff document and clear, and a SessionStart(clear) consumer that loads it once. Version stays `0.1.0`.
- `context-guard/README.md`: no warn/auto settings or other unbuilt feature; list what the plugin does; keep the launch line as is.
- `context-guard/MANUAL-ACCEPTANCE.md`: `## Launch` step 1 is the README launch line verbatim, in backticks. `## Partial-move notice`: say it is a "known hard step" and give the manual setup proven 2026-11-23: run `/cg-handoff` (arms, no clear); in `~/.claude/handoffs/<project-key>/` replace `handoff-<gen>.md` with a non-empty directory of that name and create an empty file `consumed/handoff-<gen>.md`; then `/clear` (the md move fails, so the notice shows and nothing loads).
- One `context-guard/CHANGELOG.md` bullet. Commit before criterion 5.

## Affected files
- `context-guard/.claude-plugin/plugin.json`
- `context-guard/README.md`
- `context-guard/MANUAL-ACCEPTANCE.md`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `context-guard/hooks/`, `context-guard/tests/`, `docs/plans/`, `.claude-plugin/`

## Acceptance criteria
1. run: `cd context-guard; for f in README.md MANUAL-ACCEPTANCE.md .claude-plugin/plugin.json; do grep -ciE 'warnAtPercent|autoAtPercent|warns when|runs by itself|fills up' $f || true; done; jq -r '(.userConfig // {}) | length' .claude-plugin/plugin.json; jq -r .description .claude-plugin/plugin.json | grep -c cg-handoff`
   exit: 0
   stdout: `0` then `0` then `0` then `0` then `1`
   mutation: README keeps `Settings: warnAtPercent` → first line `1`.
2. run: `r=$(grep -m1 '^cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude ' context-guard/README.md); [ -n "$r" ] && awk '/^## Launch$/{f=1;next} /^## /{f=0} f' context-guard/MANUAL-ACCEPTANCE.md | grep -qF "\`$r\`" && echo same`
   exit: 0
   stdout: `same`
   mutation: the manual keeps `claude --plugin-dir context-guard` → empty.
3. run: `s=$(awk '/^## Partial-move notice$/{f=1;next} /^## /{f=0} f' context-guard/MANUAL-ACCEPTANCE.md); for p in '/cg-handoff' 'consumed/handoff-' 'known hard step'; do printf '%s\n' "$s" | grep -qF -- "$p" || echo "$p"; done`
   exit: 0
   stdout: empty
   mutation: the old one-line instruction → prints all three.
4. run: `bash docs/plans/context-guard/kit/manual-check.sh context-guard/MANUAL-ACCEPTANCE.md; claude plugin validate context-guard >/dev/null 2>&1 || echo validate-plugin; claude plugin test context-guard >/dev/null 2>&1 || echo tests`
   exit: 0
   stdout: empty
5. run: `git diff --quiet HEAD -- context-guard && bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
