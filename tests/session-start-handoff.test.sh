#!/usr/bin/env bash
# session-start.sh loads .claude/handoff/next.md once on source=clear.
set -u
cd "$(dirname "$0")/.."
fail=0
hook="${SESSION_START_HOOK:-$PWD/hooks/scripts/session-start.sh}"
d="$(mktemp -d)"
shim="$(mktemp -d)"
trap 'chmod -R u+w "$d"; rm -rf "$d" "$shim"' EXIT

fresh() {
  rm -rf "$d/.claude"; mkdir -p "$d/.claude/handoff"
  echo '{}' > "$d/.claude/persona-config.json"
  printf '## Work completed\nHX-7\n' > "$d/.claude/handoff/next.md"
}
run() { printf '{"session_id":"s","hook_event_name":"SessionStart","source":"%s"}' "$1" | CLAUDE_PROJECT_DIR="$d" bash "$hook" > "$d/o" 2>/dev/null; rc=$?; }
# Run the hook with a failing <cmd> first in PATH (for this run only).
run_failing() {
  printf '#!/bin/sh\nexit 1\n' > "$shim/$1"; chmod +x "$shim/$1"
  PATH="$shim:$PATH" run clear
  rm -f "$shim/$1"
}
ok() { if [ "$2" = "$3" ]; then echo "OK   $1"; else echo "FAIL $1 (got '$2', want '$3')"; fail=1; fi; }
loaded() { jq -r '.hookSpecificOutput.additionalContext // empty' "$d/o" 2>/dev/null | grep -c HX-7 || true; }
pending() { [ -f "$d/.claude/handoff/next.md" ] && echo 1 || echo 0; }
consumed() { ls "$d"/.claude/handoff/consumed/*.md 2>/dev/null | wc -l | tr -d ' '; }

fresh; run startup
ok "startup: exit 0" "$rc" 0
ok "startup: not loaded" "$(grep -c HX-7 "$d/o" || true)" 0
ok "startup: next.md kept" "$(pending)" 1

fresh; run clear
ok "clear: exit 0" "$rc" 0
ok "clear: loaded as additionalContext" "$(loaded)" 1
ok "clear: next.md moved away" "$(pending)" 0
ok "clear: one consumed file" "$(consumed)" 1

run clear
ok "second clear: exit 0" "$rc" 0
ok "second clear: nothing loaded" "$(grep -c HX-7 "$d/o" || true)" 0

fresh; run clear; printf 'HX-8\n' > "$d/.claude/handoff/next.md"; run clear
ok "two clears: two consumed files" "$(consumed)" 2
ok "two clears: both kept" "$(cat "$d"/.claude/handoff/consumed/*.md | grep -cE 'HX-[78]' || true)" 2
ok "consumed name has random suffix" "$(ls "$d/.claude/handoff/consumed" | grep -cE '^[0-9]{8}T[0-9]{6}Z-[A-Za-z0-9]{6}\.md$' || true)" 2

fresh; chmod u-w "$d/.claude/handoff"; run clear; chmod u+w "$d/.claude/handoff"
ok "failed move: exit 0" "$rc" 0
ok "failed move: not loaded" "$(grep -c HX-7 "$d/o" || true)" 0

for cmd in mktemp mv; do
  fresh; run_failing "$cmd"
  ok "$cmd fails: exit 0" "$rc" 0
  ok "$cmd fails: not loaded" "$(grep -c HX-7 "$d/o" || true)" 0
  ok "$cmd fails: next.md kept" "$(pending)" 1
done

fresh; : > "$d/.claude/handoff/next.md"; run clear
ok "empty handoff: nothing loaded" "$(grep -c 'session handoff' "$d/o" || true)" 0

fresh; chmod 000 "$d/.claude/handoff"; run clear; chmod 755 "$d/.claude/handoff"
ok "unreadable handoff dir: exit 0" "$rc" 0
ok "unreadable handoff dir: not loaded" "$(grep -c HX-7 "$d/o" || true)" 0

exit "$fail"
