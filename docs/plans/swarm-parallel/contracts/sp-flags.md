Unit: sp-flags

## Objective
Plan U1 of `docs/plans/2026-11-19-swarm-parallel.md` plus:
- Log to `review-dispatch.log` only on exit 0 (EXIT trap).
- Unit X's flag has a line ending exactly ` unit=X` (`defer:`/`skip:`/`review-dispatched:` may sit above).
- `writer_unit` is never `none`, empty on a miss; adapter entries set neither (core: `${writer_unit:-}`).
- No charclass pinned by state-access-constraints 2a/2b.

Cases in `tests/swarm-flags.test.sh`, above `failures > 0`:
- (sw-1) lane record → flag ends `unit=u1`; none → exactly `<utc> agent=<id>`
- (sw-2) a `Unit: u1` reviewer dispatch logs one line; none if refused or `Unit:`-less
- (sw-3) u1's reviewer stop deletes u1's and a unit-less flag, keeps `u10`'s
- (sw-4) unresolved reviewer stop deletes every flag
- (sw-5) `unit=u1` under `review-dispatched:`: kept by u2's reviewer, deleted by u1's

In `tests/self-report-tally.test.sh` replace `stop-gate-core.sh:460`. One `[Unreleased]` bullet naming `sp-flags`, no `c41_pattern` phrase.

## Tests that must stay green
Criterion 5's suites; edit only that comment.

## Affected files
- `hooks/scripts/stop-gate.sh`
- `hooks/scripts/lib/stop-gate-core.sh`
- `hooks/scripts/reviewer-route-gate.sh`
- `adapters/codex/hooks/scripts/lib/stop-gate-core.sh`
- `adapters/cursor/hooks/scripts/lib/stop-gate-core.sh`
- `.claude/hooks/scripts/stop-gate.sh`
- `.claude/hooks/scripts/lib/stop-gate-core.sh`
- `.claude/hooks/scripts/reviewer-route-gate.sh`
- `.claude/persona-config.json`
- `tests/swarm-flags.test.sh`
- `tests/validate.sh`
- `tests/self-report-tally.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/scripts/lib/reviewer-route-gate-core.sh`, `hooks/scripts/dispatch-hygiene.sh`

## Acceptance criteria
1. run: `o=$(bash tests/swarm-flags.test.sh 2>&1); r=$?; grep -oE '^OK +\(sw-[1-5]\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `5`
   mutation: clear all on any reviewer stop → (sw-3) FAIL; match line 1 only → (sw-5) FAIL.
2. run: `grep -c 'bash tests/swarm-flags.test.sh' tests/validate.sh`
   exit: 0
   stdout: `1`
   mutation: unregistered → `0`, exit 1.
3. run: `grep -c 'core.sh:460' tests/self-report-tally.test.sh || true`
   exit: 0
   stdout: `0`
   mutation: keep it → `1`.
4. run: `for f in hooks/scripts/{stop-gate,reviewer-route-gate,lib/stop-gate-core}.sh; do cmp $f .claude/$f || exit; done; node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude adapters ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `for t in adapter-stop-gate-parity agent-identity-namespace dispatch-hygiene review-gating-off reviewer-route-gate-caller self-report-tally state-access-capability-regression state-access-constraints state-distinctions-manifest stop-gate writer-scope-gate; do bash tests/$t.test.sh >&/dev/null || echo $t; done; node tests/cli-hook-propagation.test.js >&/dev/null || echo cli` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
6. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
