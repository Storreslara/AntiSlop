#!/usr/bin/env bash
# cc-overwrite: differential of bin/cli.js at <rev> against the working tree over 9 install scenarios.
# For each scenario both sides run in the same path with a fresh HOME; compared are every step's exit
# code, the md5 of every file in the installed tree, and stdout with `Note: ` lines and the package root
# removed. Prints `diff: ok` and exits 0, or names each differing scenario and exits 1; 2 on bad input.
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
rev="${1:?usage: cc-cli-diff.sh <rev>}"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
mkdir -p "$W/old"; git -C "$R" archive "$rev" | tar -x -C "$W/old" || exit 2
scen=(
  "--yes"
  "--yes|--overwrite --yes"
  "--personas=reviewer,improvement-optimizer|--overwrite --yes"
  "--personas=reviewer,improvement-optimizer|--overwrite"
  "--personas=spec-master,scribe,reviewer|LEGACY|--overwrite --personas=reviewer"
  "--personas=spec-master,scribe,reviewer|LEGACY|--overwrite"
  "--personas=reviewer,researcher|--overwrite --personas=reviewer"
  "--yes|--update"
  "--personas=reviewer|--overwrite --personas=reviewer,scribe"
)
run_side() { # $1 pkg root, $2 scenario, $3 out file
  local p="$W/p" h="$W/h" step
  rm -rf "$p" "$h"; mkdir -p "$p" "$h"; git -C "$p" init -q
  : > "$3"
  IFS='|' read -ra steps <<< "$2"
  for step in "${steps[@]}"; do
    if [ "$step" = LEGACY ]; then
      jq '.personaSelection = ["planner","repo-historian","reviewer"]' "$p/.claude/persona-config.json" > "$W/pc" && cp "$W/pc" "$p/.claude/persona-config.json"
      continue
    fi
    # shellcheck disable=SC2086
    out="$(cd "$p" && HOME="$h" node "$1/bin/cli.js" $step 2>&1)"; echo "rc=$? step=$step" >> "$3"
    printf '%s\n' "$out" | grep -v '^Note: ' | sed -e "s#$1#<PKG>#g" >> "$3"
  done
  (cd "$p" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 md5sum) >> "$3"
}
bad=0; i=0
for s in "${scen[@]}"; do
  i=$((i + 1))
  run_side "$W/old" "$s" "$W/o$i"; run_side "$R" "$s" "$W/n$i"
  cmp -s "$W/o$i" "$W/n$i" || { echo "differs: scenario $i ($s)"; bad=1; }
done
[ "$bad" = 0 ] && echo "diff: ok"
exit "$bad"
