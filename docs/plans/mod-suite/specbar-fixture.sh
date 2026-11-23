# Sourced by ms-specbar criteria (run from the repo root). Builds a temp git
# project $d with plan p: contracts u1 u2 u3 u2-fix1; commits naming u1 in a
# subject, u3 in a body, u20 (boundary trap) and u2 only in a docs/plans-only
# commit. Expected N/M = 2/3. Defines h (hook) and s (statusline).
d=$(mktemp -d)
g(){ git -C "$d" -c user.name=t -c user.email=t@t "$@" >/dev/null 2>&1; }
g init; P=$d/docs/plans/p/contracts; mkdir -p "$d/.claude" "$P"
for u in u1 u2 u3 u2-fix1; do echo "$u" > "$P/$u.md"; done
g add -A; g commit -m 'docs(p): contracts (u1) (u2) (u3)'
c(){ echo "$RANDOM" >> "$d/$1"; g add -A; g commit -m "$2" -m "${3:-.}"; }
c s 'feat: a (u1)'; c s 'feat: b' 'does u3'; c s 'feat: c (u20)'
c docs/plans/p/n 'docs(p): u2 fix contract (u2)'
h(){ printf '{"session_id":"%s","hook_event_name":"PreToolUse","tool_name":"Agent","cwd":"%s","tool_input":{"prompt":"%s"}}' "$1" "$d" "$2" | CLAUDE_PROJECT_DIR=$d bash hooks/scripts/active-spec.sh; }
s(){ printf '{"model":{"id":"claude-opus-5-5","display_name":"M"},"session_id":"%s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":1000000,"used_percentage":10}}' "$1" "$d" | bash "${STATUSLINE:-bin/statusline.sh}"; }
