Unit: hl-spec-waves

## Objective
spec-master plans for waves by default. Runs after hl-lift: both edit persona prose that shared pin tests read, so the wave proof fails `test-read` on the pair. In `agents/spec-master.md`, in the "Plan waves" bullet, after its first sentence, add (wording exact, line breaks free):
"Default to wave-friendly units: give each unit files no other unit in its wave lists; every release file (any `CHANGELOG.md`, any `.claude-plugin/plugin.json`, `package.json`) and every file two units would both edit goes to the join unit after the wave. On a `write-overlap`, `test-read` or `release-file` fail, move the shared file to one unit or to the join unit, or split the unit, then re-run the proof. Name an order dependency only when one unit reads what another writes. Size units to the small lane (4 files or fewer) where the work allows."
Keep every existing sentence of the bullet. New `tests/spec-waves-prose.test.sh` pins those five sentences in `agents/spec-master.md` and `.claude/agents/spec-master.md` (whitespace-flattened, `grep -qF`), one OK line per sentence labelled (hl-s1)-(hl-s5), exit 1 on any miss; register it in `tests/validate.sh` as its own `== ... ==` block in the style of the wave-proof block. One `[Unreleased]` bullet naming `hl-spec-waves`. Regenerate copies (`node bin/cli.js --update --force-render`) and commit them.

## Affected files
- `agents/spec-master.md`
- `tests/spec-waves-prose.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `agents/orchestrator.md`, `bin/`
- `.claude-plugin/plugin.json`, `package.json`

## Acceptance criteria
1. run: `bash tests/spec-waves-prose.test.sh 2>&1 | grep -cE '^OK +\(hl-s[1-5]\)'`
   exit: 0
   stdout: `5`
   mutation: delete "Name an order dependency only when one unit reads what another writes." → prints `4`.
2. run: `tr -s ' \n' ' ' < agents/spec-master.md | grep -cF 'on fail or unmeasurable, split it, never force it'`
   exit: 0
   stdout: `1`
   mutation: rewrite that existing sentence → prints `0`, exit 1.
3. run: `grep -c 'bash tests/spec-waves-prose.test.sh' tests/validate.sh`
   exit: 0
   stdout: `1`
   mutation: drop the registration → prints `0`, exit 1.
4. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-spec-waves)'`
   exit: 0
   stdout: `1`
5. run: `bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
