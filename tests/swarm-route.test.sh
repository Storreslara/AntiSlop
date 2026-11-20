#!/usr/bin/env bash
# sp-route: the route gate blocks and marks only the dispatch's own unit's flags.
set -euo pipefail
cd "$(dirname "$0")/.."
failures=0

tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
route="$PWD/hooks/scripts/reviewer-route-gate.sh"

ok()  { echo "OK   $1"; }
bad() { echo "FAIL $1"; failures=1; }

project() {
  local dir="$tmproot/$1"
  mkdir -p "$dir/.claude/reviewed"
  printf '{"gatedAgents":["lead-programmer"],"reviewGating":{"mode":"enforce"}}\n' > "$dir/.claude/persona-config.json"
  echo "$dir"
}

# route_rc <dir> <subagent_type> <prompt> -> prints the gate's exit code
route_rc() {
  local payload rc=0
  payload="$(jq -nc --arg s "$2" --arg p "$3" \
    '{hook_event_name:"PreToolUse",tool_name:"Agent",agent_type:"",tool_input:{subagent_type:$s,prompt:$p}}')"
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$1" bash "$route" >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

# marked <dir> -> names of flags whose first line is review-dispatched
marked() {
  local f
  for f in "$1"/.claude/.pending-review.*; do
    [ -f "$f" ] || continue
    case "$(head -n 1 "$f")" in "review-dispatched: "*) printf '%s ' "${f##*.pending-review.}" ;; esac
  done
}

# (sr-1) a unit=u1 flag blocks a gated Unit: u1 dispatch
d="$(project sr1)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
rc="$(route_rc "$d" lead-programmer $'Unit: u1\n\nBuild.')"
if [ "$rc" = 2 ]; then ok "(sr-1) same-unit flag blocks the gated dispatch"
else bad "(sr-1) rc=$rc"; fi

# (sr-2) a unit=u10 flag does not block Unit: u1
d="$(project sr2)"
printf 'x agent=a unit=u10\n' > "$d/.claude/.pending-review.a"
rc="$(route_rc "$d" lead-programmer $'Unit: u1\n\nBuild.')"
if [ "$rc" = 0 ]; then ok "(sr-2) other unit's flag (u10) does not block u1"
else bad "(sr-2) rc=$rc"; fi

# (sr-3) a unit-less flag blocks Unit: u2; a Unit:-less dispatch is blocked by a unit=u1 flag
d="$(project sr3)"
printf 'x agent=a\n' > "$d/.claude/.pending-review.a"
rc1="$(route_rc "$d" lead-programmer $'Unit: u2\n\nBuild.')"
d="$(project sr3b)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
rc2="$(route_rc "$d" lead-programmer 'Build without a unit line.')"
if [ "$rc1" = 2 ] && [ "$rc2" = 2 ]; then ok "(sr-3) unit-less flag blocks u2; Unit:-less dispatch blocked by a unit flag"
else bad "(sr-3) rc1=$rc1 rc2=$rc2"; fi

# (sr-4) reviewer Unit: u1 marks u1's and unit-less flags, not u2's; no Unit: marks all
d="$(project sr4)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
printf 'x agent=b\n' > "$d/.claude/.pending-review.b"
printf 'x agent=c unit=u2\n' > "$d/.claude/.pending-review.c"
route_rc "$d" reviewer $'Unit: u1\n\nReview.' >/dev/null
m1="$(marked "$d")"
d="$(project sr4b)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
printf 'x agent=c unit=u2\n' > "$d/.claude/.pending-review.c"
route_rc "$d" reviewer 'Review without a unit line.' >/dev/null
m2="$(marked "$d")"
if [ "$m1" = "a b " ] && [ "$m2" = "a c " ]; then ok "(sr-4) reviewer marks its unit's and unit-less flags; none named marks all"
else bad "(sr-4) m1='$m1' m2='$m2'"; fi

# (sr-5) unit=u1 under defer: still blocks Unit: u1, not Unit: u2
d="$(project sr5)"
printf 'defer: waiting\nx agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
rc1="$(route_rc "$d" lead-programmer $'Unit: u1\n\nBuild.')"
rc2="$(route_rc "$d" lead-programmer $'Unit: u2\n\nBuild.')"
if [ "$rc1" = 2 ] && [ "$rc2" = 0 ]; then ok "(sr-5) deferred unit=u1 flag blocks u1, not u2"
else bad "(sr-5) rc1=$rc1 rc2=$rc2"; fi

if [ "$failures" -gt 0 ]; then exit 1; fi
