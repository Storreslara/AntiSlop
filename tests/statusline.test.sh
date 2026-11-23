#!/usr/bin/env bash
# bin/statusline.sh line 1: colour of the context bar by model threshold.
cd "$(dirname "$0")/.."
fail=0
d=$(mktemp -d); mkdir "$d/.claude"; d0=$d; trap 'rm -rf "$d0" "$d1" "$d"' EXIT
f(){ printf '{"model":{"id":"%s","display_name":"M"},"session_id":"s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":%s,"used_percentage":%s}}' "$@" | bash "${STATUSLINE:-bin/statusline.sh}"; }
check(){ if [ "$2" = "$3" ]; then echo "OK   $1"; else echo "FAIL $1 (got $2, want $3)"; fail=1; fi; }
has(){ grep -cF "$1"; }
G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'

check "opus 85% red" "$(f claude-opus-5-5 "$d" 1000000 85 | has "$R")" 1
check "opus 24% green" "$(f claude-opus-5-5 "$d" 1000000 24 | has "$G")" 1
check "opus 26% yellow" "$(f claude-opus-5-5 "$d" 1000000 26 | has "$Y")" 1
check "haiku 11% yellow" "$(f claude-haiku-4-5 "$d" 1000000 11 | has "$Y")" 1
check "fable 29% green" "$(f claude-fable-5-2 "$d" 1000000 29 | has "$G")" 1
check "unknown model 21% yellow" "$(f foo "$d" 1000000 21 | has "$Y")" 1
check "sonnet 200K window 79% green (yellow capped at red)" "$(f claude-sonnet-4-6 "$d" 200000 79 | has "$G")" 1
check "sonnet 200K window 80% red" "$(f claude-sonnet-4-6 "$d" 200000 80 | has "$R")" 1
echo '{"statusline":{"yellowAtTokens":{"opus":300000},"redAtPercent":90}}' > "$d/.claude/persona-config.json"
check "config opus 28% green" "$(f claude-opus-5-5 "$d" 1000000 28 | has "$G")" 1
check "config opus 35% yellow" "$(f claude-opus-5-5 "$d" 1000000 35 | has "$Y")" 1
check "config red 85% not red" "$(f claude-opus-5-5 "$d" 1000000 85 | has "$R")" 0
check "config red 90% red" "$(f claude-opus-5-5 "$d" 1000000 90 | has "$R")" 1
rm "$d/.claude/persona-config.json"
n=$(printf '{"model":{"id":"x"},"workspace":{"project_dir":"%s"},"context_window":{"used_percentage":null,"current_usage":null}}' "$d" | bash "${STATUSLINE:-bin/statusline.sh}"; echo "rc=$?")
check "null usage" "$(printf '%s\n' "$n" | grep -c 'ctx n/a')" 1
check "null usage uncoloured" "$(printf '%s\n' "$n" | has $'\e[')" 0
check "null usage exit 0" "$(printf '%s\n' "$n" | tail -1)" rc=0
check "one line" "$(f claude-fable-5-2 "$d" 1000000 10 | wc -l)" 1
check "bad stdin exit 0" "$(echo 'not json' | bash "${STATUSLINE:-bin/statusline.sh}" >/dev/null 2>&1; echo $?)" 0

. docs/plans/mod-suite/specbar-fixture.sh
check "hook rc and pointer" "$(h s 'Unit: u2-fix1\nbody'; echo "rc=$?"; cat $d/.claude/active-spec)" "rc=0
session=s plan=docs/plans/p unit=u2"
rm -f $d/.claude/active-spec
check "hook no unit writes nothing" "$(h s 'no unit'; ls $d/.claude/active-spec 2>/dev/null | wc -l)" 0
h s 'Unit: u1'
check "spec bar blue 2/3" "$(s s | sed -n 1p | grep -F $'\e[34m' | grep -c ' 2/3')" 1
check "spec bar cached" "$(s s | sed -n 1p | grep -c ' 2/3'; grep -c . $d/.claude/.spec-bar-cache)" "1
1"
check "spec only for pointer session" "$(s s | grep -c ' 2/3'; s other | grep -c ' | ')" "1
0"
rm -f $d/.claude/active-spec
check "no spec without pointer" "$(s s | grep -c ' | ')" 0
d1=$d
. docs/plans/mod-suite-v2/oneline-fixture.sh
has(){ grep -cF -- "$1"; }
check "hint not at green" "$(t s 10 | has handoff)" 0
check "hint at yellow" "$(t s 30 | has ' | ctrl+x h handoff')" 1
check "hint at red" "$(t s 85 | has ' | ctrl+x h handoff')" 1
check "hint not on ctx n/a" "$(t s null | has handoff)" 0
check "hint default key" "$(t s 30 | has ' | ctrl+x h handoff')" 1
check "hint configured key" "$(t s 30 '{"statusline":{"handoffKey":"meta+h"}}' | has ' | meta+h handoff')" 1
check "hint off for empty key" "$(t s 30 '{"statusline":{"handoffKey":""}}' | has handoff)" 0
check "hint off for non-string key" "$(t s 30 '{"statusline":{"handoffKey":5}}' | has handoff)" 0
h s 'Unit: u1'
check "one line with spec and hint" "$(t s 30 | wc -l; t s 30 | has ' 10/12'; t s 30 | has handoff)" "1
1
1"
check "worst-case width <= 80" "$([ "$(t s 100 | w)" -le 80 ] && echo ok)" ok
exit $fail
