# spec-master's check for cg-threshold's MANUAL-ACCEPTANCE.md. Prints every missing
# section heading or phrase, one per line; prints nothing when the file is complete.
f=${1:-context-guard/MANUAL-ACCEPTANCE.md}
[ -f "$f" ] || { echo "missing $f"; exit 0; }
for h in 'Launch' 'Click (classic renderer)' 'Click (fullscreen renderer)' 'Partial-move notice' 'Interop with antislop Job 9' 'Fork round trip' 'Auto handoff at the threshold'; do
  grep -qx "## $h" "$f" || echo "$h"
done
for p in CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 '/tui fullscreen' systemMessage '--plugin-dir'; do
  grep -qF -- "$p" "$f" || echo "$p"
done
[ "$(grep -c '^Result:' "$f")" -ge 7 ] || echo results
