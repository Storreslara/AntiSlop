Unit: sp-route

## Objective
Plan U2 of `docs/plans/2026-11-19-swarm-parallel.md` plus:
- After sp-flags (`unit=` line, entry edit).
- The entry sets `dispatch_unit` from the first non-blank `Unit: <id>` line; core reads `${dispatch_unit:-}` (caller contract); adapters never do.
- Match ` unit=X` at line end.
- `flag <defer|skip> --unit <id> <reason>` (args 2-3); bad id exits 2; no match: `flags=0`, exit 1, nothing created.
- No charclass pinned by state-access-constraints 2a/2b, no new `source`.

Cases in `tests/swarm-route.test.sh` above `failures > 0`:
- (sr-1) `unit=u1` flag: gated `Unit: u1` exits 2
- (sr-2) `unit=u10` flag: gated `Unit: u1` exits 0
- (sr-3) unit-less flag blocks `Unit: u2`; a `Unit:`-less one by `unit=u1`
- (sr-4) reviewer `Unit: u1` marks u1's and unit-less flags, not u2's; no `Unit:` marks all
- (sr-5) `unit=u1` under `defer:`: blocks `Unit: u1`, not `Unit: u2`

(ub-unit) `--unit u1` rewrites only u1's flag (`flags=1`), not u10's or unit-less; `--unit u9` exits 1. One `[Unreleased]` bullet naming `sp-route`, no `c41_pattern` phrase.

## Depends on
- sp-flags

## Tests that must stay green
Criterion 3's suites; edit none.

## Affected files
- `hooks/scripts/reviewer-route-gate.sh`
- `hooks/scripts/lib/reviewer-route-gate-core.sh`
- `adapters/codex/hooks/scripts/lib/reviewer-route-gate-core.sh`
- `adapters/cursor/hooks/scripts/lib/reviewer-route-gate-core.sh`
- `bin/unit-bookkeeping.sh`
- `.claude/hooks/scripts/reviewer-route-gate.sh`
- `.claude/hooks/scripts/lib/reviewer-route-gate-core.sh`
- `.claude/bin/unit-bookkeeping.sh`
- `.claude/persona-config.json`
- `tests/swarm-route.test.sh`
- `tests/unit-bookkeeping.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/scripts/lib/stop-gate-core.sh`, `hooks/scripts/dispatch-hygiene.sh`

## Acceptance criteria
1. run: `o=$(bash tests/swarm-route.test.sh 2>&1); r=$?; grep -oE '^OK +\(sr-[1-5]\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `5`
   mutation: drop the unit filter → (sr-2) FAIL.
2. run: `o=$(bash tests/unit-bookkeeping.test.sh 2>&1) && grep -cm1 -E '^OK +\(ub-unit\)' <<<"$o"; grep -c 'bash tests/swarm-route.test.sh' tests/validate.sh`
   exit: 0
   stdout: `1` then `1`
   mutation: rewrite all → `1` only; unregistered → `0` last, exit 1.
3. run: `for t in agent-identity-namespace review-gating-off reviewer-route-gate-caller scope-libs state-access-constraints stop-gate bin-helpers-scaffold harness-integrity-gate; do bash tests/$t.test.sh >&/dev/null || echo $t; done; node tests/cli-hook-propagation.test.js >&/dev/null || echo cli` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
4. run: `for f in hooks/scripts/{reviewer-route-gate,lib/reviewer-route-gate-core} bin/unit-bookkeeping; do cmp {,.claude/}$f.sh || exit; done; node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude adapters ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
