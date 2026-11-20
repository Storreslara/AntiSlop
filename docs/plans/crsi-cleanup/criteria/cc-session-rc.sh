#!/usr/bin/env bash
# cc-session: run the ledger suite against a scratch copy of the session-start hook that exits 3
# on one run kind, and print the failing (cfs-n) ids on one line. The tree is never edited.
#   run1: exit 3 when the hook adds the ledger prompt (first run after a version change)
#   run2: exit 3 when the version was already seen (no prompt)
# Exits 3 when the mutation cannot be applied, 2 on bad input.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
case "${1:-}" in
  run1) m='[ -n "${il_seen:-}" ] \&\& [ "${il_seen:-}" != "${il_version:-}" ] \&\& exit 3; exit 0' ;;
  run2) m='[ -n "${il_seen:-}" ] \&\& [ "${il_seen:-}" = "${il_version:-}" ] \&\& exit 3; exit 0' ;;
  *) echo "usage: cc-session-rc.sh run1|run2" >&2; exit 2 ;;
esac
S="$(mktemp -d)"; trap 'rm -rf "$S"' EXIT
mkdir -p "$S/tests"
cp -r "$R/bin" "$R/hooks" "$R/agents" "$S/"
cp "$R/tests/improvement-ledger.test.sh" "$S/tests/"
h="$S/hooks/scripts/session-start.sh"
[ "$(tail -n 1 "$h")" = "exit 0" ] || { echo "mutation target missing"; exit 3; }
sed -i "\$s/^exit 0\$/$m/" "$h"
grep -qF 'exit 3; exit 0' "$h" || { echo "mutation not applied"; exit 3; }
bash "$S/tests/improvement-ledger.test.sh" 2>&1 | grep -oE '^FAIL +\(cfs-[1-5]\)' | sed 's/^FAIL *//' | paste -sd' ' -
exit 0
