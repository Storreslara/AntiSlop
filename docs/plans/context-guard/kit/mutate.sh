# spec-master's mutation runner. `bash mutate.sh <unit>` applies each mutation to a temp copy of context-guard,
# runs the unit's acceptance tests there, and prints the name of every test that still passes (should fail).
# Prints nothing when every mutation is caught. The repo's context-guard/ is never written.
K=docs/plans/context-guard/kit; T=$(mktemp -d)
m(){ rm -rf "$T/cg"; cp -r context-guard "$T/cg"; for f in $4; do cp "$K/$f" "$T/cg/tests/"; done; sed -i "$1" "$T/cg/hooks/$3"
  claude plugin test "$T/cg" 2>&1 | grep -qF "(pass) accept > $2" && echo "$2"; }
case "$1" in
  cg-writer) W="writer.accept.test.ts writer-fix1.accept.test.ts"
    m 's/return write($, source).catch(/return serial(() => write($, source)).catch(/' 'answered fork writes md and json, then arms last' handoff.ts "$W"
    m "s/if (!cwd) throw new Error('no project directory')//" "no project directory ('') writes nothing" handoff.ts "$W"
    m "s/serial(() => writeHandoff(\$, 'command'))/writeHandoff(\$, 'command')/" 'serial: a second write waits for the first' register.tsx "$W" ;;
  cg-handoff-doc) D=doc.accept.test.ts
    m 's/BUDGET = 9000/BUDGET = 90000/' 'fitBudget keeps the JSON within BUDGET and Goal and Next step whole' doc.ts $D
    m 's/SUMMARY_CAP = 6000/SUMMARY_CAP = 60000/' 'a summary over 6000 characters degrades' doc.ts $D
    m "s/\['aws-key', \/AKIA\[0-9A-Z\]{16}\/g\], *//" 'scrub redacts every listed secret pattern' doc.ts $D
    m 's/\[not found in git\]/[nf]/g' 'a cited sha git does not know is flagged, a known one is not' handoff.ts $D
    m 's/parseSummary(scrub(text))/parseSummary(text)/' 'secrets in the summary reach neither file' handoff.ts $D
    m 's/JSON.stringify(doc)/JSON.stringify(doc, null, 2)/' 'the written JSON is minified, valid and within budget' handoff.ts $D ;;
  cg-button) B=button.accept.test.tsx
    m 's/busy = true/busy = false/' 'a second press while busy toasts and does not write twice' press.ts $B
    m "s#'/clear'#'/nope'#" 'a clear that throws falls back to filling /clear' press.ts $B
    m 's/if (d.isWorking())/if (false)/' 'press 1 during a turn only toasts' press.ts $B
    m 's/if (!r.ok)/if (false)/' 'a failed write toasts the reason and does not clear' press.ts $B ;;
  *) echo "unknown unit $1"; exit 2 ;;
esac
# Every mutant caught leaves stdout empty; never leak the last `&&` status.
exit 0
