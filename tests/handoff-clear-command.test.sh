#!/usr/bin/env bash
# commands/handoff-clear.md: frontmatter, handoff headings, path, and the /clear instruction.
cd "$(dirname "$0")/.."
fail=0
f=commands/handoff-clear.md
check(){ if [ "$2" = "$3" ]; then echo "OK   $1"; else echo "FAIL $1 (got $2, want $3)"; fail=1; fi; }
has(){ grep -qF -- "$1" "$f" && echo 1 || echo 0; }

check "frontmatter keys" "$(awk 'NR==1&&$0=="---"{s=1;next} s&&$0=="---"{exit} s' "$f" | grep -cE '^(description: .+|disable-model-invocation: true)$')" 2
for h in '## Work completed' '## Open items' '## Blockers and bugs' '## Next step' '.claude/handoff/next.md' '/clear'; do
  check "names $h" "$(has "$h")" 1
done
check "says it cannot run /clear" "$(grep -ciE 'cannot (run|invoke) .?/clear|do not run .?/clear' "$f" || true)" 1
exit $fail
