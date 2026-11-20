#!/usr/bin/env bash
# sp-stamp: the writer-dispatch stamp is per unit; a writer's stop is tripped by its own unit's markers.
set -euo pipefail
cd "$(dirname "$0")/.."
failures=0

tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
stop=hooks/scripts/stop-gate.sh
hyg=hooks/scripts/dispatch-hygiene.sh

ok()  { echo "OK   $1"; }
bad() { echo "FAIL $1"; failures=1; }

project() {
  local dir="$tmproot/$1"
  mkdir -p "$dir/.claude/reviewed"
  printf '{"gatedAgents":["lead-programmer"],"reviewGating":{"mode":"enforce"}}\n' > "$dir/.claude/persona-config.json"
  echo "$dir"
}

phash() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }

# hyg_run <dir> <prompt>: dispatches a lead-programmer; prints the hook's exit code
hyg_run() {
  local payload rc=0
  payload="$(jq -nc --arg p "$2" '{hook_event_name:"PreToolUse",tool_name:"Agent",tool_use_id:"toolu_H1",tool_input:{subagent_type:"lead-programmer",prompt:$p}}')"
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$1" bash "$hyg" >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

contract() {
  printf '%s\n\n## Objective\nDo it.\n\n## Affected files\n- `a.sh`\n\n## Do NOT touch\n- `b.sh`\n\n## Acceptance criteria\n1. run: `true`\n   exit: 0\n' "$1"
}

# stop_rc <dir> <unit>: stops writer w1 whose lane record names <unit>; prints the hook's exit code
stop_rc() {
  local wp tr payload rc=0
  wp=$'Unit: '"$2"$'\n\nBuild it.'
  tr="$1/tr.jsonl"
  jq -nc --arg p "$wp" '{type:"user",message:{content:$p}}' > "$tr"
  printf '{"toolUseId":"toolu_W1"}\n' > "$1/tr.meta.json"
  printf '2026-01-01T00:00:00Z tool_use_id=toolu_W1 prompt=%s unit=%s lane=full\n' "$(phash "$wp")" "$2" > "$1/.claude/reviewed/dispatch-lane.log"
  payload="$(jq -nc --arg tr "$tr" '{hook_event_name:"SubagentStop",agent_type:"lead-programmer",agent_id:"w1",session_id:"s1",agent_transcript_path:$tr}')"
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$1" bash "$stop" >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

# (ss-1) an allowed gated Unit: dispatch touches the unit stamp and the global one; refused, neither
d="$(project ss1)"
r1="$(hyg_run "$d" "$(contract 'Unit: u1')")"
r="$d/.claude/reviewed"
a=""; [ -e "$r/.writer-dispatch-stamp.u1" ] && [ -e "$r/.writer-dispatch-stamp" ] && a=both
rm -f "$r"/.writer-dispatch-stamp*
r2="$(hyg_run "$d" 'Unit: u1

no contract fields here')"
b=""; [ -e "$r/.writer-dispatch-stamp.u1" ] || [ -e "$r/.writer-dispatch-stamp" ] && b=some
jq '.dispatchHygiene={requireContract:false}' "$d/.claude/persona-config.json" > "$d/pc" && mv "$d/pc" "$d/.claude/persona-config.json"
r3="$(hyg_run "$d" 'Plain objective, no unit line')"
c=""; [ -e "$r/.writer-dispatch-stamp" ] && [ ! -e "$r/.writer-dispatch-stamp.u1" ] && c=global
if [ "$r1" = 0 ] && [ "$a" = both ] && [ "$r2" = 2 ] && [ -z "$b" ] && [ "$r3" = 0 ] && [ "$c" = global ]; then
  ok "(ss-1) allowed Unit: dispatch touches both stamps; refused neither; no Unit: only global"
else bad "(ss-1) r1=$r1 a=$a r2=$r2 b=$b r3=$r3 c=$c"; fi

# stamped <dir> <unit> <marker>: stamps <unit>, then writes <marker> a second later
stamped() {
  local r="$1/.claude/reviewed"
  touch -d '2026-01-01 00:00:00' "$r/.writer-dispatch-stamp" ${2:+"$r/.writer-dispatch-stamp.$2"}
  touch -d '2026-01-01 00:00:10' "$r/$3"
}

# (ss-2) writer u2 with its stamp: u1.pass does not trip
d="$(project ss2)"; touch -d '2026-01-01 00:00:00' "$d/.claude/reviewed/.writer-dispatch-stamp.u2"
stamped "$d" u2 u1.pass
rc="$(stop_rc "$d" u2)"
if [ "$rc" = 0 ]; then ok "(ss-2) another unit's newer marker does not trip a stamped writer"
else bad "(ss-2) rc=$rc"; fi

# (ss-3) writer u2 with its stamp: u2.fail trips
d="$(project ss3)"
stamped "$d" u2 u2.fail
rc="$(stop_rc "$d" u2)"
if [ "$rc" = 2 ]; then ok "(ss-3) its own unit's newer marker trips"
else bad "(ss-3) rc=$rc"; fi

# (ss-4) writer u2, no unit stamp: u1.pass trips (global check)
d="$(project ss4)"
stamped "$d" "" u1.pass
rc="$(stop_rc "$d" u2)"
if [ "$rc" = 2 ]; then ok "(ss-4) no unit stamp falls back to the global check"
else bad "(ss-4) rc=$rc"; fi

if [ "$failures" -gt 0 ]; then exit 1; fi
