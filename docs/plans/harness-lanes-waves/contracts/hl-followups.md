Unit: hl-followups

## Objective
Three follow-up fixes from harness-lanes-waves. (1) `bin/unit-size.sh` header: replace `exit 0 (2 only on a bad unit id).` with `exit 0, or 2 on bad arguments: no unit, a bad unit id, a bad --at-least floor, a missing or unlisted --because, or anything after --contract <path>.` (rewrap the comment as needed; code unchanged). (2) `agents/spec-master.md` "Plan waves": replace `Size units to the small lane (4 files or fewer) where the work allows.` with `Size units to the small lane where the work allows: 4 files or fewer, no sensitive path, no unmeasurable entry and no `.fail` record.`; in `tests/spec-waves-prose.test.sh` set S4 to that new sentence, keep S1-S3 and S5 verbatim. (3) `tests/wave-proof.test.sh` line 2 becomes exactly `# wave-proof.sh (sp-proof): (wp-1) to (wp-17), less (wp-4), and (hl-w1) to (hl-w5), each in a throwaway repo.` One `[Unreleased]` bullet naming `(hl-followups)`; no version bump (P3 is per release). Regenerate copies (`node bin/cli.js --update --force-render`) and commit them.

## Affected files
- `bin/unit-size.sh`
- `agents/spec-master.md`
- `tests/spec-waves-prose.test.sh`
- `tests/wave-proof.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `context-guard/tsconfig.json` (owner's, untracked)
- `bin/wave-proof.sh`, `tests/unit-size.test.sh`, `.claude/worktrees/`, `docs/plans/antislop-structural/`

## Acceptance criteria
1. run: `bash tests/unit-size.test.sh >/dev/null 2>&1 && for f in bin/unit-size.sh .claude/bin/unit-size.sh; do sed -n '1,/^set -uo/p' "$f" | tr -d '#' | tr -s ' \n' ' ' | grep -cF 'or 2 on bad arguments: no unit, a bad unit id, a bad --at-least floor, a missing or unlisted --because, or anything after --contract'; done; ! grep -qF '2 only on a bad unit id' bin/unit-size.sh .claude/bin/unit-size.sh`
   exit: 0
   stdout: `1` then `1`
   mutation: skip the regeneration → prints `1` then `0`, exit 1.
2. run: `bash tests/spec-waves-prose.test.sh >/dev/null 2>&1 && for f in agents/spec-master.md .claude/agents/spec-master.md tests/spec-waves-prose.test.sh; do tr -s ' \n' ' ' < "$f" | grep -cF 'Size units to the small lane where the work allows: 4 files or fewer, no sensitive path, no unmeasurable entry and no'; done; ! grep -qF '(4 files or fewer) where the work allows' agents/spec-master.md .claude/agents/spec-master.md`
   exit: 0
   stdout: `1` then `1` then `1`
   mutation: change S1 in the test → exit 1, nothing printed.
3. run: `bash tests/wave-proof.test.sh >/dev/null 2>&1 && sed -n 2p tests/wave-proof.test.sh`
   exit: 0
   stdout: `# wave-proof.sh (sp-proof): (wp-1) to (wp-17), less (wp-4), and (hl-w1) to (hl-w5), each in a throwaway repo.`
4. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-followups)'`
   exit: 0
   stdout: `1`
5. run: `bash tests/validate.sh 2>&1 | grep -cE '^Counts: .*FAIL=0( |$)'` (Bash tool timeout 600000)
   exit: 0
   stdout: `1`
