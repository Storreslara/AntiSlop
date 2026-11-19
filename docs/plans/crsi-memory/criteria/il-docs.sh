#!/usr/bin/env bash
# il-docs AC1: claim-anchored docs check. Each claim pairs a literal in the shipped code with the same
# literal in the Loop C section of docs/self-improvement-loops.md (from `## Loop C` to the next `## `).
# Prints the number of claims that hold (0-6) on stdout, one `FAIL C<n>: ...` line per failed claim on
# stderr; exit 0 only when all six hold. Usage: bash docs/plans/crsi-memory/criteria/il-docs.sh
set -uo pipefail
R="$(git rev-parse --show-toplevel)" || exit 2
cd "$R" || exit 2
L=bin/improvement-ledger.js; O=agents/improvement-optimizer.md; C=commands/improvement-review.md
S=templates/persona-config.schema.json; D=docs/self-improvement-loops.md
sec="$(awk '/^## Loop C/{f=1;print;next} f&&/^## /{exit} f' "$D" 2>/dev/null)"
n=0
claim() { # <id> <description> <command...>: counts the claim when the command exits 0
  local id="$1" what="$2"; shift 2
  if "$@" >/dev/null 2>&1; then n=$((n+1)); else echo "FAIL $id: $what" >&2; fi
}
has() { [ -n "$sec" ] && grep -qF -- "$1" <<<"$sec"; }
c1() { # the doc carries the --help line verbatim, and it lists at least 12 subcommands
  local h; h="$(node "$L" --help 2>/dev/null | grep -m1 '^subcommands: ')" || return 1
  [ "$(wc -w <<<"${h#subcommands: }")" -ge 12 ] && [ -n "$sec" ] && grep -qxF -- "$h" <<<"$sec"
}
c2() { grep -qx 'tools: Read, Grep, Glob' "$O" && ! grep -q '^memory:' "$O" && has 'tools: Read, Grep, Glob'; }
c3() { grep -qF openSurfaces "$L" && jq -e '.properties.improvementLedger.properties.openSurfaces' "$S" \
  && has 'improvementLedger.openSurfaces'; }
c4() { grep -qF antislop-improvement-ledger "$L" && has 'improvementLedger.export' \
  && has '~/.claude/antislop-improvement-ledger/<project-id>.jsonl'; }
c5() { grep -qF escaped_defects "$L" && has 'escaped_defects' && has '^fix\(<id>\)' && has 'committer date'; }
c6() { # no `git apply` / 'apply' without --check in the three sources, at least one --check, and the claim
  local bare; bare="$(grep -hE "git apply|['\"]apply['\"]" "$L" "$O" "$C" | grep -vc -- '--check')"
  [ -f "$L" ] && [ -f "$O" ] && [ -f "$C" ] && [ "$bare" = 0 ] && grep -qF -- '--check' "$L" && has 'never applies'
}
claim C1 "Loop C lacks the exact \`node $L --help\` subcommands line" c1
claim C2 "optimizer tools line (Read, Grep, Glob, no memory:) not in code and doc" c2
claim C3 "openSurfaces key not in code, schema and doc" c3
claim C4 "export path not in code and doc" c4
claim C5 "escaped defect definition (escaped_defects, ^fix\\(<id>\\), committer date) not in code and doc" c5
claim C6 "no-apply property (only git apply --check) not in code, or 'never applies' not in doc" c6
echo "$n"
[ "$n" = 6 ]
