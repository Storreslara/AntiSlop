#!/usr/bin/env bash
# cf-ledger: under one mutation of advisory (a PASS with no classes exits 2), exactly (ilp-1) must fail.
# Runs a scratch copy of bin/, hooks/, agents/ and the suite, so the tree is never edited.
# Prints the failing (ilp-n) ids on one line and exits 0; exits 3 when the mutation cannot be applied.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
S="$(mktemp -d)"; trap 'rm -rf "$S"' EXIT
mkdir -p "$S/tests"
cp -r "$R/bin" "$R/hooks" "$R/agents" "$S/"
cp "$R/tests/improvement-ledger.test.sh" "$S/tests/"
f="$S/bin/improvement-ledger.js"
grep -qF "if (verdict === 'FAIL' && none)" "$f" || { echo "mutation target missing"; exit 3; }
sed -i "s/if (verdict === 'FAIL' \&\& none)/if (none)/" "$f"
grep -qF "if (none)" "$f" || { echo "mutation not applied"; exit 3; }
bash "$S/tests/improvement-ledger.test.sh" 2>&1 | grep -oE '^FAIL +\(ilp-[1-4]\)' | sed 's/^FAIL *//' | paste -sd' ' -
exit 0
