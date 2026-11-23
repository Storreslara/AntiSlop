# Sourced by mod-suite-v2 criteria (run from the repo root). Builds a temp git
# project $d whose plan dir has a long name (worst-case width) and 12 contracts
# u1..u12; one non-docs commit names u1..u10, so the spec bar reads 10/12.
# h <session> '<prompt>' runs the active-spec hook; t <session> <pct> [<cfg>]
# prints the status line for "Opus 4.7 (1M context)" at <pct>% of a 1M window,
# writing <cfg> (JSON) to .claude/persona-config.json first when given.
# w reads stdin and prints its visible width (ANSI stripped, UTF-8 chars).
d=$(mktemp -d)
g(){ git -C "$d" -c user.name=t -c user.email=t@t "$@" >/dev/null 2>&1; }
g init; P=$d/docs/plans/2026-11-23-a-very-long-plan-slug/contracts; mkdir -p "$d/.claude" "$P"
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do echo "u$i" > "$P/u$i.md"; done
g add -A; g commit -m 'docs(p): contracts'
echo x > "$d/s"; g add -A; g commit -m 'feat: a (u1) (u2) (u3) (u4) (u5) (u6) (u7) (u8) (u9) (u10)'
h(){ printf '{"session_id":"%s","hook_event_name":"PreToolUse","tool_name":"Agent","cwd":"%s","tool_input":{"prompt":"%s"}}' "$1" "$d" "$2" | CLAUDE_PROJECT_DIR=$d bash hooks/scripts/active-spec.sh; }
t(){ if [ -n "${3:-}" ]; then printf '%s\n' "$3" > "$d/.claude/persona-config.json"; else rm -f "$d/.claude/persona-config.json"; fi
  printf '{"model":{"id":"claude-opus-4-7","display_name":"Opus 4.7 (1M context)"},"session_id":"%s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":1000000,"used_percentage":%s}}' "$1" "$d" "$2" | bash "${STATUSLINE:-bin/statusline.sh}"; }
w(){ sed 's/\x1b\[[0-9;]*m//g' | LC_ALL=C.UTF-8 awk '{ if (length($0) > m) m = length($0) } END { print m + 0 }'; }
