#!/usr/bin/env bash
# PreToolUse (Agent): record which plan unit this session is working on; never blocks.
in=$(cat)
sid=$(jq -r '.session_id // empty' <<<"$in" 2>/dev/null)
first=$(jq -r '.tool_input.prompt // empty' <<<"$in" 2>/dev/null | grep -m1 -v '^[[:space:]]*$')
dir=${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$in" 2>/dev/null)}
id=$(sed -nE 's/^[[:space:]]*Unit:[[:space:]]*([A-Za-z0-9_.-]+)[[:space:]]*$/\1/p' <<<"$first" | sed -E 's/-fix[0-9]+$//')
if [ -n "$sid" ] && [ -n "$id" ] && [ -d "$dir/.claude" ]; then
  m=$(cd "$dir" && ls -d docs/plans/*/contracts/"$id".md 2>/dev/null)
  if [ -n "$m" ] && [ "$(wc -l <<<"$m")" = 1 ]; then
    plan=${m%/contracts/*}
    printf 'session=%s plan=%s unit=%s\n' "$sid" "$plan" "$id" > "$dir/.claude/active-spec"
  fi
fi
exit 0
