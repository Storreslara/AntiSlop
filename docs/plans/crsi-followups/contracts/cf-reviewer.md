Unit: cf-reviewer

## Objective
Plan unit `cf-reviewer` (F1, Decision 3). In `agents/reviewer.md`, the review-gating `off` bullet tells the reviewer to run `node .claude/bin/improvement-ledger.js advisory <task-id> <verdict> ...`, but `advisory` takes only PASS or FAIL and exits 2 on INSUFFICIENT-CONTEXT.
- Add this sentence verbatim, on one new line, right after the line ending `(labels only; a PASS omits --classes).`, in the same bullet (criterion 1 greps it): For an INSUFFICIENT-CONTEXT verdict, skip that call: `advisory` takes only PASS or FAIL.
- Change nothing else in the file; no code change.
- One `[Unreleased]` bullet in `CHANGELOG.md` naming `cf-reviewer`, no version bump.
- Regenerate the mirror with `node bin/cli.js --update`.

Tests that read `agents/reviewer.md` or its copy (presence and absence pins): abtest-blind, abtest-arms, escalation-retired (all three modes), reviewer-route-gate-caller, reviewer-tier, improvement-ledger, prompt-diet-pins, adapter-fail-tier-pin, effort-tier-consistency, review-precheck, unit-scope-prose, fail-marker-format-parity, blast-radius, persona-prose-pins, harness-arm, unit-size, marker-verify, scope-libs, adapter-protocol-parity, orchestrator-model, adapter-skill-parity, cli-backfill, protocol-cross-references, validate. Criterion 2 runs all but validate, plus review-gating-off and harness-integrity-gate. Avoid the four `c41_pattern` phrases.

## Retrieval
No tracker issue. Plan unit `cf-reviewer` in `docs/plans/2026-11-20-crsi-followups.md`.

## Affected files
- `agents/reviewer.md`
- `CHANGELOG.md`
- `.claude/agents/reviewer.md`
- `.claude/persona-config.json`

## Do NOT touch
- `bin/`, `hooks/`, `templates/`, `adapters/`, other `agents/` files, `tests/`
- `CONTEXT.md`, `docs/`

## Acceptance criteria
1. run: `f=agents/reviewer.md; grep -c 'For an INSUFFICIENT-CONTEXT verdict, skip that call: `advisory` takes only PASS or FAIL.' $f; grep -c 'improvement-ledger.js advisory' $f; grep -c 'cf-reviewer' CHANGELOG.md; true`
   exit: 0
   stdout: `1` then `1` then `1`
   (baseline: `0`, `1`, `0`)
   mutation: omit the sentence → `0` then `1` then `1`.
2. run: `bash docs/plans/crsi-memory/criteria/il-advpass-pins.sh`
   exit: 0
   stdout: empty
   (about 70 s; green at b5a28b50)
3. run: `git diff --stat b5a28b50 -- agents/reviewer.md | tail -n 1 | grep -oE '[0-9]+ insertion'`
   exit: 0
   stdout: `1 insertion`
   mutation: also reword another line → `2 insertion`.
4. run: `node bin/cli.js --update >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'` (after last commit)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000 ms; after last commit)
   exit: 0
   stdout: empty
