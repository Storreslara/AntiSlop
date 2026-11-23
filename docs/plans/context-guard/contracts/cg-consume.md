Unit: cg-consume

## Objective
Plan `2026-11-23-context-guard` G3, G4, Decisions 2, 4, 5 (OQ2 = A, owner 2026-11-23). Replace the stub `context-guard/hooks/consume-handoff.sh`: only on `source == "clear"`; project dir `$CLAUDE_PROJECT_DIR`, else stdin `.cwd`; store `$HOME/.claude/handoffs/<key>/` (Decision 2 key). Read `armed`; empty means nothing. Yield per Decision 5 (move both generation files to `superseded/`, empty `armed`, print nothing). Else move both to `consumed/`; only if that worked, empty `armed` and print `{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"context-guard handoff (generation <gen>):\n<json>"}}`. Always exit 0. Add `context-guard/tests/consume-handoff.test.sh` and `context-guard/tests/interop.test.sh` (antislop's `hooks/scripts/session-start.sh` unchanged; temp `HOME`; exit 1 on any failure). One `context-guard/CHANGELOG.md` bullet `cg-consume`. Commit before criterion 6.

## Depends on
- cg-scaffold

## Affected files
- `context-guard/hooks/consume-handoff.sh`
- `context-guard/tests/consume-handoff.test.sh`
- `context-guard/tests/interop.test.sh`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `hooks/`, `.claude/`, `context-guard/hooks/register.tsx`, `docs/plans/`

## Acceptance criteria
Every run sources `docs/plans/context-guard/consume-fixture.sh` (committed by spec-master).
1. run: `. docs/plans/context-guard/consume-fixture.sh; arm g1 CG-7; cg clear; echo rc=$rc; grep -c CG-7 $P/out; wc -c < $ST/armed; ls $ST/consumed | wc -l`
   exit: 0
   stdout: `rc=0` then `1` then `0` then `2`
2. run: `. docs/plans/context-guard/consume-fixture.sh; arm g1 CG-7; cg startup; echo rc=$rc; cat $ST/armed; cg clear; cg clear; grep -c CG-7 $P/out`
   exit: 0
   stdout: `rc=0` then `g1` then `1`
   mutation: `armed` not emptied → `2`.
3. run: `. docs/plans/context-guard/consume-fixture.sh; X=$(mktemp -d); printf '#!/bin/sh\nexit 1\n' > $X/mv; chmod +x $X/mv; arm g1 CG-7; cg clear $X; echo rc=$rc; grep -c CG-7 $P/out || true; cat $ST/armed`
   exit: 0
   stdout: `rc=0` then `0` then `g1`
   mutation: load before the move → `1`.
4. run: `. docs/plans/context-guard/consume-fixture.sh; for o in cg-first as-first; do for c in armed-only typed-only typed-newer typed-older old-consumed; do scen $c; both $o; echo "$c $o $(loads)"; done; done | grep -vc ' 1$' || true`
   exit: 0
   stdout: `0`
   mutation: compare mtime (`-nt`) instead of ctime → `typed-older as-first` gives 2, prints `1`.
5. run: `. docs/plans/context-guard/consume-fixture.sh; scen typed-newer; both as-first; wc -c < $ST/armed; ls $ST/superseded | wc -l`
   exit: 0
   stdout: `0` then `2`
6. run: `for t in consume-handoff interop; do bash context-guard/tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
