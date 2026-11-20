#!/usr/bin/env bash
# cf-session: hooks/scripts/session-start.sh at <rev> and in the working tree give byte-identical stdout
# and the same exit on fixtures with NO improvement-ledger dir. Both copies run from the same layout
# (hooks/scripts/ plus the working tree's lib/, no bin/), each on a fresh fixture copy.
# Prints `parity: ok` and exits 0, or names each differing fixture and exits 1; exits 2 on bad input.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
rev="${1:?usage: cf-session-parity.sh <rev>}"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
for side in old new; do mkdir -p "$W/$side/hooks/scripts"; cp -r "$R/hooks/scripts/lib" "$W/$side/hooks/scripts/"; done
git -C "$R" show "$rev:hooks/scripts/session-start.sh" > "$W/old/hooks/scripts/session-start.sh" || exit 2
cp "$R/hooks/scripts/session-start.sh" "$W/new/hooks/scripts/session-start.sh"
mkdir -p "$W/plug/.claude-plugin"; echo '{"version":"0.3.0"}' > "$W/plug/.claude-plugin/plugin.json"
mk() { # $1 dir, $2 fixture name
  mkdir -p "$1/.claude"; echo '{"pluginVersion":"0.2.0"}' > "$1/.claude/persona-config.json"
  case "$2" in
    micro) echo '2026-01-01T00:00:00Z unit=u1 result=fail ' > "$1/.claude/microworld-audit.log" ;;
    seen) echo 0.1.0 > "$1/.claude/.version-seen" ;;
    off) echo '{"pluginVersion":"0.2.0","reviewGating":{"mode":"off"}}' > "$1/.claude/persona-config.json" ;;
  esac
}
bad=0
for fx in plain micro seen off; do
  for plug in none set; do
    for side in old new; do
      d="$W/fx-$fx-$plug-$side"; mk "$d" "$fx"
      if [ "$plug" = set ]; then pr="$W/plug"; else pr=""; fi
      out="$(echo '{"hook_event_name":"SessionStart","source":"startup","session_id":"s1"}' \
        | CLAUDE_PROJECT_DIR="$d" CLAUDE_PLUGIN_ROOT="$pr" bash "$W/$side/hooks/scripts/session-start.sh" 2>/dev/null; echo "rc=$?")"
      printf '%s' "$out" > "$W/out-$fx-$plug-$side"
    done
    cmp -s "$W/out-$fx-$plug-old" "$W/out-$fx-$plug-new" || { echo "differs: fixture $fx, plugin root $plug"; bad=1; }
  done
done
[ "$bad" = 0 ] && echo "parity: ok"
exit "$bad"
