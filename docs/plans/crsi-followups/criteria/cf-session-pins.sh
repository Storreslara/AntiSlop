#!/usr/bin/env bash
# cf-session: every test that names session-start, except tests/validate.sh (the unit's long gate) and
# tests/improvement-ledger.test.sh (its own criteria). Prints each failing test, one per line, and exits 1;
# prints nothing and exits 0 when all pass.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
cd "$R" || exit 2
bad=0
run() { "$@" >/dev/null 2>&1 || { echo "FAIL $*"; bad=1; }; }
for t in $(grep -lE 'session-start' tests/*.sh tests/*.js | grep -vE '^tests/(validate|improvement-ledger)\.test\.sh$|^tests/validate\.sh$'); do
  case "$t" in
    tests/harness-config-drift.test.sh) run bash "$t"; run bash "$t" --session-start ;;
    *.sh) run bash "$t" ;;
    *.js) run node "$t" ;;
  esac
done
exit "$bad"
