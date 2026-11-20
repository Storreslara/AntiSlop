#!/usr/bin/env bash
# cc-precheck: run tests/review-precheck.test.sh against a scratch copy of the precheck whose fields are
# joined and split on tabs again (the pre-cf-precheck parser), and print the failing (cpd-n) ids on one
# line. The tree is never edited. Exits 3 when the mutation cannot be applied.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
S="$(mktemp -d)"; trap 'rm -rf "$S"' EXIT
mkdir -p "$S/tests" "$S/.claude/agents"
cp -r "$R/bin" "$R/hooks" "$R/agents" "$R/templates" "$S/"
cp "$R/.claude/agents/reviewer.md" "$R/.claude/agents/orchestrator.md" "$S/.claude/agents/"
cp "$R/.claude/persona-protocol.md" "$S/.claude/"
cp "$R/tests/review-precheck.test.sh" "$S/tests/"
f="$S/bin/review-precheck.sh"
[ "$(grep -c '037' "$f")" -ge 4 ] || { echo "mutation target missing"; exit 3; }
sed -i -e 's/%s\\037%s\\037%s\\037%s\\037%s/%s\\t%s\\t%s\\t%s\\t%s/' \
  -e "s/awk -F'\\\\037'/awk -F'\\\\t'/" -e "s/IFS=\\\$'\\\\037' read -r n cmd/IFS=\$'\\\\t' read -r n cmd/" "$f"
[ "$(grep -cE "IFS=\\\$'\\\\t' read -r n cmd|awk -F'\\\\t' -v n|%s\\\\t%s\\\\t%s" "$f")" = 4 ] || { echo "mutation not applied"; exit 3; }
bash "$S/tests/review-precheck.test.sh" 2>&1 | grep -oE '^FAIL +\(cpd-[1-9]\)' | sed 's/^FAIL *//' | sort -u | paste -sd' ' -
exit 0
