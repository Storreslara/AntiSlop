#!/usr/bin/env bash
cd "$(dirname "$0")/../.." || exit 1
. docs/plans/context-guard/hf.sh
f=0
ck(){ [ "$2" = "$3" ] || { echo "FAIL $1: got '$2' want '$3'"; f=1; }; }

arm g1 CG-7; cg clear
ck clear-rc "$rc" 0; ck clear-loaded "$(grep -c CG-7 "$P/out")" 1
ck clear-armed-empty "$(wc -c < "$ST/armed")" 0; ck clear-consumed "$(ls "$ST/consumed" | wc -l)" 2

scen armed-only; cg startup
ck startup-armed "$(cat "$ST/armed")" g1; cg clear; cg clear
ck once "$(grep -c CG-7 "$P/out")" 1

scen armed-only; X=$(mktemp -d); printf '#!/bin/sh\nexit 1\n' > "$X/mv"; chmod +x "$X/mv"
cg clear "$X"
ck mvfail-rc "$rc" 0; ck mvfail-none "$(grep -c CG-7 "$P/out" || true)" 0; ck mvfail-armed "$(cat "$ST/armed")" g1

scen armed-only; printf '{"gen":"g1","summary":"q\\"uote \\\\ back\\nline é CG-7"}\n' > "$ST/handoff-g1.json"; cg clear
ck json-valid "$(jq -e '.hookSpecificOutput.additionalContext | contains("é CG-7")' "$P/out" 2>&1)" true

scen armed-only; printf 'not json' | CLAUDE_PROJECT_DIR=$P bash "$R/context-guard/hooks/consume-handoff.sh" >/dev/null 2>&1
ck bad-stdin-rc "$?" 0; ck bad-stdin-armed "$(cat "$ST/armed")" g1
arm g1 CG-7; rm "$ST/armed"; ln -s "$OA" "$ST/armed"; cg clear
ck symlink-armed-rc "$rc" 0; ck symlink-armed-target "$(cat "$OA")" g1; ck symlink-armed-none "$(grep -c CG-7 "$P/out" || true)" 0
scen armed-only; ln -sf "$O" "$ST/handoff-g1.json"; cg clear
ck symlink-json-none "$(grep -c OUT-9 "$P/out" || true)" 0
scen armed-only; ln -sf "$O" "$ST/handoff-g1.md"; cg clear
ck symlink-md-none "$(grep -c CG-7 "$P/out" || true)" 0
scen armed-only; D=$(mktemp -d); ln -s "$D" "$ST/consumed"; cg clear
ck symlink-consumed-none "$(ls "$D" | wc -l)" 0
scen armed-only; D=$(mktemp -d); typed HX-7; ln -s "$D" "$ST/superseded"; cg clear
ck symlink-superseded-none "$(ls "$D" | wc -l)" 0
scen armed-only; cg clear "$MDF"
ck partial-rc "$rc" 0; ck partial-notice "$(notice | grep -c '^context-guard: handoff g1 was not loaded' || true)" 1
ck partial-none "$(grep -c CG-7 "$P/out" || true)" 0; ck partial-armed "$(wc -c < "$ST/armed")" 0
scen armed-only; cg clear; ck normal-no-notice "$(notice | grep -c . || true)" 0
rm -rf "$ST"; cg clear; ck no-store-rc "$rc" 0
exit $f
