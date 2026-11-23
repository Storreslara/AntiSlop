Unit: cg-consume-harden

## Objective
Plan `2026-11-23-context-guard` (owner, cg-consume PASS note). In `context-guard/hooks/consume-handoff.sh`:
1. Symlinks: exit 0, reading and writing nothing, if the store dir, `armed`, the JSON, the md or the `consumed/`/`superseded/` target is a symlink; each guard is `[ -L "<path>" ] && exit 0` before the path is used.
2. Partial move (JSON moved, md move failed): load nothing; empty `armed`; print one JSON object `{"systemMessage":"context-guard: handoff <gen> was not loaded (partial archive); files under <store>"}` (shown to the user, not the model: 2.1.330 hook schema). A normal load prints none.
Add the `ck` checks criterion 6 names to `context-guard/tests/consume-handoff.test.sh`. One `context-guard/CHANGELOG.md` bullet `cg-consume-harden`. Commit before criterion 7.

## Depends on
- cg-consume

## Affected files
- `context-guard/hooks/consume-handoff.sh`
- `context-guard/tests/consume-handoff.test.sh`
- `context-guard/CHANGELOG.md`

## Do NOT touch
- `hooks/`, `docs/plans/`

## Acceptance criteria
Runs source spec-master's `docs/plans/context-guard/hf.sh`; criterion 7's interop test keeps one load per `/clear`.
1. run: `. docs/plans/context-guard/hf.sh; arm g1 CG-7; rm $ST/armed; ln -s $OA $ST/armed; cg clear; echo rc=$rc; cat $OA; grep -c CG-7 $P/out || true`
   exit: 0
   stdout: `rc=0` then `g1` then `0`
   mutation: no `armed` guard → `$OA` truncated.
2. run: `. docs/plans/context-guard/hf.sh; arm g1 CG-7; ln -sf $O $ST/handoff-g1.json; cg clear; echo rc=$rc; grep -c OUT-9 $P/out || true`
   exit: 0
   stdout: `rc=0` then `0`
3. run: `. docs/plans/context-guard/hf.sh; arm g1 CG-7; ln -sf $O $ST/handoff-g1.md; cg clear; grep -c CG-7 $P/out || true; D=$(mktemp -d); scen armed-only; ln -s $D $ST/consumed; cg clear; ls $D | wc -l`
   exit: 0
   stdout: `0` then `0`
4. run: `. docs/plans/context-guard/hf.sh; arm g1 CG-7; cg clear $MDF; echo rc=$rc; notice | grep -c '^context-guard: handoff g1 was not loaded'; grep -c CG-7 $P/out || true; : > $P/out; cg clear; notice | grep -c . || true`
   exit: 0
   stdout: `rc=0` then `1` then `0` then `0`
   mutation: no notice → second line `0`.
5. run: `. docs/plans/context-guard/hf.sh; arm g1 CG-7; cg clear; grep -c CG-7 $P/out; notice | grep -c . || true`
   exit: 0
   stdout: `1` then `0`
6. run: `T=$(mktemp -d); m(){ sed "$1" context-guard/hooks/consume-handoff.sh > $T/h.sh; CG_HOOK=$T/h.sh bash context-guard/tests/consume-handoff.test.sh 2>/dev/null | grep -qF "FAIL $2" || echo "$2"; }; for n in symlink-armed-target symlink-json-none symlink-md-none symlink-consumed-none; do m 's/\[ -L /[ -L_x /g' $n; done; m 's/systemMessage/xMessage/' partial-notice; bash context-guard/tests/consume-handoff.test.sh >/dev/null 2>&1 || echo suite`
   exit: 0
   stdout: empty
   mutation: each `m` line; a check that stays green prints its name.
7. run: `bash context-guard/tests/interop.test.sh >/dev/null 2>&1 || echo interop; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
