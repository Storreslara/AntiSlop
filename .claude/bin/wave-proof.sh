#!/usr/bin/env bash
# wave-proof.sh (sp-proof): proves a set of unit contracts independent. Usage: wave-proof.sh [--join-owns <path>]... <contract>...
# Prints `proof:` lines on stdout: `pass units=<ids>` (exit 0), `fail <finding>` lines (exit 1), `unmeasurable <reason>` (exit 2).
set -uo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
top="$(git rev-parse --show-toplevel 2>/dev/null)" || top="$PWD"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
unmeasurable() { echo "proof: unmeasurable $*"; exit 2; }
registry=tests/validate.sh
owns=(); cons=(); orig=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --join-owns) [ -n "${2:-}" ] || unmeasurable "--join-owns needs a path"; owns+=("$2"); shift 2 ;;
    *) orig+=("$1"); case "$1" in /*) cons+=("$1") ;; *) cons+=("$PWD/$1") ;; esac; shift ;;
  esac
done
[ "${#cons[@]}" -gt 0 ] || unmeasurable "no contract"
lib="$dir/../hooks/scripts/lib/unit-scope.sh"
[ -f "$dir/unit-size.sh" ] || unmeasurable "no unit-size.sh"
{ . "$lib"; } 2>/dev/null && declare -F us_entries us_section >/dev/null || unmeasurable "no unit-scope.sh"
cd "$top" || unmeasurable "no top"
ids=(); fails=()
for i in "${!cons[@]}"; do
  c="${cons[$i]}"; [ -f "$c" ] || unmeasurable "missing ${orig[$i]}"
  u="$(sed -n 's/^Unit: *//p;' "$c" | head -n 1 | tr -d '\r ')"
  [ -n "$u" ] || unmeasurable "no Unit: in ${orig[$i]}"
  us_entries "$c" | grep -v '^\.claude/' | sort -u > "$W/e.$i"
  [ -s "$W/e.$i" ] || unmeasurable "no entries in ${orig[$i]}"
  us_section "$c" "Depends on" | sed -n 's/^- *\([^ ]*\).*/\1/p' > "$W/d.$i"
  ids+=("$u")
  # tests naming a file of this unit: its full path or basename, as a fixed string
  { cat "$W/e.$i"; sed 's|.*/||' "$W/e.$i"; } | sort -u > "$W/pat.$i"
  git ls-files -z tests | xargs -0 -r grep -lF -f "$W/pat.$i" -- 2>/dev/null | sort -u > "$W/n.$i" || true
done
fail() { fails+=("proof: fail $*"); }
n="${#cons[@]}"
[ "$n" -le 3 ] || fail "width n=$n"
cfg="${CLAUDE_PROJECT_DIR:-$top}/.claude/persona-config.json"
[ "$(jq -r '.reviewGating.mode // empty' "$cfg" 2>/dev/null)" != off ] || fail gating-off
heavy=0
for i in "${!cons[@]}"; do
  line="$(CLAUDE_PROJECT_DIR="$W/proj" bash "$dir/unit-size.sh" "${ids[$i]}" --contract "${cons[$i]}")" || unmeasurable "unit-size failed for ${ids[$i]}"
  case "$line" in "lane: medium "*|"lane: full "*) heavy=$((heavy + 1)) ;; esac
  while IFS= read -r p; do
    case "$p" in CHANGELOG.md|.claude-plugin/plugin.json|package.json) fail "release-file ${ids[$i]} $p" ;; esac
  done < "$W/e.$i"
done
[ "$heavy" -ge 2 ] || fail lane
reg=0; for i in "${!cons[@]}"; do grep -qxF "$registry" "$W/e.$i" && reg=$((reg + 1)); done
joined=0; for o in ${owns[@]+"${owns[@]}"}; do [ "$o" = "$registry" ] && joined=1; done
{ [ "$reg" -lt 2 ] || [ "$joined" = 1 ]; } || fail "registry $registry"
for ((a = 0; a < n; a++)); do
  for ((b = a + 1; b < n; b++)); do
    p2="${ids[$a]}:${ids[$b]}"
    while IFS= read -r p; do fail "write-overlap $p2 $p"; done < <(comm -12 "$W/e.$a" "$W/e.$b")
    # a test one unit writes or names, that also names a file of the other
    while IFS= read -r t; do fail "test-read $p2 $t"; done < <(
      { comm -12 "$W/n.$a" "$W/n.$b"; comm -12 "$W/n.$a" "$W/e.$b"; comm -12 "$W/n.$b" "$W/e.$a"; } | sort -u)
    grep -qxF "${ids[$a]}" "$W/d.$b" && fail "order ${ids[$a]}->${ids[$b]}"
    grep -qxF "${ids[$b]}" "$W/d.$a" && fail "order ${ids[$b]}->${ids[$a]}"
  done
done
if [ "${#fails[@]}" -gt 0 ]; then printf '%s\n' "${fails[@]}"; exit 1; fi
echo "proof: pass units=$(IFS=,; echo "${ids[*]}")"
