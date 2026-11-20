#!/usr/bin/env bash
# cf-overwrite: every test that names cli.js, except tests/validate.sh (the unit's long gate).
# escalation-retired runs in all three modes (it exits 2 with no mode). Prints each failing run,
# one per line, and exits 1; prints nothing and exits 0 when all pass.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
cd "$R" || exit 2
bad=0
run() { "$@" >/dev/null 2>&1 || { echo "FAIL $*"; bad=1; }; }
for t in $(grep -lE 'cli\.js' tests/*.sh tests/*.js | grep -v '^tests/validate\.sh$'); do
  case "$t" in
    tests/escalation-retired.test.sh) for m in prose code-hdg code-bin; do run bash "$t" "$m"; done ;;
    *.sh) run bash "$t" ;;
    *.js) run node "$t" ;;
  esac
done
exit "$bad"
