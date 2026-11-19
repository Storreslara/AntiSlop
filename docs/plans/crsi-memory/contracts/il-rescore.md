Unit: il-rescore

## Objective
Plan U7, D5-D6. Add `rescore [--project <dir>]` to `bin/improvement-ledger.js`. It reads the last `signals.jsonl` line (none: print `rescore: no signals`, exit 0) and updates `ledger.json`:
- Detect: an `approved` attempt whose `proposals/<id>.patch` passes `git apply --check -R` in the project becomes `applied` with `applied_ts` (now); otherwise it stays `approved`. Never write a tracked file.
- Score every `applied` attempt. Units sort by `first_ts`. Baseline: the last `window` units before `applied_ts`; after: the first `window` units at or after it.
- Metrics over a unit set: `fail_rate` (share with `fail_blocks`>0), `cap_hit_rate` (`fail_blocks`>=2), `class:<n>` (share whose `fail_classes` has n), `refuted_rate` (refuted / all refutation counts, 0 when none), `escaped_rate` (share with an escaped fix, via `collect`'s `escaped_defects` logic, per unit).
- Verdict: fewer than `window` after units: `inconclusive`; `|after-baseline| < 0.10*baseline` or equal: `no_change`; moved in `predicted.direction`: `worked`; else `worse`.
- `heldout_required`: `worse` if `escaped_rate` rose or `heldout_replay` is `fail`.
- Store `observed: {baseline, after, n_after, verdict, ts}`; print `<attempt-id> <verdict>` per scored attempt.

Cases above `failures > 0`, fixture git repo, synthetic `signals.jsonl`:
- `(il-22)` patch reverse-applies: `applied`; not applied: `approved`; target byte-identical after
- `(il-23)` `fail_rate:down:20`, baseline 12/20: after 8/20 `worked`, 11/20 `no_change`, 16/20 `worse`, 3 units `inconclusive`
- `(il-24)` held-out attempt, `fail_rate` 12/20 to 8/20 but `escaped_rate` 0/20 to 2/20: `worse`; same rates, no escapes, `heldout_replay: fail`: `worse`

One `[Unreleased]` bullet: `il-rescore`.

## Retrieval
No tracker issue. Plan U7 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), via `--update --force-render` only

## Do NOT touch
- `bin/cli.js`, `bin/outcome-classes.js`, `tests/validate.sh`, `hooks/`, `agents/`, `templates/`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-2[2-4]\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   stdout: `3`, exit 0
   mutation: FAILs case n: forward `--check` for `-R` (22), band 0.50 so 8/20 is `no_change` (23), band 0 so 11/20 is `worked` (23), no held-out rule (24).
2. run: `grep -nE "['\"]apply['\"]" bin/improvement-ledger.js | grep -v -- '--check' | wc -l | tr -d ' '`
   stdout: `0`, exit 0
   mutation: add `execFileSync('git', ['apply', p])` → `1`.
3. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-9]|2[01])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   stdout: `19`, exit 0
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
