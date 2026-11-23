# spec-master's mutation runner. `bash mutate.sh <unit>` applies each mutation to a temp copy of context-guard,
# runs the unit's acceptance tests there, and prints the name of every test that still passes (should fail).
# Prints nothing when every mutation is caught; prints `no-change: <name>` when a mutation's target text is absent. The repo's context-guard/ is never written.
K=docs/plans/context-guard/kit; T=$(mktemp -d)
m(){ rm -rf "$T/cg"; cp -r context-guard "$T/cg"; for f in $4; do cp "$K/$f" "$T/cg/tests/"; done; sed -i "$1" "$T/cg/hooks/$3"
  # A mutation that changes nothing means the prescribed code shape is missing: report it, do not run.
  if cmp -s "context-guard/hooks/$3" "$T/cg/hooks/$3"; then echo "no-change: $2"; return; fi
  claude plugin test "$T/cg" 2>&1 | grep -qF "(pass) accept > $2" && echo "$2"; }
case "$1" in
  cg-writer) W="writer.accept.test.ts writer-fix1.accept.test.ts"
    m 's/return write($, source).catch(/return serial(() => write($, source)).catch(/' 'answered fork writes md and json, then arms last' handoff.ts "$W"
    m "s/if (!cwd) throw new Error('no project directory')//" "no project directory ('') writes nothing" handoff.ts "$W"
    m "s/serial(() => writeHandoff(\$, 'command'))/writeHandoff(\$, 'command')/" 'serial: a second write waits for the first' register.tsx "$W" ;;
  cg-handoff-doc) D="doc.accept.test.ts doc-fix1.accept.test.ts"
    m 's/BUDGET = 9000/BUDGET = 90000/' 'fitBudget keeps the JSON within BUDGET and Goal and Next step whole' doc.ts "$D"
    m 's/SUMMARY_CAP = 6000/SUMMARY_CAP = 60000/' 'a summary over 6000 characters degrades' doc.ts "$D"
    m "s/\['aws-key', \/AKIA\[0-9A-Z\]{16}\/g\], *//" 'scrub redacts every listed secret pattern' doc.ts "$D"
    m "s/NOT_FOUND = ' \[not found in git\]'/NOT_FOUND = ' [nf]'/" 'a cited sha git does not know is flagged, a known one is not' doc.ts "$D"
    m 's/parseSummary(scrub(text))/parseSummary(text)/' 'secrets in the summary reach neither file' handoff.ts "$D"
    m 's/JSON.stringify(doc)/JSON.stringify(doc, null, 2)/' 'the written JSON is minified, valid and within budget' handoff.ts "$D"
    m 's/=> `unknown (${reason})`/=> `none`/' 'a failed git status is unknown, not none' doc.ts "$D"
    m "/\['url-credentials',/d" 'scrub removes the reviewed secret shapes and keeps the text around them' doc.ts "$D"
    m "s/if (typeof v === 'string') return scrub(v)/if (typeof v === 'string') return v/" 'facts are scrubbed too' doc.ts "$D"
    m 's/GOAL_CAP = 600/GOAL_CAP = 6000/' 'Goal over 600 and Next step over 1500 are truncated with a warning' doc.ts "$D"
    m 's/UNITS_SHOWN = 10/UNITS_SHOWN = 100/' 'the worst case stays within 9000 characters and the facts within 3200' doc.ts "$D"
    m "s/^export const passWins = .*$/export const passWins = (p: string, f: string): boolean => p !== ''/" 'a newer .fail than the .pass is conflicting, and a newer .pass is PASS' doc.ts "$D" ;;
  cg-handoff-doc-fix2) D="doc-fix2.accept.test.ts markers.fixture.ts"
    m 's/^const failRe = .*$/const failRe = (id: string): RegExp => new RegExp(`^FAIL ${esc(id)} (${TS})`, "gm")/' 'a header-shaped body line for another id is ignored' doc.ts "$D"
    m 's/xs\.sort(.*)\.pop()/xs.pop()/' 'a newer real FAIL header after an older .pass is conflicting; the greatest timestamp decides' doc.ts "$D"
    m 's/esc(id)/"\\\\S+"/g' 'a header-shaped body line for another id is ignored' doc.ts "$D"
    m 's/esc(id)/"\\\\S+"/g' 'a .pass whose line 1 is not its header, or names another id, is unknown, not open' doc.ts "$D"
    m 's/const first = text\.split(.*$/const first = text.split("\\n").find(l => l.startsWith("PASS ")) ?? ""/' 'a .pass whose line 1 is not its header, or names another id, is unknown, not open' doc.ts "$D"
    m 's/^const POINTER = .*$/const POINTER = \/()plan=(\\S+) unit=(\\S+)\//' 'an active-spec that is not one session= plan= unit= line is unknown, and a valid one keeps its session' doc.ts "$D" ;;
  cg-doc-status) D="doc-status.accept.test.ts markers-status.fixture.ts"
    m 's/if (pass\.includes(f)) return/if (false) return/' 'real markers: a .pass naming the FAIL it fixed is PASS; a newer FAIL it does not name is conflicting' doc.ts "$D"
    m "s/return \[id, CONFLICT(id), ''\]/return [id, 'FAIL', '']/" 'pass-then-fail without a citation is conflicting; fail-then-pass is PASS; fail only is FAIL' doc.ts "$D"
    m 's/^const realTs = .*$/const realTs = (t: string): boolean => true/' 'impossible timestamps are not headers' doc.ts "$D"
    m 's/^export const commitOf = .*$/export const commitOf = (first: string): string => (first.match(\/ commit: ([0-9a-f]{7,40})\/)?.[1] ?? "").slice(0, 7)/' 'the commit is the field right after the timestamp, nowhere else' doc.ts "$D"
    m 's/^export const countKey = .*$/export const countKey = (s: string): string => s/' 'real markers: a .pass naming the FAIL it fixed is PASS; a newer FAIL it does not name is conflicting' doc.ts "$D" ;;
  cg-command-name) D="register.accept.test.tsx"
    m 's/if (!registered) return next(e)/if (false) return next(e)/' 'a refused /cg-handoff is left to whoever holds the name' register.tsx "$D"
    m "s/export const COMMAND = 'cg-handoff'/export const COMMAND = 'handoff'/" 'the handoff skill (/handoff) is never answered by context-guard' register.tsx "$D"
    m 's/await registerCommand(\$)/await $.command.register({ name: COMMAND, description: "x" })/' 'a refused registration still draws the button, runs noteStart and toasts one line' register.tsx "$D" ;;
  cg-button) B=button.accept.test.tsx
    m 's/busy = true/busy = false/' 'a second press while busy toasts and does not write twice' press.ts $B
    m "s#'/clear'#'/nope'#" 'a clear that throws falls back to filling /clear' press.ts $B
    m 's/if (d.isWorking())/if (false)/' 'press 1 during a turn only toasts' press.ts $B
    m 's/if (!r.ok)/if (false)/' 'a failed write toasts the reason and does not clear' press.ts $B ;;
  *) echo "unknown unit $1"; exit 2 ;;
esac
# Every mutant caught leaves stdout empty; never leak the last `&&` status.
exit 0
