#!/usr/bin/env bash
# il-advpass: every test that reads agents/reviewer.md or its .claude/ copy, except tests/validate.sh
# (which runs all of these and is the unit's own long gate). Prints the failing test names, one per
# line, and exits 1; prints nothing and exits 0 when all pass.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
cd "$R" || exit 2
bad=0
run() { "$@" >/dev/null 2>&1 || { echo "FAIL $*"; bad=1; }; }
for t in $(grep -lE 'reviewer\.md' tests/*.sh tests/*.js | grep -v '^tests/validate\.sh$'); do
  case "$t" in
    tests/escalation-retired.test.sh) for m in prose code-hdg code-bin; do run bash "$t" "$m"; done ;;
    *.sh) run bash "$t" ;;
    *.js) run node "$t" ;;
  esac
done
run bash tests/review-gating-off.test.sh
run bash tests/harness-integrity-gate.test.sh
exit "$bad"
