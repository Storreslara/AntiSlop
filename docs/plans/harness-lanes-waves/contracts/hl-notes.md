Unit: hl-notes

## Objective
Close the hl-gaps.pass notes. (1) `agents/orchestrator.md` Lane routing: `- **small** (4 files or fewer):` becomes `- **small** (1 to 4 files):` (medium stays 5 to 10). No test pins the old text; pin the new one: add `'- **small** (1 to 4 files): no spec-master and no explorer first.'` to the (k) needle list in `tests/unit-size.test.sh`. (2) Add case `(hl-cd)` to `tests/unit-size.test.sh`: in a `$(...)` subshell, `cd` into a fresh `mktemp -d` dir, `rmdir` it, run `bash "$US" u1 -- src/a.js` with stderr to a file; assert exit 2, empty stdout, stderr holds `cd: <dir>`; print `OK   (hl-cd) ...`. (3) One `[Unreleased]` bullet naming `(hl-notes)`; no version bump. Regenerate with `node bin/cli.js --update --force-render` and commit `.claude/` output. Run criterion 4 on the committed tree: abtest-arms fails on uncommitted edits.

## Affected files
- `agents/orchestrator.md`
- `tests/unit-size.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `context-guard/tsconfig.json` (owner's, untracked)
- `bin/unit-size.sh`, `agents/spec-master.md`, `docs/plans/`, `.claude/worktrees/`

## Acceptance criteria
1. run: `bash tests/unit-size.test.sh >/dev/null 2>&1 && bash tests/prompt-diet-pins.test.sh >/dev/null 2>&1 && tr -s ' \n' ' ' < agents/orchestrator.md | grep -cF -- '- **small** (1 to 4 files): no spec-master and no explorer first.' && tr -s ' \n' ' ' < .claude/agents/orchestrator.md | grep -cF -- '- **small** (1 to 4 files): no spec-master and no explorer first.' && ! grep -qF '4 files or fewer' agents/orchestrator.md .claude/agents/orchestrator.md`
   exit: 0
   stdout: `1` then `1`
   mutation (run): skip regeneration, or revert only the source line -> exit 1, nothing printed.
2. run: `bash tests/unit-size.test.sh >/dev/null 2>&1 && bash tests/unit-size.test.sh 2>&1 | grep -cE '^OK +\(hl-cd\) |^OK +\(k\) agents/orchestrator.md: - \*\*small\*\* \(1 to 4 files\)'`
   exit: 0
   stdout: `2`
   mutation (run): in bin/unit-size.sh make it `|| exit 3`, or drop `|| exit 2` -> exit 1, nothing printed.
3. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-notes)' && git diff --quiet 7cdb0cb8 -- package.json .claude-plugin/plugin.json`
   exit: 0
   stdout: `1`
   mutation (run): bump package.json -> exit 1, prints `1`; no bullet -> exit 1, prints `0`.
4. run: `grep -qF '(hl-cd)' tests/unit-size.test.sh && bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
   mutation (run): rename the (hl-cd) label -> exit 1, nothing printed.
