Unit: sp-stamp

## Objective
Plan U3 of `docs/plans/2026-11-19-swarm-parallel.md` plus:
- After sp-flags passes: it reads its `writer_unit`; both edit `stop-gate-core.sh`.
- `dispatch-hygiene.sh` parses the unit as its lane record does, still touches the global stamp, and also `.writer-dispatch-stamp.<unit>` in the same EXIT trap, only on exit 0.
- The per-unit check reads only `reviewed/<writer_unit>.{pass,fail,blocked}`; keep the global loop and its `reviewed/*.blocked` text (D9).
- Rewrite the stamp's rule-6 header comment (l2-sg2) for both paths.
- No charclass pinned by state-access-constraints 2a/2b, no new `source`.

Cases in `tests/swarm-stamp.test.sh` above `failures > 0`; stops run `hooks/scripts/stop-gate.sh` with a lane record (as `tests/swarm-flags.test.sh`):
- (ss-1) an allowed gated `Unit: u1` dispatch touches `.writer-dispatch-stamp.u1` and the global stamp; a refused one neither; no `Unit:` only the global
- (ss-2) writer u2 with its stamp: a newer `u1.pass` does not trip its stop
- (ss-3) writer u2 with its stamp: a newer `u2.fail` trips it
- (ss-4) writer u2, no `.writer-dispatch-stamp.u2`: a newer `u1.pass` trips it (global check)

One `[Unreleased]` bullet naming `sp-stamp`, no `c41_pattern` phrase.

## Depends on
- sp-flags

## Tests that must stay green
Criterion 3's suites; edit none.

## Affected files
- `hooks/scripts/dispatch-hygiene.sh`
- `hooks/scripts/lib/stop-gate-core.sh`
- `adapters/codex/hooks/scripts/lib/stop-gate-core.sh`
- `adapters/cursor/hooks/scripts/lib/stop-gate-core.sh`
- `.claude/hooks/scripts/dispatch-hygiene.sh`
- `.claude/hooks/scripts/lib/stop-gate-core.sh`
- `.claude/persona-config.json`
- `tests/swarm-stamp.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/scripts/stop-gate.sh`, `hooks/scripts/lib/reviewer-route-gate-core.sh`, `bin/unit-bookkeeping.sh`

## Acceptance criteria
1. run: `o=$(bash tests/swarm-stamp.test.sh 2>&1); r=$?; grep -oE '^OK +\(ss-[1-4]\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `4`
   mutation: compare every unit's markers → (ss-2) FAIL; no per-unit touch → (ss-1) FAIL.
2. run: `grep -c 'bash tests/swarm-stamp.test.sh' tests/validate.sh`
   exit: 0
   stdout: `1`
   mutation: unregistered → `0`, exit 1.
3. run: `for t in abtest-blind adapter-stop-gate-parity dispatch-hygiene review-gating-off reviewer-route-gate-caller self-report-tally state-access-constraints state-distinctions-manifest stop-gate swarm-flags writer-scope-gate harness-integrity-gate; do bash tests/$t.test.sh >&/dev/null || echo $t; done; node tests/cli-hook-propagation.test.js >&/dev/null || echo cli` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
4. run: `for f in hooks/scripts/{dispatch-hygiene,lib/stop-gate-core}.sh; do cmp $f .claude/$f || exit; done; node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude adapters ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
