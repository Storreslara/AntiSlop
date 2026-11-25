#!/usr/bin/env bash
# hl-spec-waves: the Plan waves bullet's five wave-friendly sentences are in both spec-master copies.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
failures=0
S1='Default to wave-friendly units: give each unit files no other unit in its wave lists; every release file (any `CHANGELOG.md`, any `.claude-plugin/plugin.json`, `package.json`) and every file two units would both edit goes to the join unit after the wave.'
S2='On a `write-overlap`, `test-read` or `release-file` fail, move the shared file to one unit or to the join unit, or split the unit, then re-run the proof.'
S3='Name an order dependency only when one unit reads what another writes.'
S4='Size units to the small lane where the work allows: 4 files or fewer, no sensitive path, no unmeasurable entry and no `.fail` record.'
S5='on fail or unmeasurable, split it, never force it'
i=0
for s in "$S1" "$S2" "$S3" "$S4" "$S5"; do
  i=$((i + 1)); miss=""
  for f in agents/spec-master.md .claude/agents/spec-master.md; do
    tr -s ' \n' ' ' < "$ROOT/$f" | grep -qF -- "$s" || miss="$miss $f"
  done
  if [ -z "$miss" ]; then echo "OK   (hl-s$i)"; else echo "FAIL (hl-s$i) missing in:$miss"; failures=$((failures + 1)); fi
done
[ "$failures" -eq 0 ]
