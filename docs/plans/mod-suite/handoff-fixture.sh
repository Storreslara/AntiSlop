# Sourced by ms-handoff-inject criteria (run from the repo root). Builds a temp
# project $d with an empty persona-config and a pending .claude/handoff/next.md
# holding token HX-7. r <source> runs session-start.sh with that source, writes
# its stdout to $d/o and prints rc=<the hook's own exit status>.
d=$(mktemp -d); mkdir -p "$d/.claude/handoff"
echo '{}' > "$d/.claude/persona-config.json"
printf '## Work completed\nHX-7\n' > "$d/.claude/handoff/next.md"
r(){ printf '{"session_id":"s","hook_event_name":"SessionStart","source":"%s","cwd":"%s"}' "$1" "$d" | CLAUDE_PROJECT_DIR=$d bash hooks/scripts/session-start.sh > "$d/o"; echo "rc=$?"; }
