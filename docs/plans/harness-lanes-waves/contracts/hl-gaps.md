Unit: hl-gaps

## Objective
Close the two wording gaps noted in `.claude/reviewed/hl-followups.pass`. (1) `bin/unit-size.sh` header: after `or anything after --contract <path>` replace the closing `.` with `; also 2 when it cannot cd to the repository top.` (rewrap the comment as needed; keep the rest of the list; code unchanged). (2) `agents/spec-master.md` "Plan waves": replace `4 files or fewer, no sensitive path` with `1 to 4 files, no sensitive path` (bin/unit-size.sh sends an empty entry list to `full`, reason=empty); in `tests/spec-waves-prose.test.sh` set S4 to the new sentence, keep S1-S3 and S5 verbatim. One `[Unreleased]` bullet naming `(hl-gaps)`; no version bump (P3 is per release). Regenerate the `.claude/` copies with `node bin/cli.js --update --force-render` and commit them.

## Affected files
- `bin/unit-size.sh`
- `agents/spec-master.md`
- `tests/spec-waves-prose.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `context-guard/tsconfig.json` (owner's, untracked)
- `agents/orchestrator.md`, `bin/wave-proof.sh`, `tests/unit-size.test.sh`, `.claude/worktrees/`, `docs/plans/`

## Acceptance criteria
1. run: `bash tests/unit-size.test.sh >/dev/null 2>&1 && for f in bin/unit-size.sh .claude/bin/unit-size.sh; do sed -n '1,/^set -uo/p' "$f" | tr -d '#' | tr -s ' \n' ' ' | grep -cF 'or 2 on bad arguments: no unit, a bad unit id, a bad --at-least floor, a missing or unlisted --because, or anything after --contract <path>; also 2 when it cannot cd to the repository top.'; done`
   exit: 0
   stdout: `1` then `1`
   mutation: skip the regeneration → prints `1` then `0`, exit 1.
2. run: `bash tests/spec-waves-prose.test.sh >/dev/null 2>&1 && for f in agents/spec-master.md .claude/agents/spec-master.md tests/spec-waves-prose.test.sh; do tr -s ' \n' ' ' < "$f" | grep -cF 'Size units to the small lane where the work allows: 1 to 4 files, no sensitive path, no unmeasurable entry and no'; done; ! grep -qF '4 files or fewer, no sensitive' agents/spec-master.md .claude/agents/spec-master.md`
   exit: 0
   stdout: `1` then `1` then `1`
   mutation: change S1 in the test → exit 1, nothing printed.
3. run: `git diff f3e2dd90 -- tests/spec-waves-prose.test.sh | grep -cE '^[-+]S[0-9]='`
   exit: 0
   stdout: `2`
   mutation: also edit S3 → prints `4`.
4. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-gaps)' && git diff --quiet f3e2dd90 -- package.json .claude-plugin/plugin.json`
   exit: 0
   stdout: `1`
   mutation: bump package.json version → exit 1.
5. run: `bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
