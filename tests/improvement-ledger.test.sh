#!/usr/bin/env bash
# improvement-ledger: init, validate and open-problem (il-ledger).
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IL="$ROOT/bin/improvement-ledger.js"
failures=0
ok()  { echo "OK   $*"; }
bad() { echo "FAIL $*"; failures=$((failures + 1)); }

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
L=.claude/improvement-ledger/ledger.json

node "$IL" init >/dev/null 2>&1
if [ "$(jq -c . "$L" 2>/dev/null)" = '{"next_id":1,"aliases":{},"problems":[]}' ] && node "$IL" validate "$L" >/dev/null 2>&1; then
  ok "(il-1) init creates an empty valid ledger"
else bad "(il-1) init creates an empty valid ledger"; fi

echo '{"next_id":2,"aliases":{},"problems":[{"id":1,"name":"p","attempts":[{"change":"c"}]}]}' > bad-attempt.json
out="$(node "$IL" validate bad-attempt.json 2>&1)"; rc=$?
if [ "$rc" = 1 ] && grep -q predicted <<<"$out"; then ok "(il-2) validate rejects an attempt missing predicted"
else bad "(il-2) validate rejects an attempt missing predicted"; fi

node "$IL" open-problem "stale rubric" >/dev/null 2>&1
node "$IL" open-problem "stale rubric" >/dev/null 2>&1
if [ "$(jq '.problems | length' "$L")" = 1 ] && [ "$(jq -r '.aliases["stale rubric"]' "$L")" = 1 ] && [ "$(jq .next_id "$L")" = 2 ]; then
  ok "(il-3) open-problem merges an identical name and keeps an alias"
else bad "(il-3) open-problem merges an identical name and keeps an alias"; fi

long="$(printf 'x%.0s' $(seq 1 201))"
echo "{\"next_id\":2,\"aliases\":{},\"problems\":[{\"id\":1,\"name\":\"$long\",\"attempts\":[{\"predicted\":\"p\"}]}]}" > long.json
out="$(node "$IL" validate long.json 2>&1)"; rc=$?
if [ "$rc" = 1 ] && grep -q 200 <<<"$out"; then ok "(il-4) validate rejects a string field over 200 bytes"
else bad "(il-4) validate rejects a string field over 200 bytes"; fi

FX="$T/fx"; mkdir -p "$FX/.claude/reviewed"
printf 'PASS u1 2026-01-10T00:00:00Z commit: abc\n' > "$FX/.claude/reviewed/u1.pass"
printf 'PASS u2 2026-01-10T00:00:00Z commit: abc\n' > "$FX/.claude/reviewed/u2.pass"
printf 'FAIL u2 2026-01-09T00:00:00Z\n' > "$FX/.claude/reviewed/u2.fail.overturned"
for ts in 2026-01-05T00:00:00Z 2026-01-06T00:00:00Z; do
  printf 'FAIL u3 %s\ntier: sonnet\n- SECRET-DEFECT-TEXT\nrefutation: confirmed=1 refuted=1 uncertain=0\n' "$ts"
done > "$FX/.claude/reviewed/u3.fail"
printf '{"pluginVersion":"9.9.9","reviewGating":{"mode":"off"}}\n' > "$FX/.claude/persona-config.json"
gc() { GIT_COMMITTER_DATE="$1" git -C "$FX" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "$2"; }
git -C "$FX" init -q
gc 2026-01-09T00:00:00Z "fix(u1): early"
gc 2026-01-11T00:00:00Z "fix(u1): late"
(cd "$FX" && node "$IL" collect >/dev/null 2>&1)
S="$FX/.claude/improvement-ledger/signals.jsonl"
if [ "$(jq -c '.totals' "$S" 2>/dev/null)" = '{"units":3,"pass":2,"fail_blocks":2,"cap_hit":1,"overturned":1,"escaped_defects":1}' ] \
  && [ "$(jq -r '"\(.plugin_version) \(.gating_mode)"' "$S")" = "9.9.9 off" ] \
  && [ "$(jq -c '.units[] | select(.id=="u3") | [.fail_blocks,.tier,.refutation]' "$S")" = '[2,"sonnet",{"confirmed":2,"refuted":2,"uncertain":0}]' ]; then
  ok "(il-5) collect appends a signals line with fixture totals"
else bad "(il-5) collect appends a signals line with fixture totals"; fi

if [ "$(jq '.totals.escaped_defects' "$S" 2>/dev/null)" = 1 ] && [ "$(jq '[.units[] | select(.id=="u1")][0].fail_blocks' "$S" 2>/dev/null)" = 0 ]; then
  ok "(il-6) escaped_defects counts only fix commits after the PASS"
else bad "(il-6) escaped_defects counts only fix commits after the PASS"; fi

if [ "$(wc -l < "$S")" = 1 ] && ! grep -rq SECRET-DEFECT-TEXT "$FX/.claude/improvement-ledger"; then
  ok "(il-7) signals hold no block text"
else bad "(il-7) signals hold no block text"; fi

GJ="$(cd "$ROOT" && node "$IL" gates --json --project "$FX" 2>/dev/null)"
want="$(jq -r '[.. | objects | select(.command?) | .command | select(test("hooks/scripts/[A-Za-z0-9_.-]+\\.sh")) | capture("hooks/scripts/(?<s>[A-Za-z0-9_.-]+\\.sh)").s] | unique | .[]' "$ROOT/hooks/hooks.json")"
got="$(jq -r '.[].gate' <<<"$GJ" 2>/dev/null | sort -u)"
if [ -n "$want" ] && [ "$want" = "$got" ] && [ "$(jq '[.[] | select((.rationale|length)==0 or (.should_catch|length)==0)] | length' <<<"$GJ")" = 0 ]; then
  ok "(il-8) gates lists every registered hook script with rationale and should_catch"
else bad "(il-8) gates lists every registered hook script with rationale and should_catch"; fi

if [ "$(jq -c '[.[] | select(.log_source == null) | .caught] | unique' <<<"$GJ" 2>/dev/null)" = '[null]' ]; then
  ok "(il-9) an unmeasured gate reports caught null"
else bad "(il-9) an unmeasured gate reports caught null"; fi

GF=.claude/improvement-ledger/gate-fp.jsonl
rm -f "$GF"
g="$(jq -r '.[0].gate' <<<"$GJ")"
node "$IL" gate-fp "$g" ref1 >/dev/null 2>&1; r1=$?
node "$IL" gate-fp nope.sh ref1 --reason x >/dev/null 2>&1; r2=$?
node "$IL" gate-fp "$g" ref1 --reason "$long" >/dev/null 2>&1; r3=$?
if [ "$r1$r2$r3" = 222 ] && [ ! -e "$GF" ]; then
  node "$IL" gate-fp "$g" ref1 --reason "false block" >/dev/null 2>&1
  if [ "$(jq -c '[.gate,.ref,.reason]' "$GF" 2>/dev/null)" = "[\"$g\",\"ref1\",\"false block\"]" ] && [ "$(jq -c '.ts|type' "$GF")" = '"string"' ] \
    && [ "$(node "$IL" gates --json | jq --arg g "$g" '[.[]|select(.gate==$g)][0].false_positives')" = 1 ]; then
    ok "(il-10) gate-fp rejects bad input with exit 2 and appends a valid line"
  else bad "(il-10) gate-fp rejects bad input with exit 2 and appends a valid line"; fi
else bad "(il-10) gate-fp rejects bad input with exit 2 and appends a valid line"; fi

hv=ok
for body in 'null' '{"name":"p","attempts":"x"}' '{"name":"p","attempts":[null]}'; do
  echo "{\"next_id\":2,\"aliases\":{},\"problems\":[$body]}" > hv.json
  out="$(node "$IL" validate hv.json 2>&1)"; rc=$?
  { [ "$rc" = 1 ] && grep -q 'problems\[0\]' <<<"$out" && ! grep -q TypeError <<<"$out"; } || hv=bad
done
if [ "$hv" = ok ]; then ok "(ilh-1) validate reports null problem, non-array attempts and null attempt without throwing"
else bad "(ilh-1) validate reports null problem, non-array attempts and null attempt without throwing"; fi

HP="$T/hp"; mkdir -p "$HP"
(cd "$HP" && node "$IL" init >/dev/null 2>&1; node "$IL" open-problem __proto__ >/dev/null 2>&1; node "$IL" open-problem __proto__ >/dev/null 2>&1)
if [ "$(jq '.problems | length' "$HP/$L" 2>/dev/null)" = 1 ] && [ "$(jq '.aliases | has("__proto__")' "$HP/$L" 2>/dev/null)" = true ]; then
  ok "(ilh-2) open-problem __proto__ keeps one problem and records the alias"
else bad "(ilh-2) open-problem __proto__ keeps one problem and records the alias"; fi

LG="$T/lg"; mkdir -p "$LG/.claude"
cat > "$LG/.claude/review-audit.log" <<'EOF'
2026-01-01T00:00:00Z denied hook=harness-integrity-gate set=a subject=b
2026-01-01T00:00:01Z asked hook=harness-integrity-gate set=a subject=b
2026-01-01T00:00:02Z completed hook=harness-integrity-gate set=a subject=b
2026-01-01T00:00:03Z denied hook=harness-integrity-gate-x set=a subject=b
2026-01-01T00:00:04Z defer: harness-integrity-gate reviewed-path-gate subject=denied
2026-01-01T00:00:05Z grant-denied hook=reviewed-path-gate identity=z
EOF
GH="$(node "$IL" gates --json --project "$LG" 2>/dev/null)"
hs=ok
while read -r g; do grep -q "denied hook=${g%.sh}" "$ROOT/hooks/scripts/$g" || hs=bad; done < <(jq -r '.[] | select(.log_source != null) | .gate' <<<"$GH")
if [ "$(jq '[.[] | select(.gate=="harness-integrity-gate.sh") | .caught][0]' <<<"$GH")" = 1 ] \
  && [ "$(jq '[.[] | select(.gate=="reviewed-path-gate.sh") | .caught][0]' <<<"$GH")" = 1 ] && [ "$hs" = ok ]; then
  ok "(ilh-3) caught counts only denied lines naming the gate, and each measured gate's script logs that format"
else bad "(ilh-3) caught counts only denied lines naming the gate, and each measured gate's script logs that format"; fi

CL="$T/cl"; mkdir -p "$CL/.claude/improvement-ledger"
echo '{"next_id":"x","aliases":{},"problems":[]}' > "$CL/$L"
before="$(cksum < "$CL/$L")"
(cd "$CL" && node "$IL" open-problem "p" >/dev/null 2>&1); rc=$?
if [ "$rc" = 1 ] && [ "$(cksum < "$CL/$L")" = "$before" ]; then ok "(ilh-4) open-problem on a corrupt ledger exits 1 and writes nothing"
else bad "(ilh-4) open-problem on a corrupt ledger exits 1 and writes nothing"; fi

SR="$T/sr"; mkdir -p "$SR/sub"
git -C "$SR" init -q
(cd "$SR/sub" && node "$IL" init && node "$IL" open-problem "p" && node "$IL" gate-fp lint-on-edit.sh r --reason x && node "$IL" collect && node "$IL" gates >/dev/null) >/dev/null 2>&1; rc=$?
if [ "$rc" = 0 ] && [ -f "$SR/$L" ] && [ -f "$SR/.claude/improvement-ledger/gate-fp.jsonl" ] && [ -f "$SR/.claude/improvement-ledger/signals.jsonl" ] && [ ! -e "$SR/sub/.claude" ]; then
  ok "(ilh-5) every command resolves from the git toplevel, not the cwd"
else bad "(ilh-5) every command resolves from the git toplevel, not the cwd"; fi

NG="$T/ng"; mkdir -p "$NG"
(cd "$NG" && node "$IL" collect >/dev/null 2>&1); r1=$?
NH="$T/nh"; mkdir -p "$NH"; git -C "$NH" init -q
(cd "$NH" && node "$IL" collect >/dev/null 2>&1); r2=$?
if [ "$r1$r2" = 00 ] && [ "$(jq '.totals.escaped_defects' "$NG/.claude/improvement-ledger/signals.jsonl" "$NH/.claude/improvement-ledger/signals.jsonl" 2>/dev/null | tr '\n' ' ')" = 'null null ' ]; then
  ok "(ilh-6) collect without git history exits 0 with escaped_defects null"
else bad "(ilh-6) collect without git history exits 0 with escaped_defects null"; fi

AD="$T/ad"; mkdir -p "$AD/.claude"
echo '{"reviewGating":{"mode":"off"}}' > "$AD/.claude/persona-config.json"
(cd "$AD" && node "$IL" advisory t1 FAIL --classes vacuous --tier haiku >/dev/null 2>&1); rc=$?
(cd "$AD" && node "$IL" advisory t2 PASS --classes bogus --tier haiku >/dev/null 2>&1); rb=$?
(cd "$AD" && node "$IL" advisory t3 PASS --classes vacuous --tier gpt >/dev/null 2>&1); rt=$?
AO="$AD/.claude/improvement-ledger/advisory-outcomes.jsonl"
if [ "$rc" = 0 ] && [ "$rb" = 2 ] && [ "$rt" = 2 ] && [ "$(wc -l < "$AO")" = 1 ] && [ "$(jq -r '[.unit,.verdict,(.classes|join(",")),.tier]|join(" ")' "$AO")" = "t1 FAIL vacuous haiku" ] && [ ! -e "$AD/.claude/reviewed" ] && [ "$(bash "$ROOT/bin/fail-count.sh" t1 "$AD")" = 0 ]; then
  ok "(il-11) advisory under off appends one labels-only line and writes no marker"
else bad "(il-11) advisory under off appends one labels-only line and writes no marker"; fi

EN="$T/en"; mkdir -p "$EN/.claude"; NK="$T/nk"; mkdir -p "$NK/.claude"
echo '{"reviewGating":{"mode":"enforce"}}' > "$EN/.claude/persona-config.json"
echo '{}' > "$NK/.claude/persona-config.json"
(cd "$EN" && node "$IL" advisory t1 FAIL --classes vacuous --tier haiku >/dev/null 2>&1); r1=$?
(cd "$NK" && node "$IL" advisory t1 FAIL --classes vacuous --tier haiku >/dev/null 2>&1); r2=$?
if [ "$r1$r2" = 00 ] && [ ! -e "$EN/.claude/improvement-ledger" ] && [ ! -e "$NK/.claude/improvement-ledger" ]; then
  ok "(il-12) advisory under enforce or an absent key exits 0 and writes nothing"
else bad "(il-12) advisory under enforce or an absent key exits 0 and writes nothing"; fi

mkpd() { PD="$(mktemp -d "$T/pd.XXXX")"; mkdir -p "${PD:?}/.claude"; echo '{"reviewGating":{"mode":"off"}}' > "$PD/.claude/persona-config.json"; PO="$PD/.claude/improvement-ledger/advisory-outcomes.jsonl"; }
adv() { (cd "$PD" && node "$IL" advisory "$@" >/dev/null 2>&1); }
nl() { [ -f "$PO" ] && wc -l < "$PO" || echo 0; }
mkpd
adv p1 PASS --tier haiku; adv p2 PASS --classes '' --tier haiku; adv p3 PASS --classes none --tier haiku
if [ "$(nl)" = 3 ] && [ "$(jq -c '.classes' "$PO" | sort -u | tr '\n' ' ')" = '[] ' ] && [ "$(jq -r '.verdict' "$PO" | sort -u)" = PASS ]; then
  ok "(ilp-1) advisory PASS with --classes omitted, empty or none records an empty class list"
else bad "(ilp-1) advisory PASS with --classes omitted, empty or none records an empty class list"; fi

mkpd
adv p4 PASS --classes vacuous --tier haiku; r1=$?
adv p5 PASS --classes bogus --tier haiku; r2=$?
if [ "$r1$r2" = 22 ] && [ "$(nl)" = 0 ]; then
  ok "(ilp-2) advisory PASS with any class label exits 2 and writes nothing"
else bad "(ilp-2) advisory PASS with any class label exits 2 and writes nothing"; fi

mkpd
adv p6 PASS; r1=$?
adv p7 FAIL --classes vacuous; r2=$?
if [ "$r1$r2" = 22 ] && [ "$(nl)" = 0 ]; then
  ok "(ilp-3) advisory without --tier exits 2 and writes nothing"
else bad "(ilp-3) advisory without --tier exits 2 and writes nothing"; fi

mkpd
adv p8 FAIL --tier haiku; r1=$?
adv p9 FAIL --classes '' --tier haiku; r2=$?
adv p10 FAIL --classes none --tier haiku; r3=$?
if [ "$r1$r2$r3" = 222 ] && [ "$(nl)" = 0 ]; then
  ok "(ilp-4) advisory FAIL with --classes omitted, empty or none exits 2 and writes nothing"
else bad "(ilp-4) advisory FAIL with --classes omitted, empty or none exits 2 and writes nothing"; fi

AX="$(mktemp -d "$T/ax.XXXX")"; mkdir -p "${AX:?}/.claude/reviewed" "$AX/.claude/improvement-ledger"
printf 'PASS u1 2026-01-10T00:00:00Z commit: abc\n' > "$AX/.claude/reviewed/u1.pass"
echo '{"pluginVersion":"9.9.9","reviewGating":{"mode":"enforce"}}' > "$AX/.claude/persona-config.json"
cat > "$AX/.claude/improvement-ledger/advisory-outcomes.jsonl" <<'EOF'
{"ts":"2026-01-08T00:00:00Z","unit":"u1","verdict":"FAIL","classes":["vacuous"],"tier":"opus"}
{"ts":"2026-01-06T00:00:00Z","unit":"a4","verdict":"FAIL","classes":["vacuous"],"tier":"haiku","defects":"SECRET-DEFECT-TEXT"}
not json at all
{"ts":"2026-01-07T00:00:00Z","unit":"a4","verdict":"PASS","classes":[],"tier":"haiku"}
{"ts":"2026-01-10T00:00:00Z","unit":"a5","verdict":"PASS","classes":[],"tier":"sonnet"}
EOF
AY="$(mktemp -d "$T/ay.XXXX")"; cp -r "${AX:?}/.claude" "${AY:?}/.claude"
git -C "${AX:?}" init -q
GIT_COMMITTER_DATE=2026-01-09T00:00:00Z git -C "${AX:?}" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "fix(a5): early"
GIT_COMMITTER_DATE=2026-01-11T00:00:00Z git -C "${AX:?}" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "fix(a5): late"
(cd "${AX:?}" && node "$IL" collect >/dev/null 2>&1)
(cd "${AY:?}" && node "$IL" collect >/dev/null 2>&1)
AS="$AX/.claude/improvement-ledger/signals.jsonl"; AYS="$AY/.claude/improvement-ledger/signals.jsonl"
row() { jq -c --arg i "$1" "[.units[] | select(.id==\$i)][0] | $2" "$AS" 2>/dev/null; }
if [ "$(jq '[.units[] | select(.id=="u1")] | length' "$AS" 2>/dev/null)" = 1 ] && [ "$(row u1 '[.fail_blocks,.source]')" = '[0,null]' ] \
  && [ "$(row a4 '[.fail_blocks,.fail_classes,.tier]')" = '[1,["vacuous"],"haiku"]' ] && [ "$(row a5 '[.fail_blocks,.fail_classes,.tier]')" = '[0,[],null]' ] \
  && [ "$(row a4 '[.first_ts,.pass_ts,.source]')" = '["2026-01-06T00:00:00Z","2026-01-07T00:00:00Z","advisory"]' ] \
  && [ "$(jq -c '[.totals.units,.totals.pass,.totals.fail_blocks,.totals.overturned]' "$AS")" = '[3,3,1,0]' ] && [ "$(jq -r .gating_mode "$AS")" = enforce ]; then
  ok "(ila-1) collect merges advisory rows, markers win, totals count them"
else bad "(ila-1) collect merges advisory rows, markers win, totals count them"; fi

if [ "$(row a5 .escaped)" = 1 ] && [ "$(row u1 .escaped)" = 0 ] && [ "$(jq .totals.escaped_defects "$AS")" = 1 ] \
  && [ "$(jq -c '[.units[].escaped] | unique' "$AYS" 2>/dev/null)" = '[null]' ] && [ "$(jq .totals.escaped_defects "$AYS")" = null ]; then
  ok "(ila-2) escaped counts a5's fix commit after its PASS; null without history"
else bad "(ila-2) escaped counts a5's fix commit after its PASS; null without history"; fi

if [ "$(row a4 .refutation)" = '{"confirmed":0,"refuted":0,"uncertain":0}' ] && ! grep -q 'SECRET-DEFECT-TEXT\|not json' "$AS"; then
  ok "(ila-3) advisory defect text and unparsable lines leave no trace"
else bad "(ila-3) advisory defect text and unparsable lines leave no trace"; fi

if [ "$(jq '[.units[] | select(has("source"))] | length' "$AS" 2>/dev/null)" = 2 ] && [ "$(row u1 'has("source")')" = false ]; then
  ok "(ila-4) only advisory rows carry a source key"
else bad "(ila-4) only advisory rows carry a source key"; fi

EH="$(mktemp -d "$T/eh.XXXX")"; EP="$(mktemp -d "$T/ep.XXXX")"; mkdir -p "${EP:?}/.claude"
printf '%s\n' '{"ts":"t1","plugin_version":"1","gating_mode":"off","totals":{"units":1},"defects":"SECRET-DEFECT-TEXT","units":[{"id":"u","first_ts":"a","pass_ts":"b","fail_blocks":0,"fail_classes":[],"tier":"haiku","refutation":{},"escaped":0,"source":"advisory","defects":"SECRET-DEFECT-TEXT"}]}' '{"ts":"t2","plugin_version":"1","gating_mode":"off","totals":{"units":0},"units":[]}' > "$EH/sig.jsonl"
mkdir -p "${EP:?}/.claude/improvement-ledger"; cp "$EH/sig.jsonl" "${EP:?}/.claude/improvement-ledger/signals.jsonl"
exp() { (cd "$EP" && HOME="$EH" node "$IL" export "$@" 2>&1); }
EDIR="$EH/.claude/antislop-improvement-ledger"
o1="$(exp)"; echo '{"improvementLedger":{}}' > "$EP/.claude/persona-config.json"; o2="$(exp)"
echo '{"improvementLedger":{"export":false}}' > "$EP/.claude/persona-config.json"; o3="$(exp)"
if [ "$o1" = "export: off" ] && [ "$o2" = "export: off" ] && [ "$o3" = "export: off" ] && [ ! -e "$EDIR" ]; then
  ok "(il-13) export is off unless the key is true; nothing is created"
else bad "(il-13) export is off unless the key is true; nothing is created"; fi

echo '{"improvementLedger":{"export":true}}' > "$EP/.claude/persona-config.json"
exp >/dev/null; exp >/dev/null
EF="$(ls "$EDIR"/*.jsonl 2>/dev/null | head -1)"
if [ -n "$EF" ] && [ "$(wc -l < "$EF")" = 2 ] && ! grep -q SECRET-DEFECT-TEXT "$EF" \
  && [ "$(jq -c 'keys - ["ts","plugin_version","gating_mode","totals","units"]' "$EF" | sort -u)" = '[]' ] \
  && [ "$(jq -c '.units[] | keys - ["id","first_ts","pass_ts","fail_blocks","fail_classes","tier","refutation","escaped","source"]' "$EF" | sort -u)" = '[]' ] \
  && [ "$(jq -r '.units[0].id' "$EF" | head -1)" = u ]; then
  ok "(il-14) export projects onto the whitelist and rewrites each run"
else bad "(il-14) export projects onto the whitelist and rewrites each run"; fi

if [ "$(basename "$EF")" = "$(printf %s "$(realpath "$EP")" | sha256sum | cut -c1-12).jsonl" ]; then
  ok "(il-15) export file is named by the realpath hash"
else bad "(il-15) export file is named by the realpath hash"; fi

PR="$(mktemp -d "$T/pr.XXXX")"; PP="$(mktemp -d "$T/pp.XXXX")"
git -C "${PR:?}" init -q
for f in bin/unit-size.sh bin/cli.js agents/reviewer.md agents/x.md skills/x/SKILL.md .claude/agents/x.md; do
  mkdir -p "${PR:?}/$(dirname "$f")"; echo base > "${PR:?}/$f"
done
printf '{}\n' > "${PR:?}/.claude/persona-config.json"
echo '.claude/persona-config.json' >> "${PR:?}/.git/info/exclude"
git -C "${PR:?}" add -A; git -C "${PR:?}" -c user.name=t -c user.email=t@t commit -q -m base
mkpatch() { echo changed >> "${PR:?}/$1"; git -C "${PR:?}" diff -- "$1" > "$PP/$2"; git -C "${PR:?}" checkout -q -- "$1"; }
mkpatch skills/x/SKILL.md skill.patch; mkpatch bin/unit-size.sh size.patch; mkpatch bin/cli.js cli.patch
mkpatch agents/reviewer.md rev.patch; mkpatch agents/x.md ax.patch; mkpatch .claude/agents/x.md cx.patch
LP="${PR:?}/.claude/improvement-ledger/ledger.json"
pl() { (cd "${PR:?}" && node "$IL" "$@" 2>&1); }
pl init >/dev/null; pl open-problem "prop" >/dev/null
nat() { jq '[.problems[0].attempts[]] | length' "$LP"; }

o1="$(pl propose 1 --patch "$PP/skill.patch")"; r1=$?
o2="$(pl propose 1 --patch "$PP/skill.patch" --predict fail_rate:sideways)"; r2=$?
n0="$(nat)"
o3="$(pl propose 1 --patch "$PP/skill.patch" --predict fail_rate:down)"; r3=$?
if [ "$r1" = 2 ] && [ "$r2" = 2 ] && [ "$n0" = 0 ] && [ "$r3" = 0 ] && [ "$(nat)" = 1 ] \
  && [ "$(jq -r '.problems[0].attempts[0].predicted' "$LP")" = fail_rate:down:10 ]; then
  ok "(il-16) propose needs a valid --predict metric:direction"
else bad "(il-16) propose needs a valid --predict metric:direction"; fi

pl propose 1 --patch "$PP/size.patch" --predict fail_rate:down --direction loosen >/dev/null; r1=$?
pl propose 1 --patch "$PP/size.patch" --predict fail_rate:down >/dev/null; r2=$?
pl propose 1 --patch "$PP/cli.patch" --predict fail_rate:down --direction tighten >/dev/null; r3=$?
n1="$(nat)"
echo '{"improvementLedger":{"openSurfaces":["bin/unit-size.sh"]}}' > "${PR:?}/.claude/persona-config.json"
pl propose 1 --patch "$PP/size.patch" --predict fail_rate:down --direction loosen >/dev/null; r4=$?
if [ "$r1" = 2 ] && [ "$r2" = 2 ] && [ "$r3" = 2 ] && [ "$n1" = 1 ] && [ "$r4" = 0 ] && [ "$(nat)" = 2 ]; then
  ok "(il-17) propose classifies targets: loosen needs openSurfaces, closed refused"
else bad "(il-17) propose classifies targets: loosen needs openSurfaces, closed refused"; fi

pl propose 1 --patch "$PP/rev.patch" --predict escaped_rate:down >/dev/null
RID="$(jq -r '.problems[0].attempts[] | select(.targets[0]=="agents/reviewer.md") | .id' "$LP")"
SID="$(jq -r '.problems[0].attempts[0].id' "$LP")"
pl heldout "$RID" --replay maybe >/dev/null; r1=$?
pl heldout "$RID" --replay pass >/dev/null; r2=$?
if [ "$(jq -c '.problems[0].attempts[] | select(.id=="'"$RID"'") | [.heldout_required,.heldout_replay]' "$LP")" = '[true,"pass"]' ] \
  && [ "$(jq -c '.problems[0].attempts[] | select(.id=="'"$SID"'") | .heldout_required' "$LP")" = false ] && [ "$r1" = 2 ] && [ "$r2" = 0 ]; then
  ok "(il-18) heldout_required follows D6 paths and heldout stores the replay"
else bad "(il-18) heldout_required follows D6 paths and heldout stores the replay"; fi

pl decide "$SID" reject >/dev/null; r1=$?
pl decide "$SID" amend --reason why >/dev/null; r2=$?
pl decide "$SID" reject --reason "$(printf 'x%.0s' $(seq 1 201))" >/dev/null; r3=$?
pl decide "$SID" reject --reason "too loose" >/dev/null; r4=$?
if [ "$r1" = 2 ] && [ "$r2" = 2 ] && [ "$r3" = 2 ] && [ "$r4" = 0 ] \
  && [ "$(jq -c '.problems[0].attempts[0] | [.status,.reason]' "$LP")" = '["rejected","too loose"]' ]; then
  ok "(il-19) decide needs --reason to reject and --patch to amend"
else bad "(il-19) decide needs --reason to reject and --patch to amend"; fi

pl propose 1 --patch "$PP/cx.patch" --predict fail_rate:down >/dev/null; r1=$?
pl propose 1 --patch "$PP/cx.patch" --predict fail_rate:down --project-specific >/dev/null; r2=$?
pl propose 1 --patch "$PP/ax.patch" --predict fail_rate:down >/dev/null
if [ "$r1" = 2 ] && [ "$r2" = 0 ] \
  && [ "$(jq -r '.problems[0].attempts[] | select(.targets[0]==".claude/agents/x.md") | .intended_divergence' "$LP")" = .claude/agents/x.md ] \
  && [ "$(jq -c '.problems[0].attempts[] | select(.targets[0]=="agents/x.md") | .intended_divergence' "$LP")" = null ]; then
  ok "(il-20) .claude targets need --project-specific and record the divergence"
else bad "(il-20) .claude targets need --project-specific and record the divergence"; fi

pl decide "$SID" amend --reason "narrower" --patch "$PP/skill.patch" >/dev/null; r1=$?
pl decide "$SID" approve >/dev/null; pl collect >/dev/null; pl gates >/dev/null
if [ "$r1" = 0 ] && [ -z "$(git -C "${PR:?}" status --porcelain -- . ':!.claude/improvement-ledger')" ] \
  && [ "$(cat "${PR:?}/skills/x/SKILL.md")" = base ] && [ "$(cat "${PR:?}/agents/reviewer.md")" = base ]; then
  ok "(il-21) no subcommand changes the tracked tree"
else bad "(il-21) no subcommand changes the tracked tree"; fi

RR="$(mktemp -d "$T/rr.XXXX")"
RL="${RR:?}/.claude/improvement-ledger"
git -C "${RR:?}" init -q
echo base > "${RR:?}/a.txt"; echo base > "${RR:?}/b.txt"
git -C "${RR:?}" add -A; git -C "${RR:?}" -c user.name=t -c user.email=t@t commit -q -m base
mkdir -p "$RL/proposals"
echo changed >> "${RR:?}/a.txt"; git -C "${RR:?}" diff -- a.txt > "$RL/proposals/1-1.patch"
echo changed >> "${RR:?}/b.txt"; git -C "${RR:?}" diff -- b.txt > "$RL/proposals/1-2.patch"; git -C "${RR:?}" checkout -q -- b.txt
rr() { (cd "${RR:?}" && node "$IL" rescore "$@" 2>&1); }
# mksig <baseline fails> <after fails> <n after> <baseline escapes> <after escapes>
mksig() {
  jq -nc --argjson bf "$1" --argjson af "$2" --argjson n "$3" --argjson be "$4" --argjson ae "$5" '
    def p: tostring | if length < 2 then "0" + . else . end;
    def u($id; $ts; $f; $e): {id: $id, first_ts: $ts, fail_blocks: (if $f then 1 else 0 end), fail_classes: [], refutation: {confirmed: 0, refuted: 0, uncertain: 0}, escaped: (if $e then 1 else 0 end)};
    {ts: "2026-04-01T00:00:00Z", units: ([range(0; 20) | u("b\(.)"; "2026-01-01T00:00:\(. | p)Z"; . < $bf; . < $be)] + [range(0; $n) | u("a\(.)"; "2026-03-01T00:00:\(. | p)Z"; . < $af; . < $ae)])}' > "$RL/signals.jsonl"
}
# mkled <status> <heldout_required> [heldout_replay]
mkled() {
  jq -nc --arg s "$1" --argjson h "$2" --arg r "${3:-}" '{next_id: 2, aliases: {}, problems: [{id: 1, name: "p", attempts: [{id: "1-1", status: $s, applied_ts: "2026-02-01T00:00:00Z", predicted: "fail_rate:down:20", heldout_required: $h} + (if $r == "" then {} else {heldout_replay: $r} end), {id: "1-2", status: "approved", predicted: "fail_rate:down:20", heldout_required: false}]}]}' > "$RL/ledger.json"
}
verdict() { jq -r '.problems[0].attempts[0].observed.verdict' "$RL/ledger.json"; }

mksig 12 8 20 0 0; mkled approved false
sha="$(git -C "${RR:?}" hash-object "${RR:?}/a.txt" "${RR:?}/b.txt" | tr '\n' ' ')"
rr >/dev/null
if [ "$(jq -r '.problems[0].attempts[0].status' "$RL/ledger.json")" = applied ] && [ "$(jq -r '.problems[0].attempts[0].applied_ts | type' "$RL/ledger.json")" = string ] \
  && [ "$(jq -r '.problems[0].attempts[1].status' "$RL/ledger.json")" = approved ] \
  && [ "$(git -C "${RR:?}" hash-object "${RR:?}/a.txt" "${RR:?}/b.txt" | tr '\n' ' ')" = "$sha" ]; then
  ok "(il-22) rescore marks a reverse-applying patch applied and leaves the target alone"
else bad "(il-22) rescore marks a reverse-applying patch applied and leaves the target alone"; fi

res=""
for c in "8 20 worked" "11 20 no_change" "16 20 worse" "8 3 inconclusive"; do
  set -- $c; mksig 12 "$1" "$2" 0 0; mkled applied false; rr >/dev/null; res="$res $(verdict)"
done
if [ "$res" = " worked no_change worse inconclusive" ]; then ok "(il-23) rescore verdicts follow the 10% band and the window"
else bad "(il-23) rescore verdicts follow the 10% band and the window (got:$res)"; fi

mksig 12 8 20 0 2; mkled applied true; rr >/dev/null; v1="$(verdict)"
mksig 12 8 20 0 0; mkled applied true fail; rr >/dev/null; v2="$(verdict)"
mksig 12 8 20 0 0; mkled applied true pass; rr >/dev/null; v3="$(verdict)"
if [ "$v1" = worse ] && [ "$v2" = worse ] && [ "$v3" = worked ]; then ok "(il-24) rescore holds a held-out attempt to escaped_rate and the replay"
else bad "(il-24) rescore holds a held-out attempt to escaped_rate and the replay (got: $v1 $v2 $v3)"; fi

fm="$ROOT/agents/improvement-optimizer.md"
if [ "$(sed -n '/^---$/,/^---$/p' "$fm" | grep -E '^tools:')" = "tools: Read, Grep, Glob" ] && sed -n '/^---$/,/^---$/p' "$fm" | grep -qx 'model: sonnet' \
  && ! sed -n '/^---$/,/^---$/p' "$fm" | grep -q '^memory:'; then
  ok "(il-25) the optimizer persona has read-only tools, model sonnet and no memory field"
else bad "(il-25) the optimizer persona has read-only tools, model sonnet and no memory field"; fi

DG="$(mktemp -d)"; mkdir -p "$DG/.claude/improvement-ledger"
jq -nc '{next_id: 2, aliases: {}, problems: [{id: 1, name: "p", attempts: [range(1; 41) | {id: "1-\(.)", ts: "2026-03-01T00:00:\(if . < 10 then "0\(.)" else "\(.)" end)Z", status: "rejected", reason: ("churn " * 30), predicted: "fail_rate:down:20"}]}]}' > "$DG/.claude/improvement-ledger/ledger.json"
small="$(cd "$DG" && node "$IL" digest --max-bytes 4000 2>&1)"
big="$(cd "$DG" && node "$IL" digest --max-bytes 100000 2>&1)"
k="$(tail -n 1 <<<"$small" | sed -n 's/^truncated: \([0-9][0-9]*\) attempts$/\1/p')"
if [ "$(wc -c <<<"$small")" -le 4000 ] && [ -n "$k" ] && [ "$k" -gt 0 ] && ! grep -q '^truncated:' <<<"$big" && grep -q '^1-40 ' <<<"$big"; then
  ok "(il-26) digest honours --max-bytes and ends a cut with truncated: <k> attempts"
else bad "(il-26) digest honours --max-bytes and ends a cut with truncated: <k> attempts (k=$k)"; fi
rm -rf "$DG"

ss_run() { echo '{"hook_event_name":"SessionStart","source":"startup","session_id":"s1"}' | CLAUDE_PROJECT_DIR="$1" env -u CLAUDE_PLUGIN_ROOT bash "$ROOT/hooks/scripts/session-start.sh" 2>/dev/null | jq -r '.hookSpecificOutput.additionalContext // ""'; }
RS="$(mktemp -d)"; mkdir -p "$RS/.claude/improvement-ledger"; echo '{"pluginVersion":"0.2.0"}' > "$RS/.claude/persona-config.json"
echo 0.1.0 > "$RS/.claude/improvement-ledger/.version-seen"
o1="$(ss_run "$RS")"; seen1="$(cat "$RS/.claude/improvement-ledger/.version-seen")"; o2="$(ss_run "$RS")"
rm "$RS/.claude/improvement-ledger/.version-seen"; o3="$(ss_run "$RS")"
if grep -qF 'improvement-ledger: plugin version changed 0.1.0 -> 0.2.0' <<<"$o1" && [ "$seen1" = 0.2.0 ] \
  && ! grep -qF 'improvement-ledger:' <<<"$o2" && grep -qF 'none -> 0.2.0' <<<"$o3"; then
  ok "(il-27) session start prompts once per plugin version change"
else bad "(il-27) session start prompts once per plugin version change"; fi
rm -rf "$RS"

RN="$(mktemp -d)"; mkdir -p "$RN/.claude"; echo '{"pluginVersion":"0.2.0"}' > "$RN/.claude/persona-config.json"
on="$(ss_run "$RN")"; rc=$?
if ! grep -qF 'improvement-ledger:' <<<"$on" && [ "$rc" = 0 ] && [ ! -e "$RN/.claude/improvement-ledger" ]; then
  ok "(il-28) session start without a ledger dir stays silent and creates nothing"
else bad "(il-28) session start without a ledger dir stays silent and creates nothing"; fi
rm -rf "$RN"

out="$(cd "$T" && node "$IL" 2>&1)"
if grep -qF 'advisory <task-id> PASS|FAIL [--classes <csv>] --tier <t>' <<<"$out"; then ok "(cfl-1) top-level usage shows --classes as optional"
else bad "(cfl-1) top-level usage shows --classes as optional"; fi

CA="$(mktemp -d "$T/ca.XXXX")"; mkdir -p "${CA:?}/.claude"; echo '{"reviewGating":{"mode":"off"}}' > "$CA/.claude/persona-config.json"
e1="$(cd "$CA" && node "$IL" advisory c1 PASS --classes --tier haiku 2>&1 >/dev/null)"; r1=$?
e2="$(cd "$CA" && node "$IL" advisory c2 FAIL --classes --tier haiku 2>&1 >/dev/null)"; r2=$?
e3="$(cd "$CA" && node "$IL" advisory c3 FAIL --classes vacuous --tier --classes 2>&1 >/dev/null)"; r3=$?
if [ "$r1$r2$r3" = 222 ] && grep -qF -- '--classes needs a value' <<<"$e1" && grep -qF -- '--classes needs a value' <<<"$e2" \
  && grep -qF -- '--tier needs a value' <<<"$e3" && [ ! -e "$CA/.claude/improvement-ledger" ]; then
  ok "(cfl-2) advisory flag followed by another flag exits 2 with needs a value and writes nothing"
else bad "(cfl-2) advisory flag followed by another flag exits 2 with needs a value and writes nothing"; fi

DH="$(mktemp -d "$T/dh.XXXX")"; mkdir -p "${DH:?}/.claude/improvement-ledger"
jq -nc '{next_id: 2, aliases: {}, problems: [{id: 1, name: "p", attempts: [range(1; 41) | {id: "1-\(.)", ts: "2026-03-01T00:00:\(if . < 10 then "0\(.)" else "\(.)" end)Z", status: "rejected", reason: ("churn " * 30), predicted: "fail_rate:down:20"}]}]}' > "$DH/.claude/improvement-ledger/ledger.json"
hdr="$(printf '%s\n' 'totals: attempts=40 rejected=40' 'truncated: 40 attempts' | wc -c)"
at="$(cd "$DH" && node "$IL" digest --max-bytes "$hdr" 2>/dev/null)"; r1=$?
below="$(cd "$DH" && node "$IL" digest --max-bytes $((hdr - 1)) 2>/dev/null)"; r2=$?
if [ "$r1" = 0 ] && [ "$(wc -c <<<"$at")" -le "$hdr" ] && [ "$(tail -n 1 <<<"$at")" = 'truncated: 40 attempts' ] && [ "$r2" = 2 ] && [ -z "$below" ]; then
  ok "(cfl-3) digest --max-bytes below the header exits 2 with empty stdout"
else bad "(cfl-3) digest --max-bytes below the header exits 2 with empty stdout (r1=$r1 r2=$r2)"; fi

DR="$(mktemp -d "$T/dr.XXXX")"; mkdir -p "${DR:?}/.claude/improvement-ledger"
jq -nc '{next_id: 2, aliases: {}, problems: [{id: 1, name: "p", attempts: [{id: "1-1", status: "proposed", predicted: "fail_rate:down:20"}]}]}' > "$DR/.claude/improvement-ledger/ledger.json"
before="$(cksum < "$DR/$L")"
(cd "$DR" && node "$IL" decide 1-1 reject --reason $'two\nlines' >/dev/null 2>&1); r1=$?
(cd "$DR" && node "$IL" decide 1-1 reject --reason $'two\rlines' >/dev/null 2>&1); r2=$?
same="$(cksum < "$DR/$L")"
(cd "$DR" && node "$IL" decide 1-1 reject --reason 'one line' >/dev/null 2>&1); r3=$?
if [ "$r1$r2$r3" = 220 ] && [ "$same" = "$before" ] && [ "$(jq -r '.problems[0].attempts[0].reason' "$DR/$L")" = 'one line' ]; then
  ok "(cfl-4) decide rejects a reason holding a newline or CR and leaves the ledger unchanged"
else bad "(cfl-4) decide rejects a reason holding a newline or CR and leaves the ledger unchanged (got $r1$r2$r3)"; fi

DO="$(mktemp -d "$T/do.XXXX")"; mkdir -p "${DO:?}/.claude/improvement-ledger"
jq -nc '{next_id: 2, aliases: {}, problems: [{id: 1, name: "p", attempts: [{id: "1-1", ts: "2026-03-02T00:00:00Z"}, {id: "1-2", ts: "2026-03-03T00:00:00Z"}, {id: "1-3", ts: "2026-03-01T00:00:00Z"}] | map(. + {status: "rejected", predicted: "fail_rate:down:20"})}]}' > "$DO/.claude/improvement-ledger/ledger.json"
ord="$(cd "$DO" && node "$IL" digest 2>&1 | grep -v '^totals:' | cut -d' ' -f1 | tr '\n' ' ')"
if [ "$ord" = '1-2 1-1 1-3 ' ]; then ok "(cfl-5) digest lists attempts newest first by ts, not by id"
else bad "(cfl-5) digest lists attempts newest first by ts, not by id (got: $ord)"; fi

cfs_run() { echo '{"hook_event_name":"SessionStart","source":"startup","session_id":"s1"}' | CLAUDE_PROJECT_DIR="$1" env -u CLAUDE_PLUGIN_ROOT bash "$ROOT/hooks/scripts/session-start.sh" 2>"$2" | jq -r '.hookSpecificOutput.additionalContext // ""'; return "${PIPESTATUS[1]}"; }
cfs_fix() { CF="$(mktemp -d "$T/cf.XXXX")"; mkdir -p "${CF:?}/.claude/improvement-ledger"; echo "{\"pluginVersion\":\"$1\"}" > "$CF/.claude/persona-config.json"; CE="$CF/err"; }

cfs_fix 0.2.0
oc="$(cfs_run "$CF" "$CE")"; rc=$?
if [ "$rc" = 0 ] && grep -qF 'none -> 0.2.0' <<<"$oc" && ! grep -qF 'version-seen' "$CE"; then ok "(cfs-1) missing .version-seen: exit 0, none -> version, no stderr noise"
else bad "(cfs-1) missing .version-seen: exit 0, none -> version, no stderr noise (rc=$rc err=$(head -c 200 "$CE"))"; fi

cfs_fix '1.0 beta'
o1="$(cfs_run "$CF" "$CE")"; rc1=$?; o2="$(cfs_run "$CF" "$CE")"; rc2=$?
if [ "$rc1" = 0 ] && [ "$rc2" = 0 ] && grep -qF 'improvement-ledger:' <<<"$o1" && ! grep -qF 'improvement-ledger:' <<<"$o2"; then ok "(cfs-2) a version holding whitespace prompts once, then stays quiet"
else bad "(cfs-2) a version holding whitespace prompts once, then stays quiet (rc1=$rc1 rc2=$rc2)"; fi

cfs_fix 0.2.0; mkdir "$CF/.claude/improvement-ledger/.version-seen"
oc="$(cfs_run "$CF" "$CE")"; rc=$?
if [ "$rc" = 0 ] && grep -qF 'changed none -> 0.2.0' <<<"$oc" && ! grep -qF 'version-seen' "$CE"; then ok "(cfs-3) .version-seen a directory: exit 0, line present, no stderr noise"
else bad "(cfs-3) .version-seen a directory: exit 0, line present, no stderr noise (rc=$rc err=$(head -c 200 "$CE"))"; fi

cfs_fix 0.2.0; echo 0.1.0 > "$CF/.claude/improvement-ledger/.version-seen"; chmod 444 "$CF/.claude/improvement-ledger/.version-seen"; chmod 555 "$CF/.claude/improvement-ledger"
if [ "$(id -u)" = 0 ]; then echo "SKIP (cfs-4) running as root, directory mode is not enforced"; else
oc="$(cfs_run "$CF" "$CE")"; rc=$?; seen="$(cat "$CF/.claude/improvement-ledger/.version-seen")"
if [ "$rc" = 0 ] && grep -qF '0.1.0 -> 0.2.0' <<<"$oc" && [ "$seen" = 0.1.0 ] && ! grep -qF 'version-seen' "$CE"; then ok "(cfs-4) unwritable ledger dir: exit 0, line present, file unchanged, no stderr noise"
else bad "(cfs-4) unwritable ledger dir: exit 0, line present, file unchanged, no stderr noise (rc=$rc seen=$seen err=$(head -c 200 "$CE"))"; fi; fi
chmod 755 "$CF/.claude/improvement-ledger"

cfs_fix 0.2.0; echo 'ts unit=u1 result=fail x' > "$CF/.claude/microworld-audit.log"; mkdir "$CF/.claude/.microworld-results-reported"
cfs_run "$CF" "$CE" >/dev/null; rc=$?
if [ "$rc" = 0 ] && ! grep -qF 'results-reported' "$CE"; then ok "(cfs-5) watermark a directory: exit 0, no stderr noise"
else bad "(cfs-5) watermark a directory: exit 0, no stderr noise (rc=$rc err=$(head -c 200 "$CE"))"; fi

[ "$failures" -gt 0 ] && exit 1
exit 0
