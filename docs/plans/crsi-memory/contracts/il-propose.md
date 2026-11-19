Unit: il-propose

## Objective
Plan U6, D5-D7. Add to `bin/improvement-ledger.js` (all take `--project <dir>`):
- `propose <problem-id> --patch <f> --predict <metric>:<up|down>[:<window>] [--direction tighten|loosen] [--project-specific]`. Metrics per D5; window default 10. The patch must pass `git apply --check`, is copied to `proposals/<id>.patch`, and appends attempt `{id, ts, targets, surface, direction, predicted, heldout_required, intended_divergence, status}`.
- Classify each target with D7's exact lists and `.claude/<p>` rule (closed exits 2). tighten-only needs `--direction`; `loosen` passes only if `.improvementLedger.openSurfaces` lists the path. `heldout_required` is true for any D6 path.
- `decide <attempt-id> approve|reject|amend`: reject and amend need `--reason` (200 bytes max); amend also needs `--patch`.
- `heldout <attempt-id> --replay pass|fail` stores `heldout_replay`.

Usage errors exit 2, write nothing. Schema gains `improvementLedger.openSurfaces` (string array, default `[]`). Cases above the `failures > 0` exit, in a fixture git repo:
- `(il-16)` no `--predict`, or `fail_rate:sideways`: exit 2
- `(il-17)` `bin/unit-size.sh` loosen: exit 2, then ok via `openSurfaces`; `bin/cli.js`: exit 2
- `(il-18)` `agents/reviewer.md` gets `heldout_required: true`, `skills/x/SKILL.md` false; `--replay maybe` exits 2
- `(il-19)` `reject` sans `--reason`, `amend` sans `--patch`: exit 2; reason stored
- `(il-20)` `.claude/agents/x.md` needs the flag (else exit 2), stores `intended_divergence`; `agents/x.md` null
- `(il-21)` after all subcommands, `git status --porcelain -- . ':!.claude/improvement-ledger'` is empty

One `[Unreleased]` bullet: `il-propose`.

## Retrieval
No tracker issue. Plan U6 in `docs/plans/2026-11-19-crsi-memory.md`.

## Affected files
- `bin/improvement-ledger.js`
- `templates/persona-config.schema.json`
- `tests/improvement-ledger.test.sh`
- `CHANGELOG.md`
- `.claude/bin/improvement-ledger.js`, `.claude/persona-config.json` (fileHashes), only via `node bin/cli.js --update --force-render`

## Do NOT touch
- `bin/cli.js`, `tests/validate.sh`, `hooks/`, `agents/`

## Acceptance criteria
1. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-(1[6-9]|2[01])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `6`
   mutation: FAILs case n: optional `--predict` (16), no classification (17), no `heldout_required` (18), optional `--reason` (19), ignored `--project-specific` (20), `git apply` sans `--check` (21).
2. run: `jq -e '.properties.improvementLedger.properties | (.openSurfaces.default == []) and (.export.type == "boolean")' templates/persona-config.schema.json`
   exit: 0
   mutation: drop `default` → exit 1.
3. run: `o=$(bash tests/improvement-ledger.test.sh 2>&1); r=$?; grep -oE '^OK +\(il-([1-9]|10|1[3-5])\)' <<<"$o" | sort -u | wc -l | tr -d ' '; exit $r`
   exit: 0
   stdout: `13`
4. run: `node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory'`
   exit: 0 (after the last commit)
