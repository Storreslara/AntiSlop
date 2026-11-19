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

[ "$failures" -gt 0 ] && exit 1
exit 0
