#!/usr/bin/env bash
cd "$(dirname "$0")/../.." || exit 1
. docs/plans/context-guard/consume-fixture.sh
f=0
for o in cg-first as-first; do for c in armed-only typed-only typed-newer typed-older old-consumed; do
  scen $c; both $o; n=$(loads)
  [ "$n" = 1 ] || { echo "FAIL $c $o: $n loads"; f=1; }
done; done
scen typed-newer; both as-first
[ "$(wc -c < "$ST/armed")" = 0 ] && [ "$(ls "$ST/superseded" | wc -l)" = 2 ] || { echo "FAIL superseded"; f=1; }
exit $f
