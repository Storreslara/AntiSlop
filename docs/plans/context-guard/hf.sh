# Sourced by cg-consume-harden criteria as hf.sh (run from the repo root). Adds to
# consume-fixture.sh: $OA and $O, files OUTSIDE the store holding "g1" and OUT-9 JSON;
# $MDF, a PATH shim dir whose mv fails only for a handoff-*.md source (any
# other mv runs /bin/mv); notice prints the systemMessage lines in $P/out.
. docs/plans/context-guard/consume-fixture.sh
OA=$(mktemp); echo g1 > "$OA"; O=$(mktemp); echo '{"x":"OUT-9"}' > "$O"
MDF=$(mktemp -d); printf '#!/bin/sh\ncase "$*" in *handoff-*.md*) exit 1;; esac\nexec /bin/mv "$@"\n' > "$MDF/mv"; chmod +x "$MDF/mv"
notice(){ jq -r '.systemMessage // empty' "$P/out" 2>/dev/null; }
