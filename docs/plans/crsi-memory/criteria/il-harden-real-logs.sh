#!/usr/bin/env bash
# il-harden: `gates` caught counts against a snapshot of this clone's own audit logs (read-only).
# A gate is counted only by lines whose second field is `denied` or `grant-denied` and whose third is
# exactly `hook=<gate basename without .sh>`, the format its writer's printf uses. A substring count of
# the gate name also hits `defer:` and `subject=` text, so it differs on a real log.
# Prints `real-logs: ok` and exits 0, or names each mismatch and exits 1; exits 2 with no log to read.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
P="$(mktemp -d)"; trap 'rm -rf "$P"' EXIT
mkdir -p "$P/.claude"
for l in review-audit.log microworld-audit.log; do [ -f "$R/.claude/$l" ] && cp "$R/.claude/$l" "$P/.claude/"; done
[ -s "$P/.claude/review-audit.log" ] || { echo "real-logs: no review-audit.log in this clone"; exit 2; }
J="$(node "$R/bin/improvement-ledger.js" gates --json --project "$P" 2>/dev/null)" || { echo "real-logs: gates failed"; exit 1; }
bad=0
while read -r g src; do
  n=$(grep -cE "^[^ ]+ (denied|grant-denied) hook=${g%.sh}( |\$)" "$P/.claude/$src" 2>/dev/null)
  c=$(jq --arg g "$g" '.[] | select(.gate == $g) | .caught' <<<"$J")
  [ "$c" = "${n:-0}" ] || { echo "mismatch $g caught=$c real=${n:-0}"; bad=1; }
done < <(jq -r '.[] | select(.log_source != null) | "\(.gate) \(.log_source)"' <<<"$J")
for g in task-gate.sh microworld-rerun.sh; do
  c=$(jq --arg g "$g" '.[] | select(.gate == $g) | .caught' <<<"$J")
  [ "$c" = null ] || { echo "$g caught=$c, want null (its log lines never name it)"; bad=1; }
done
[ "$(jq '[.[] | select(.caught != null and .caught > 0)] | length' <<<"$J")" -ge 1 ] || { echo "no gate counted a real line"; bad=1; }
[ "$bad" = 0 ] && echo "real-logs: ok"
exit "$bad"
