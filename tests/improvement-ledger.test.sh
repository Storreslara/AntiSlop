#!/usr/bin/env bash
# improvement-ledger: init, validate and open-problem (il-ledger).
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IL="$ROOT/bin/improvement-ledger.js"
failures=0
ok()  { echo "OK   $*"; }
bad() { echo "FAIL $*"; failures=$((failures + 1)); }

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
L=.claude/improvement-ledger/ledger.json

node "$IL" init >/dev/null 2>&1
if [ "$(jq -c . "$L" 2>/dev/null)" = '{"next_id":1,"aliases":{},"problems":[]}' ] && node "$IL" validate "$L" >/dev/null 2>&1; then
  ok "(il-1) init creates an empty valid ledger"
else bad "(il-1) init creates an empty valid ledger"; fi

echo '{"next_id":2,"aliases":{},"problems":[{"id":1,"name":"p","attempts":[{"change":"c"}]}]}' > bad-attempt.json
out="$(node "$IL" validate bad-attempt.json 2>&1)"; rc=$?
if [ "$rc" = 1 ] && grep -q predicted <<<"$out"; then ok "(il-2) validate rejects an attempt missing predicted"
else bad "(il-2) validate rejects an attempt missing predicted"; fi

node "$IL" open-problem "stale rubric" >/dev/null 2>&1
node "$IL" open-problem "stale rubric" >/dev/null 2>&1
if [ "$(jq '.problems | length' "$L")" = 1 ] && [ "$(jq -r '.aliases["stale rubric"]' "$L")" = 1 ] && [ "$(jq .next_id "$L")" = 2 ]; then
  ok "(il-3) open-problem merges an identical name and keeps an alias"
else bad "(il-3) open-problem merges an identical name and keeps an alias"; fi

long="$(printf 'x%.0s' $(seq 1 201))"
echo "{\"next_id\":2,\"aliases\":{},\"problems\":[{\"id\":1,\"name\":\"$long\",\"attempts\":[{\"predicted\":\"p\"}]}]}" > long.json
out="$(node "$IL" validate long.json 2>&1)"; rc=$?
if [ "$rc" = 1 ] && grep -q 200 <<<"$out"; then ok "(il-4) validate rejects a string field over 200 bytes"
else bad "(il-4) validate rejects a string field over 200 bytes"; fi

FX="$T/fx"; mkdir -p "$FX/.claude/reviewed"
printf 'PASS u1 2026-01-10T00:00:00Z commit: abc\n' > "$FX/.claude/reviewed/u1.pass"
printf 'PASS u2 2026-01-10T00:00:00Z commit: abc\n' > "$FX/.claude/reviewed/u2.pass"
printf 'FAIL u2 2026-01-09T00:00:00Z\n' > "$FX/.claude/reviewed/u2.fail.overturned"
for ts in 2026-01-05T00:00:00Z 2026-01-06T00:00:00Z; do
  printf 'FAIL u3 %s\ntier: sonnet\n- SECRET-DEFECT-TEXT\nrefutation: confirmed=1 refuted=1 uncertain=0\n' "$ts"
done > "$FX/.claude/reviewed/u3.fail"
printf '{"pluginVersion":"9.9.9","reviewGating":{"mode":"off"}}\n' > "$FX/.claude/persona-config.json"
gc() { GIT_COMMITTER_DATE="$1" git -C "$FX" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "$2"; }
git -C "$FX" init -q
gc 2026-01-09T00:00:00Z "fix(u1): early"
gc 2026-01-11T00:00:00Z "fix(u1): late"
(cd "$FX" && node "$IL" collect >/dev/null 2>&1)
S="$FX/.claude/improvement-ledger/signals.jsonl"
if [ "$(jq -c '.totals' "$S" 2>/dev/null)" = '{"units":3,"pass":2,"fail_blocks":2,"cap_hit":1,"overturned":1,"escaped_defects":1}' ] \
  && [ "$(jq -r '"\(.plugin_version) \(.gating_mode)"' "$S")" = "9.9.9 off" ] \
  && [ "$(jq -c '.units[] | select(.id=="u3") | [.fail_blocks,.tier,.refutation]' "$S")" = '[2,"sonnet",{"confirmed":2,"refuted":2,"uncertain":0}]' ]; then
  ok "(il-5) collect appends a signals line with fixture totals"
else bad "(il-5) collect appends a signals line with fixture totals"; fi

if [ "$(jq '.totals.escaped_defects' "$S" 2>/dev/null)" = 1 ] && [ "$(jq '[.units[] | select(.id=="u1")][0].fail_blocks' "$S" 2>/dev/null)" = 0 ]; then
  ok "(il-6) escaped_defects counts only fix commits after the PASS"
else bad "(il-6) escaped_defects counts only fix commits after the PASS"; fi

if [ "$(wc -l < "$S")" = 1 ] && ! grep -rq SECRET-DEFECT-TEXT "$FX/.claude/improvement-ledger"; then
  ok "(il-7) signals hold no block text"
else bad "(il-7) signals hold no block text"; fi

[ "$failures" -gt 0 ] && exit 1
exit 0
