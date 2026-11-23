# spec-master's check for cg-button's MANUAL-ACCEPTANCE.md. Prints every missing
# section heading or phrase, one per line; prints nothing when the file is complete.
f=${1:-context-guard/MANUAL-ACCEPTANCE.md}
[ -f "$f" ] || { echo "missing $f"; exit 0; }
for h in 'Launch' 'Click (classic renderer)' 'Click (fullscreen renderer)' 'Hotkey 1 from an empty prompt' 'Partial-move notice' 'Interop with antislop Job 9' 'Fork round trip' 'Handoff quality'; do
  grep -qx "## $h" "$f" || echo "$h"
done
for p in CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 '/tui fullscreen' systemMessage '--plugin-dir' 'handoff-example.md'; do
  grep -qF -- "$p" "$f" || echo "$p"
done
[ "$(grep -c '^Result:' "$f")" -ge 8 ] || echo results
