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
git ls-files -z tests > "$W/ls" 2>/dev/null || unmeasurable "no test list"
tr '\0' '\n' < "$W/ls" | grep -E '^tests/.*\.test\.(sh|js)$' | grep -v '/fixtures/' | sort -u > "$W/tests" || true
ov='function ov(x, y) { if (x == y) return x; if (index(y, x "/") == 1) return x; if (index(x, y "/") == 1) return y; return "" }'
ids=(); fails=(); : > "$W/all"
for i in "${!cons[@]}"; do
  c="${cons[$i]}"; [ -f "$c" ] || unmeasurable "missing ${orig[$i]}"
  u="$(sed -n 's/^Unit: *//p;' "$c" | head -n 1 | tr -d '\r ')"
  [ -n "$u" ] || unmeasurable "no Unit: in ${orig[$i]}"
  us_entries "$c" | grep -v '^\.claude/' > "$W/r.$i"
  sed 's|^\./||; s|/$||' "$W/r.$i" | sort -u > "$W/e.$i"
  grep '/$' "$W/r.$i" | sed 's|^\./||; s|/$||' | sort -u > "$W/dir.$i" || true
  [ -s "$W/e.$i" ] || unmeasurable "no entries in ${orig[$i]}"
  us_section "$c" "Depends on" | sed -n 's/^- *\([^ ]*\).*/\1/p' | tr -d '`' > "$W/d.$i"
  ids+=("$u")
  awk -v i="$i" -v dirs="$W/dir.$i" 'BEGIN { while ((getline l < dirs) > 0) d[l] = 1 } { print i "\t" $0 "\t" ($0 in d) }' "$W/e.$i" >> "$W/all"
done
# paths one unit alone writes: unit, path, is-directory
awk -F'\t' "$ov"'
  { u[NR] = $1; p[NR] = $2; d[NR] = $3 }
  END { for (k = 1; k <= NR; k++) { s = 1; for (m = 1; m <= NR; m++) if (u[m] != u[k] && ov(p[k], p[m]) != "") s = 0; if (s) print u[k] "\t" p[k] "\t" d[k] } }
' "$W/all" > "$W/own"
# tests naming one of those paths by a whole component: unit, test
awk -F'\t' -v own="$W/own" '
  function ends(x, y) { return length(x) >= length(y) && substr(x, length(x) - length(y) + 1) == y }
  BEGIN { while ((getline l < own) > 0) { split(l, f, "\t"); n++; u[n] = f[1]; p[n] = f[2]; d[n] = f[3]; b[n] = f[2]; sub(/.*\//, "", b[n]) } }
  { t = $0
    while ((getline line < t) > 0)
      while (match(line, /[A-Za-z0-9._\/-]+/)) {
        k = substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH); sub(/^\.\//, "", k)
        for (m = 1; m <= n; m++)
          if (k == p[m] || ends(k, "/" p[m]) || index(k, p[m] "/") == 1 || index(k, "/" p[m] "/") > 0 || (d[m] != 1 && (k == b[m] || ends(k, "/" b[m])))) hit[u[m] "\t" t] = 1
      }
    close(t) }
  END { for (h in hit) print h }
' "$W/tests" | sort -u > "$W/named"
for i in "${!cons[@]}"; do
  { awk -F'\t' -v i="$i" '$1 == i { print $2 }' "$W/named"; comm -12 "$W/tests" "$W/e.$i"; } | sort -u > "$W/n.$i"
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
    while IFS= read -r p; do fail "write-overlap $p2 $p"; done < <(
      awk -v ea="$W/e.$a" "$ov"'BEGIN { while ((getline l < ea) > 0) x[++n] = l } { for (k = 1; k <= n; k++) { o = ov(x[k], $0); if (o != "") print o } }' "$W/e.$b" | sort -u)
    # a test each unit names or writes, bar one both write (that is write-overlap)
    while IFS= read -r t; do fail "test-read $p2 $t"; done < <(
      comm -12 "$W/n.$a" "$W/n.$b" | comm -23 - <(comm -12 "$W/e.$a" "$W/e.$b"))
    grep -qxF "${ids[$a]}" "$W/d.$b" && fail "order ${ids[$a]}->${ids[$b]}"
    grep -qxF "${ids[$b]}" "$W/d.$a" && fail "order ${ids[$b]}->${ids[$a]}"
  done
done
if [ "${#fails[@]}" -gt 0 ]; then printf '%s\n' "${fails[@]}"; exit 1; fi
echo "proof: pass units=$(IFS=,; echo "${ids[*]}")"
