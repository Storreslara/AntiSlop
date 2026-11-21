#!/usr/bin/env bash
# wave-join.sh (sp-join): plumbing-only join; builds one squash commit per unit on HEAD in a temp index, with an empty scratch dir as GIT_WORK_TREE and cwd, and creates refs/heads/wave/<id>; writes only temp files, objects, that ref and its reflog. Usage: wave-join.sh <id> <baseline> <contract>:<branch>...
set -uo pipefail
for v in $(compgen -e); do
  case "$v" in GIT_AUTHOR_NAME|GIT_AUTHOR_EMAIL|GIT_AUTHOR_DATE|GIT_COMMITTER_NAME|GIT_COMMITTER_EMAIL|GIT_COMMITTER_DATE) ;; GIT_*) unset "$v" ;; esac
done
g() { command git -c core.hooksPath=/dev/null -c core.ignorecase=false -c apply.whitespace=nowarn -c core.splitIndex=false -c core.fsmonitor=false "$@"; }
unmeasurable() { echo "join: unmeasurable $*"; exit 2; }
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
W="$(mktemp -d)" && [ -d "$W" ] || unmeasurable "no temp dir"; trap 'rm -rf "$W"' EXIT
[ "$#" -ge 3 ] || unmeasurable usage
id="$1"; baseline="$2"; shift 2
[[ "$id" =~ ^[A-Za-z0-9._-]+$ ]] || unmeasurable "bad id $id"
{ . "$dir/../hooks/scripts/lib/unit-scope.sh"; } 2>/dev/null && declare -F us_listed >/dev/null || unmeasurable "no unit-scope.sh"
top="$(g rev-parse --show-toplevel 2>/dev/null)" && cd "$top" || unmeasurable "not a git repo"
ref="refs/heads/wave/$id"
g rev-parse -q --verify "$ref" >/dev/null && unmeasurable "$ref exists"
head="$(g rev-parse -q --verify 'HEAD^{commit}')" || unmeasurable "no HEAD"
base="$(g rev-parse -q --verify "$baseline^{commit}")" || unmeasurable "bad baseline $baseline"
g merge-base --is-ancestor "$base" "$head" || unmeasurable "baseline $baseline not in HEAD"
ids=(); brs=(); shas=(); i=0
for a in "$@"; do
  c="${a%%:*}"; b="${a#*:}"; [ "$c" != "$a" ] && [ -n "$b" ] || unmeasurable "no branch in $a"
  s="$(g rev-parse -q --verify "refs/heads/$b^{commit}")" || unmeasurable "no branch $b"
  g cat-file blob "$base:$c" > "$W/c.$i" 2>/dev/null || unmeasurable "contract $c not at baseline"
  u="$(sed -n 's/^Unit: *//p' "$W/c.$i" | head -n 1 | tr -d '\r ')"
  [ -n "$u" ] || unmeasurable "no Unit: in $c"
  us_entries "$W/c.$i" > "$W/e.$i"
  ids+=("$u"); brs+=("$b"); shas+=("$s"); i=$((i + 1))
done
declare -A checked
bad=0
for i in "${!ids[@]}"; do
  u="${ids[$i]}"
  g merge-base --is-ancestor "$base" "${shas[$i]}" || { echo "join: base $u ${brs[$i]}"; bad=1; continue; }
  while IFS= read -r -d '' p; do
    case "$p" in
      .claude/*) continue ;;
      hooks/hooks.json|hooks/scripts/harness-integrity-gate.sh) echo "join: protected $u $p"; bad=1 ;;
      *) us_listed "$p" "$W/e.$i" && checked["$i/$p"]=1 || { echo "join: scope $u $p"; bad=1; } ;;
    esac
  done < <(g diff-tree -r -z --no-renames --name-only "$base" "${shas[$i]}")
done
[ "$bad" = 0 ] || exit 1
gd="$(g rev-parse --absolute-git-dir)" || unmeasurable "no git dir"
export GIT_DIR="$gd" GIT_INDEX_FILE="$W/index" GIT_WORK_TREE="$W/wt"
mkdir "$GIT_WORK_TREE" && cd "$GIT_WORK_TREE" || unmeasurable "no scratch work tree"
g read-tree "$head" || unmeasurable "read-tree failed"
last="$head"; merged=()
for i in "${!ids[@]}"; do
  u="${ids[$i]}"; b="${brs[$i]}"
  g diff-tree -p --binary --no-renames --src-prefix=a/ --dst-prefix=b/ "$base" "${shas[$i]}" > "$W/p" || unmeasurable "diff-tree failed $u"
  if [ -s "$W/p" ] && ! g apply --3way --cached --exclude='.claude/*' < "$W/p" >/dev/null 2>&1; then
    g ls-files -u -z | cut -z -f2- | sort -zu > "$W/u"
    [ -s "$W/u" ] || for k in "${!checked[@]}"; do [ "${k%%/*}" = "$i" ] && printf '%s\0' "${k#*/}"; done > "$W/u"
    while IFS= read -r -d '' p; do echo "join: conflict $u $p"; done < "$W/u"
    exit 1
  fi
  tree="$(g write-tree)" || unmeasurable "write-tree failed $u"
  while IFS= read -r -d '' p; do
    [ -n "${checked["$i/$p"]:-}" ] || unmeasurable "result path unchecked $u $p"
  done < <(g diff-tree -r -z --no-renames --name-only "$last" "$tree")
  last="$(g commit-tree "$tree" -p "$last" -m "chore(wave-join): $b ($u)")" || unmeasurable "commit-tree failed $u"
  merged+=("join: merged $u $last")
done
g update-ref "$ref" "$last" "" || unmeasurable "update-ref failed $ref"
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE; cd "$top" || unmeasurable "cd $top"
printf '%s\n' "${merged[@]}"
echo "join: ref wave/$id $last"
echo "join: regen needed"
self="$(pwd -P)"
for i in "${!ids[@]}"; do
  wt="$(g worktree list --porcelain | awk -v b="refs/heads/${brs[$i]}" '/^worktree /{p=substr($0,10)} $0=="branch " b{print p}')"
  [ -n "$wt" ] && wt="$(cd "$wt" 2>/dev/null && pwd -P)" && [ "$wt" != "$self" ] && echo "join: worktree ${ids[$i]} $wt ${brs[$i]}"
done
echo "join: done units=$(IFS=,; echo "${ids[*]}")"
