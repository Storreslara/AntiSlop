Unit: v2-oneline

## Objective
Plan `2026-11-23-mod-suite-v2` G1, G2, Decisions 1-3, 8, 9. In `bin/statusline.sh` print ONE line: `<name> <ctx bar> <pct>%`, then ` | <slug> <5-cell blue bar> N/M` when v1's spec-bar show rule holds, then ` | <key> handoff` when the context colour is yellow or red. `<name>` = `display_name` up to the first ` (`; `<slug>` = plan basename minus a leading `YYYY-MM-DD-`, cut to 12 chars; spec bar filled `floor(5*N/M)`; `<key>` = `.statusline.handoffKey` (absent: `ctrl+x h`; empty or non-string: no hint). Separators and hint uncoloured; never a second line; exit 0. Copy to `.claude/bin/statusline.sh`, update its `fileHashes` value in `.claude/persona-config.json`. Update `tests/statusline.test.sh` (v1 line-2 checks move to line 1). One `[Unreleased]` bullet naming `v2-oneline`. Commit before criterion 7.

## Affected files
- `bin/statusline.sh`
- `.claude/bin/statusline.sh`
- `.claude/persona-config.json`
- `tests/statusline.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `bin/cli.js`, `templates/`, `docs/plans/`, `.claude-plugin/`

## Acceptance criteria
1. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; h s 'Unit: u1'; t s 10 | wc -l; t s 10 | grep -cF $'\e[34m'`
   exit: 0
   stdout: `1` then `1`
   mutation: spec bar left on line 2 → first `2`.
2. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; h s 'Unit: u1'; t s 85 | sed 's/\x1b\[[0-9;]*m//g'`
   exit: 0
   stdout: `Opus 4.7 █████████░ 85% | a-very-long- ████░ 10/12 | ctrl+x h handoff`
3. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; h s 'Unit: u1'; [ "$(t s 100 | w)" -le 80 ] && echo ok`
   exit: 0
   stdout: `ok`
4. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; h s 'Unit: u1'; t s 10 | grep -c handoff || true; t s 30 | grep -c handoff; t s 85 | grep -c handoff`
   exit: 0
   stdout: `0` then `1` then `1`
   mutation: hint always shown → first `1`.
5. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; t s 85 '{"statusline":{"handoffKey":"meta+h"}}' | grep -c 'meta+h handoff'; t s 85 '{"statusline":{"handoffKey":""}}' | grep -c handoff || true; t s 85 '{"statusline":{"handoffKey":7}}' | grep -c handoff || true; t s 85 '{"statusline":{"handoffKey":7}}' | grep -c '85%'`
   exit: 0
   stdout: `1` then `0` then `0` then `1`
6. run: `. docs/plans/mod-suite-v2/oneline-fixture.sh; t other 10 | sed 's/\x1b\[[0-9;]*m//g'; cmp bin/statusline.sh .claude/bin/statusline.sh && [ "$(jq -r '.fileHashes[".claude/bin/statusline.sh"]' .claude/persona-config.json)" = "$(sha256sum .claude/bin/statusline.sh | cut -d' ' -f1)" ] && echo ok`
   exit: 0
   stdout: `Opus 4.7 █░░░░░░░░░ 10%` then `ok`
7. run: `bash tests/statusline.test.sh >/dev/null 2>&1 || echo sl; bash tests/abtest-arms.test.sh >/dev/null 2>&1 || echo ab; bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
