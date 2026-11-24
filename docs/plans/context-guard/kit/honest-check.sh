# spec-master's claim check for the context-guard docs (cg-honest-docs-fix1, extended for cg-newest-wins).
# Prints every claim that is missing or false, one per line; prints nothing when the docs match the code
# (register.tsx, press.ts, handoff.ts setAsideNext, consume-handoff.sh). The manifest description is pinned
# exactly; README and MANUAL are checked clause by clause (required facts and forbidden false words), so a
# correct paraphrase that keeps the facts passes.
d=context-guard
DESC='A "New session with handoff" button that writes a handoff document and then clears the session; /cg-handoff writes one and arms it for the next /clear without clearing, and /cg-handoff disarm cancels an armed one. On the next /clear, a SessionStart hook adds the handoff it armed to the new session once. The newest handoff wins: each write sets a pending .claude/handoff/next.md aside, and a next.md written later wins over it.'
[ "$(jq -r .description "$d/.claude-plugin/plugin.json")" = "$DESC" ] || echo "manifest: description is not the prescribed sentence"
sec(){ awk -v h="## $2" '$0==h{f=1;next} /^## /{f=0} f' "$d/$1"; }
para(){ awk -v RS= -v k="$2" 'index($0,k){print; exit}' "$d/$1"; }
has(){ printf '%s\n' "$3" | grep -qiF -- "$2" || echo "$1: missing \"$2\""; }
hasnt(){ printf '%s\n' "$3" | grep -qiE -- "$2" && echo "$1: says /$2/"; }
B=$(para README.md 'New session with handoff" button')
for p in 'hotkey `1`' 'then clears the session' 'Handoff not written' 'not cleared' 'press Enter'; do has button "$p" "$B"; done
hasnt button 'anyway|always' "$B"
C=$(para README.md '`/cg-handoff` writes')
for p in 'without clearing' 'disarm' 'disarmed/' 'once' 'newest' 'aside' 'written later'; do has command "$p" "$C"; done
hasnt command 'clears the session|and clears|always|delet|which wins|is pending, wins' "$C"
R=$(cat "$d/README.md"); has README 'unproven' "$R"; hasnt README 'for clicks' "$R"
I=$(sec MANUAL-ACCEPTANCE.md 'Interop with antislop Job 9')
printf '%s\n' "$I" | grep -qE '/antislop:handoff-clear.*/cg-handoff.*`/clear`' || echo "interop: no step running /antislop:handoff-clear, then /cg-handoff, then /clear"
printf '%s\n' "$I" | grep -qE '/cg-handoff.*/antislop:handoff-clear.*`/clear`' || echo "interop: no step running /cg-handoff, then /antislop:handoff-clear, then /clear"
for p in 'superseded/' 'context-guard handoff loads' 'typed handoff loads'; do has interop "$p" "$I"; done
F=$(sec MANUAL-ACCEPTANCE.md 'Fork round trip'); has fork 'degraded' "$F"
K=$(sec MANUAL-ACCEPTANCE.md 'Click (classic renderer)'); has classic 'record whether' "$K"; has classic 'Wait for the turn to finish' "$K"
L=$(grep -F 'cg-newest-wins' "$d/CHANGELOG.md"); has changelog 'newest' "$L"
hasnt changelog 'say only what exists|also clears|cg-handoff[^.;]*clears the session' "$(grep -E 'cg-honest-docs|cg-newest-wins' "$d/CHANGELOG.md")"
r=$(grep -m1 '^cd /home/sebas/AntiSlop && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude ' "$d/README.md")
[ -n "$r" ] && sec MANUAL-ACCEPTANCE.md Launch | grep -qF "\`$r\`" || echo "manual: Launch step is not the README launch line"
exit 0
