#!/usr/bin/env bash
# Deliver the armed handoff once on /clear; yield to a typed .claude/handoff/next.md.
input="$(cat 2>/dev/null || true)"
[ "$(printf '%s' "$input" | jq -r '.source // empty' 2>/dev/null)" = clear ] || exit 0
proj="${CLAUDE_PROJECT_DIR:-$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)}"
[ -n "$proj" ] || exit 0
st="${HOME}/.claude/handoffs/$(printf '%s' "$proj" | sed 's/[^A-Za-z0-9]/-/g')"
gen="$(tr -d '[:space:]' < "$st/armed" 2>/dev/null || true)"
case "$gen" in ''|*[!A-Za-z0-9-]*) exit 0;; esac
json="$st/handoff-$gen.json"; md="$st/handoff-$gen.md"
[ -s "$json" ] || exit 0
text="$(cat "$json" 2>/dev/null)" || exit 0

yield=0
[ -e "$proj/.claude/handoff/next.md" ] && yield=1
if [ "$yield" -eq 0 ]; then
  jm="$(stat -c %Y "$json" 2>/dev/null || echo 0)"
  for f in "$proj"/.claude/handoff/consumed/*; do
    [ -e "$f" ] || continue
    [ "$(stat -c %Z "$f" 2>/dev/null || echo 0)" -ge "$jm" ] && { yield=1; break; }
  done
fi

dest=consumed; [ "$yield" -eq 1 ] && dest=superseded
mkdir -p "$st/$dest" 2>/dev/null || exit 0
mv -f "$json" "$st/$dest/" 2>/dev/null && { [ ! -e "$md" ] || mv -f "$md" "$st/$dest/" 2>/dev/null; } || exit 0
: > "$st/armed" 2>/dev/null
[ "$yield" -eq 0 ] || exit 0
jq -n --arg msg "context-guard handoff (generation $gen):
$text" '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $msg}}'
exit 0
