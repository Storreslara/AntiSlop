#!/usr/bin/env bash
# sp-flags: the pending-review flag names its unit; a reviewer's stop clears only that unit's flags.
set -euo pipefail
cd "$(dirname "$0")/.."
failures=0

tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
stop=hooks/scripts/stop-gate.sh
route=hooks/scripts/reviewer-route-gate.sh

ok()  { echo "OK   $1"; }
bad() { echo "FAIL $1"; failures=1; }

project() {
  local dir="$tmproot/$1"
  mkdir -p "$dir/.claude/reviewed"
  printf '{"gatedAgents":["lead-programmer"],"reviewGating":{"mode":"enforce"}}\n' > "$dir/.claude/persona-config.json"
  echo "$dir"
}

phash() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }

# transcript <dir> <tool_use_id> <prompt> -> prints the transcript path
transcript() {
  local tr="$1/tr-$2.jsonl"
  jq -nc --arg p "$3" '{type:"user",message:{content:$p}}' > "$tr"
  printf '{"toolUseId":"%s"}\n' "$2" > "${tr%.jsonl}.meta.json"
  echo "$tr"
}

# stop_run <dir> <agent_type> <agent_id> <transcript or empty>
stop_run() {
  local payload
  payload="$(jq -nc --arg t "$2" --arg i "$3" --arg tr "$4" \
    '{hook_event_name:"SubagentStop",agent_type:$t,agent_id:$i,session_id:"s1"} + (if $tr == "" then {} else {agent_transcript_path:$tr} end)')"
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$1" bash "$stop" >/dev/null 2>&1 || true
}

# route_run <dir> <caller agent_type> <prompt> <tool_use_id>
route_run() {
  local payload
  payload="$(jq -nc --arg a "$2" --arg p "$3" --arg u "$4" \
    '{hook_event_name:"PreToolUse",tool_name:"Agent",agent_type:$a,tool_use_id:$u,tool_input:{subagent_type:"reviewer",prompt:$p}}')"
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$1" bash "$route" >/dev/null 2>&1 || true
}

flags() { ls -A "$1/.claude" | { grep '^\.pending-review\.' || true; } | sed 's/^\.pending-review\.//' | sort | tr '\n' ' '; }

# (sw-1) a lane record names the flag's unit; no record leaves the plain line
d="$(project sw1)"
wp=$'Unit: u1\n\nBuild it.'
tr="$(transcript "$d" toolu_W1 "$wp")"
printf '2026-01-01T00:00:00Z tool_use_id=toolu_W1 prompt=%s unit=u1 lane=full\n' "$(phash "$wp")" > "$d/.claude/reviewed/dispatch-lane.log"
stop_run "$d" lead-programmer w1 "$tr"
stop_run "$d" lead-programmer w2 ""
l1="$(head -n 1 "$d/.claude/.pending-review.w1" 2>/dev/null || true)"
l2="$(head -n 1 "$d/.claude/.pending-review.w2" 2>/dev/null || true)"
if [[ $l1 =~ ^[0-9TZ:-]+\ agent=w1\ unit=u1$ ]] && [[ $l2 =~ ^[0-9TZ:-]+\ agent=w2$ ]]; then ok "(sw-1) flag ends unit=u1; a miss writes none"
else bad "(sw-1) w1='$l1' w2='$l2'"; fi

# (sw-2) a Unit: reviewer dispatch logs one line; none when refused or Unit:-less
d="$(project sw2)"
log="$d/.claude/reviewed/review-dispatch.log"
route_run "$d" "" $'Unit: u1\n\nReview.' toolu_R1
n1="$(grep -c "tool_use_id=toolu_R1 prompt=[0-9a-f]\{64\} unit=u1$" "$log" 2>/dev/null || true)"
route_run "$d" lead-programmer $'Unit: u2\n\nReview.' toolu_R2
route_run "$d" "" $'Review without a unit line.' toolu_R3
total="$(wc -l < "$log")"
if [ "$n1" = 1 ] && [ "$total" = 1 ]; then ok "(sw-2) one dispatch line, none refused or Unit:-less"
else bad "(sw-2) n1=$n1 total=$total"; fi

# reviewer_stop <dir> <unit or empty>: logs a dispatch for the unit, stops a reviewer from it
reviewer_stop() {
  local rtr rp="Unit: $2"$'\n\nReview.'
  rtr="$(transcript "$1" toolu_RV "$rp")"
  [ -z "$2" ] || printf '2026-01-01T00:00:00Z tool_use_id=toolu_RV prompt=%s unit=%s\n' "$(phash "$rp")" "$2" > "$1/.claude/reviewed/review-dispatch.log"
  stop_run "$1" reviewer rv1 "$rtr"
}

# (sw-3) u1's reviewer stop deletes u1's flag and a unit-less one, keeps u10's
d="$(project sw3)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
printf 'x agent=b\n' > "$d/.claude/.pending-review.b"
printf 'x agent=c unit=u10\n' > "$d/.claude/.pending-review.c"
reviewer_stop "$d" u1
if [ "$(flags "$d")" = "c " ]; then ok "(sw-3) reviewer stop clears its unit and unit-less flags, keeps u10"
else bad "(sw-3) left: $(flags "$d")"; fi

# (sw-4) an unresolved reviewer unit clears every flag
d="$(project sw4)"
printf 'x agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
printf 'x agent=c unit=u10\n' > "$d/.claude/.pending-review.c"
reviewer_stop "$d" ""
if [ -z "$(flags "$d")" ]; then ok "(sw-4) unresolved reviewer stop clears every flag"
else bad "(sw-4) left: $(flags "$d")"; fi

# (sw-5) unit=u1 under review-dispatched: kept by u2's reviewer, deleted by u1's
d="$(project sw5)"
printf 'review-dispatched: 2026-01-01T00:00:00Z\nx agent=a unit=u1\n' > "$d/.claude/.pending-review.a"
reviewer_stop "$d" u2
kept="$(flags "$d")"
reviewer_stop "$d" u1
if [ "$kept" = "a " ] && [ -z "$(flags "$d")" ]; then ok "(sw-5) line-2 unit kept by u2's reviewer, deleted by u1's"
else bad "(sw-5) after u2: '$kept', after u1: '$(flags "$d")'"; fi

if [ "$failures" -gt 0 ]; then exit 1; fi
