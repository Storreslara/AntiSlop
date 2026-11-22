Unit: ms-specbar

## Objective
Plan `2026-11-22-mod-suite` G2, Decisions 4, 5, 8, 10. New `hooks/scripts/active-spec.sh` in `hooks/hooks.json` PreToolUse matcher `Agent`: never blocks, empty stdout, exit 0; when the prompt's first non-blank line is `Unit: <id>` (strip `-fix<N>`) and exactly one `docs/plans/*/contracts/<id>.md` exists under `$CLAUDE_PROJECT_DIR`, writes `.claude/active-spec` = `session=<session_id> plan=<plan dir> unit=<id>`. `bin/statusline.sh` line 2, ANSI 34, `spec <plan basename> <bar> N/M`, only when the pointer's session equals the input `session_id`. M = contracts minus `*-fix[0-9]*.md`. N = those ids named as a whole token (neighbours not `[A-Za-z0-9_-]`) in the subject or body of a commit reachable from HEAD, skipping commits whose changed files all lie under `docs/plans/`. Cache N by HEAD sha in gitignored `.claude/.spec-bar-cache`. Gitignore `.claude/active-spec`. One `[Unreleased]` bullet naming `ms-specbar`.

## Depends on
- ms-ctxbar

## Affected files
- `hooks/scripts/active-spec.sh`
- `.claude/hooks/scripts/active-spec.sh`
- `hooks/hooks.json`
- `bin/statusline.sh`
- `.claude/bin/statusline.sh`
- `.gitignore`
- `tests/statusline.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `agents/`, `templates/`, `adapters/`, `hooks/scripts/lib/`, `.claude-plugin/`, `docs/plans/mod-suite/`

## Acceptance criteria
Each `run:` sources `docs/plans/mod-suite/specbar-fixture.sh` (defines `$d`, `h`, `s`; expected N/M 2/3).
1. run: `. docs/plans/mod-suite/specbar-fixture.sh; h s 'Unit: u2-fix1\nbody'; echo "rc=$?"; cat $d/.claude/active-spec`
   exit: 0
   stdout: `rc=0` then `session=s plan=docs/plans/p unit=u2`
2. run: `. docs/plans/mod-suite/specbar-fixture.sh; h s 'no unit'; echo "rc=$?"; ls $d/.claude/active-spec 2>/dev/null | wc -l`
   exit: 0
   stdout: `rc=0` then `0`
3. run: `. docs/plans/mod-suite/specbar-fixture.sh; h s 'Unit: u1'; s s | sed -n 2p | grep -F $'\e[34m' | grep -c ' 2/3'`
   exit: 0
   stdout: `1`
   mutation: docs/plans-only commits counted, or substring match (u20 names u2) → `3/3`; body ignored → `1/3`; each prints `0`.
4. run: `. docs/plans/mod-suite/specbar-fixture.sh; h s 'Unit: u1'; s other | wc -l`
   exit: 0
   stdout: `1`
5. run: `jq -r '.hooks.PreToolUse[]|select(.matcher=="Agent")|.hooks[].command' hooks/hooks.json | grep -c 'active-spec.sh$'; cmp hooks/scripts/active-spec.sh .claude/hooks/scripts/active-spec.sh && cmp bin/statusline.sh .claude/bin/statusline.sh && grep -cxE '\.claude/(active-spec|\.spec-bar-cache)' .gitignore`
   exit: 0
   stdout: `1` then `2`
6. run: `node tests/cli-hook-propagation.test.js >/dev/null 2>&1 || echo hp; for t in state-access-constraints state-distinctions-manifest state-species-enumeration statusline; do bash tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
