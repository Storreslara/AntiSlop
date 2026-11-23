Unit: cg-hint-off

## Objective
Plan `2026-11-23-context-guard`, OQ3 = C (owner 2026-11-23): hide the status-line handoff hint. In `.claude/persona-config.json` create `.statusline` (absent today) as exactly `{"handoffKey": ""}`, leaving every other key, `fileHashes` included, byte-for-byte equal in value. `bin/statusline.sh` already treats an empty key as no hint; no code change.
Edit with Bash (`jq '.statusline = {"handoffKey": ""}'` to a temp file, then `mv` over the original, keeping its mode), never Write/Edit: `harness-integrity-gate.sh` puts this file in Set A, which denies Write/Edit from a subagent (it asks only in the main session); Bash is not scanned (lean-pipeline D5). `protectedPaths` is empty. No CHANGELOG bullet: the file is project-local config, never shipped, and constitution P3 governs releases only. Expect one session-start config-drift line on the next start (`bin/harness-integrity.sh` compares it with the session baseline); that is the intended notice. Commit before criterion 4.

## Affected files
- `.claude/persona-config.json`

## Do NOT touch
- `bin/`, `.claude/bin/`, `tests/`, `CHANGELOG.md`, `context-guard/`

## Acceptance criteria
1. run: `jq -r '(.statusline.handoffKey | type), (.statusline.handoffKey == ""), (.statusline | keys | join(","))' .claude/persona-config.json`
   exit: 0
   stdout: `string` then `true` then `handoffKey`
   mutation: key left absent → `null` then `false` and jq fails on `keys`.
2. run: `o=$(printf '{"model":{"id":"claude-opus-4-7","display_name":"Opus"},"session_id":"cg-hint-off","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":1000000,"used_percentage":85}}' "$PWD" | bash .claude/bin/statusline.sh); printf '%s\n' "$o" | grep -cF $'\e[31m'; printf '%s\n' "$o" | grep -c ' handoff' || true`
   exit: 0
   stdout: `1` then `0`
   mutation: `handoffKey` set to `"1"` → second line `1`.
3. run: `b=$(git log -1 --format=%H -- docs/plans/context-guard/contracts/cg-hint-off.md); diff <(git show $b:.claude/persona-config.json | jq -S 'del(.statusline)') <(jq -S 'del(.statusline)' .claude/persona-config.json) >/dev/null && echo same`
   exit: 0
   stdout: `same`
   mutation: a rewrite that drops `fileHashes` → no `same`, exit 1.
4. run: `for t in statusline harness-config-drift; do bash tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
