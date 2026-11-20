#!/usr/bin/env bash
# cf-precheck: (1) every test that names the precheck, except tests/validate.sh (the unit's long gate);
# (2) every criterion of the crsi-memory, crsi-followups and swarm-parallel contracts, split by the
# working tree's own crit_items, has 5 fields, a numeric exit and a long flag of 0 or 1.
# Prints each failure, one per line, and exits 1; prints `pins: ok` and exits 0 when all pass.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
cd "$R" || exit 2
bad=0
run() { "$@" >/dev/null 2>&1 || { echo "FAIL $*"; bad=1; }; }
for t in $(grep -lE 'precheck' tests/*.sh tests/*.js | grep -v '^tests/validate\.sh$'); do
  case "$t" in *.sh) run bash "$t" ;; *.js) run node "$t" ;; esac
done
fn="$(sed -n '/^crit_items() {/,/^}/p' bin/review-precheck.sh)"
[ -n "$fn" ] || { echo "FAIL crit_items not found"; exit 1; }
. hooks/scripts/lib/sensitive-paths.sh; . hooks/scripts/lib/unit-scope.sh
eval "$fn"
for c in docs/plans/crsi-memory/contracts/*.md docs/plans/crsi-followups/contracts/*.md docs/plans/swarm-parallel/contracts/*.md; do
  [ -f "$c" ] || continue
  crit_items "$c" | awk -F'[\t\037]' -v c="$c" 'NF != 5 || $3 !~ /^[0-9]+$/ || ($5 != 0 && $5 != 1) { print "FAIL parse " c " criterion " $1 " (fields=" NF ")"; b=1 } END { exit b }' || bad=1
done
[ "$bad" = 0 ] && echo "pins: ok"
exit "$bad"
