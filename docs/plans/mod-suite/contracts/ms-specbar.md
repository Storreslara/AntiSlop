Unit: ms-specbar

## Objective
Plan `2026-11-22-mod-suite` G2, Decisions 4, 5, 8, 10. New `hooks/scripts/active-spec.sh`, registered in `hooks/hooks.json` under PreToolUse matcher `Agent`: never blocks, empty stdout, exit 0; on a prompt whose first non-blank line is `Unit: <id>` (strip `-fix<N>`) with exactly one `docs/plans/*/contracts/<id>.md` under `$CLAUDE_PROJECT_DIR`, writes `.claude/active-spec` = `session=<session_id> plan=<plan dir> unit=<id>`. `bin/statusline.sh` line 2 (ANSI 34): `spec <plan basename> <bar> N/M` per Decision 5, only when the pointer's session equals the input `session_id`. Gitignore `.claude/active-spec`. One `[Unreleased]` bullet naming `ms-specbar`.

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
- `agents/`, `templates/`, `adapters/`, `hooks/scripts/lib/`, `.claude-plugin/`

## Acceptance criteria
Prefix: `d=$(mktemp -d); mkdir -p $d/.claude/reviewed $d/docs/plans/p/contracts; for u in u1 u2 u3 u2-fix1; do echo "Unit: $u" > $d/docs/plans/p/contracts/$u.md; done; printf 'PASS u1 2026-11-22T00:00:00Z commit: abc criteria: x\n' > $d/.claude/reviewed/u1.pass; echo 'FAIL u3' > $d/.claude/reviewed/u3.pass; h(){ printf '{"session_id":"%s","hook_event_name":"PreToolUse","tool_name":"Agent","cwd":"%s","tool_input":{"prompt":"%s"}}' "$1" $d "$2" | CLAUDE_PROJECT_DIR=$d bash hooks/scripts/active-spec.sh; }; s(){ printf '{"model":{"id":"claude-opus-5-5","display_name":"M"},"session_id":"%s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":1000000,"used_percentage":10}}' "$1" $d | bash bin/statusline.sh; }`
1. run: `h s 'Unit: u2-fix1\nbody'; echo "rc=$?"; cat $d/.claude/active-spec`
   exit: 0
   stdout: `rc=0` then `session=s plan=docs/plans/p unit=u2`
2. run: `h s 'no unit line'; echo "rc=$?"; ls $d/.claude/active-spec 2>/dev/null | wc -l`
   exit: 0
   stdout: `rc=0` then `0`
3. run: `h s 'Unit: u1'; s s | sed -n 2p | grep -F $'\e[34m' | grep -c ' 1/3'`
   exit: 0
   stdout: `1`
   mutation: fix contracts counted → `1/4`; malformed u3 marker counted → `2/3`; either prints `0`.
4. run: `h s 'Unit: u1'; s other | wc -l`
   exit: 0
   stdout: `1`
   mutation: no session check → `2`.
5. run: `jq -r '.hooks.PreToolUse[]|select(.matcher=="Agent")|.hooks[].command' hooks/hooks.json | grep -c 'active-spec.sh$'; cmp hooks/scripts/active-spec.sh .claude/hooks/scripts/active-spec.sh && cmp bin/statusline.sh .claude/bin/statusline.sh && grep -cx '.claude/active-spec' .gitignore`
   exit: 0
   stdout: `1` then `1`
6. run: `node tests/cli-hook-propagation.test.js >/dev/null 2>&1 || echo hp; for t in state-access-constraints state-distinctions-manifest state-species-enumeration statusline; do bash tests/$t.test.sh >/dev/null 2>&1 || echo $t; done; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
