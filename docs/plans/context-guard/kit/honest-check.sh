# spec-master's claim check for cg-honest-docs-fix1. Prints every claim that is missing or false, one per line;
# prints nothing when the docs match the code (register.tsx, press.ts, consume-handoff.sh as of 2a0e3a0d).
d=context-guard
DESC='A "New session with handoff" button that writes a handoff document and then clears the session; /cg-handoff writes one and arms it for the next /clear without clearing, and /cg-handoff disarm cancels an armed one. On the next /clear, a SessionStart hook adds the armed handoff to the new session once, unless an antislop typed handoff is pending, which wins.'
[ "$(jq -r .description "$d/.claude-plugin/plugin.json")" = "$DESC" ] || echo "manifest: description is not the prescribed sentence"
sec(){ awk -v h="## $2" '$0==h{f=1;next} /^## /{f=0} f' "$d/$1"; }
has(){ printf '%s\n' "$3" | grep -qF -- "$2" || echo "$1: missing \"$2\""; }
hasnt(){ printf '%s\n' "$3" | grep -qF -- "$2" && echo "$1: still says \"$2\""; }
R=$(cat "$d/README.md")
has README 'without clearing' "$R"; has README 'cancels an armed one' "$R"; has README 'On the next `/clear`' "$R"
has README 'Handoff not written' "$R"; has README 'hotkey `1`' "$R"
hasnt README 'loads the handoff once in the next session' "$R"; hasnt README 'for clicks' "$R"
I=$(sec MANUAL-ACCEPTANCE.md 'Interop with antislop Job 9')
has interop '/cg-handoff' "$I"; has interop '/antislop:handoff-clear' "$I"; hasnt interop 'press the button' "$I"
F=$(sec MANUAL-ACCEPTANCE.md 'Fork round trip'); has fork 'degraded' "$F"
C=$(sec MANUAL-ACCEPTANCE.md 'Click (classic renderer)'); has classic 'record whether' "$C"
L=$(grep -F 'cg-honest-docs' "$d/CHANGELOG.md"); hasnt changelog 'say only what exists' "$L"; has changelog 'never clears' "$L"
exit 0
