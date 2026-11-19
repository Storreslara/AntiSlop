#!/usr/bin/env bash
# il-ledger AC1: scripts/unit-outcomes.js output is unchanged by the il-ledger refactor.
# Usage: bash docs/plans/crsi-memory/criteria/il-ledger-parity.sh <baseline-commit>
# Runs the <baseline> copy (from git archive) and the working-tree copy against the SAME repo,
# markers, empty transcripts dir and a failing gh stub, then cmp. Prints `parity: <n> lines` on success.
set -uo pipefail
base="${1:?usage: il-ledger-parity.sh <baseline-commit>}"
R="$(git rev-parse --show-toplevel)" || exit 2
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/old" "$T/tx"
git -C "$R" archive "$base" scripts bin | tar -x -C "$T/old" || { echo "parity: cannot archive $base"; exit 2; }
args=(--repo="$R" --markers="$R/.claude/reviewed" --transcripts="$T/tx" --until=2026-10-06T00:00:00Z)
GH_BIN=false node "$T/old/scripts/unit-outcomes.js" "${args[@]}" > "$T/a" 2>/dev/null; ra=$?
GH_BIN=false node "$R/scripts/unit-outcomes.js" "${args[@]}" > "$T/b" 2>/dev/null; rb=$?
[ "$ra" = 0 ] && [ "$rb" = 0 ] || { echo "parity: exit codes baseline=$ra head=$rb"; exit 1; }
n="$(wc -l < "$T/a" | tr -d ' ')"
[ "$n" -gt 0 ] || { echo "parity: baseline produced no rows (vacuous)"; exit 1; }
cmp -s "$T/a" "$T/b" || { echo "parity: outputs differ"; diff "$T/a" "$T/b" | head -5; exit 1; }
echo "parity: $n lines"
