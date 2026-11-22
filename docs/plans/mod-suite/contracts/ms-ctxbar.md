Unit: ms-ctxbar

## Objective
Plan `docs/plans/2026-11-22-mod-suite.md` G1, Decisions 1-3, 8, 10. New `bin/statusline.sh`: reads status-line JSON on stdin with `jq`, prints line 1 = `<model display_name> <10-cell bar> <pct>%` in ANSI 32/33/31 per Decision 2; thresholds from `<workspace.project_dir>/.claude/persona-config.json` `.statusline` over built-in defaults haiku 100000, sonnet 200000, opus 250000, fable 300000, default 200000, `redAtPercent` 80. Null usage: `ctx n/a`, uncoloured. Always exit 0. Add to `BIN_HELPER_FILES`, ship `.claude/bin/statusline.sh`, record its hash as wave-proof.sh's was (eecd3c91). `tests/statusline.test.sh` wired into `tests/validate.sh`. One `[Unreleased]` bullet naming `ms-ctxbar`; no version bump.

## Affected files
- `bin/statusline.sh`
- `.claude/bin/statusline.sh`
- `bin/cli.js`
- `.claude/persona-config.json`
- `tests/statusline.test.sh`
- `tests/validate.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`, `templates/`, `adapters/`, `.claude/settings.json`, `.claude-plugin/`

## Acceptance criteria
Prefix every run with `f(){ printf '{"model":{"id":"%s","display_name":"M"},"session_id":"s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":%s,"used_percentage":%s}}' "$@" | bash bin/statusline.sh; }; d=$(mktemp -d); mkdir $d/.claude;`
1. run: `f claude-opus-5-5 $d 1000000 85 | head -1 | grep -cF $'\e[31m'`
   exit: 0
   stdout: `1`
   mutation: red at 90 → prints `0`.
2. run: `echo '{"statusline":{"yellowAtTokens":{"opus":300000}}}' > $d/.claude/persona-config.json; f claude-opus-5-5 $d 1000000 28 | grep -cF $'\e[32m'; f claude-opus-5-5 $d 1000000 35 | grep -cF $'\e[33m'`
   exit: 0
   stdout: `1` then `1`
   mutation: config ignored (default opus 250000) → 28% is yellow, first prints `0`.
3. run: `f claude-opus-5-5 $d 1000000 24 | grep -cF $'\e[32m'; f claude-opus-5-5 $d 1000000 26 | grep -cF $'\e[33m'; f claude-sonnet-4-6 $d 200000 79 | grep -cF $'\e[32m'`
   exit: 0
   stdout: `1` then `1` then `1`
   mutation: no cap at redAtPercent → sonnet line yellow, third prints `0`.
4. run: `printf '{"model":{"id":"x"},"session_id":"s","workspace":{"project_dir":"%s"},"context_window":{"context_window_size":1000000,"used_percentage":null,"current_usage":null}}' $d | bash bin/statusline.sh | grep -c 'ctx n/a'; f claude-fable-5-2 $d 1000000 10 | wc -l`
   exit: 0
   stdout: `1` then `1`
5. run: `cmp bin/statusline.sh .claude/bin/statusline.sh && grep -c "'statusline.sh'" bin/cli.js`
   exit: 0
   stdout: `1`
6. run: `bash tests/statusline.test.sh >/dev/null 2>&1 && bash tests/validate.sh >/dev/null 2>&1` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
