Unit: sp-proofbreadth

## Objective
fix-of: 2026-11-21T20:00:49Z
diagnosis: none

Fix three review defects in `bin/wave-proof.sh` (`.claude/reviewed/sp-proofbreadth.fail`); keep everything in `contracts/sp-proofbreadth.md` (all its rules and cases (wp-1)-(wp-15)) and change only these naming rules for "t names p":
- a file p: a token that is p, ends `/p`, or is exactly `/p` (compare with length `>=`, so `${ROOT}/CONTEXT.md` names `CONTEXT.md`); likewise for a basename.
- a directory d: a token that is d, ends `/d`, starts `d/` or contains `/d/`, so `../shared/util.js` and `$repo/agents/x.md` name `shared/` and `agents/`.
Add cases, red first: (wp-16) a `bin/alpha.sh`, b `CONTEXT.md`, test `bash "${BIN}/alpha.sh"; grep x "${ROOT}/CONTEXT.md"`: `fail test-read`; (wp-17) a `shared/`, b `lib/bee.js`, test `node ../shared/util.js lib/bee.js`: `fail test-read`; extend (wp-14): a test BOTH units write gives write-overlap and no test-read. One `[Unreleased]` CHANGELOG clause update, no banned phrase.

## Retrieval
No tracker issue. Original contract `docs/plans/swarm-parallel/contracts/sp-proofbreadth.md`.

## Affected files
- `bin/wave-proof.sh`
- `.claude/bin/wave-proof.sh`
- `.claude/persona-config.json`
- `tests/wave-proof.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-proof.test.sh 2>&1); r=$?; grep -oE '^OK +\(wp-([1-9]|1[0-7])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `17`
   mutation: `>` for `>=` → (wp-16); no `contains` → (wp-17); both-write filter off → (wp-14).
2. run: `d=$(mktemp -d); o=$(CLAUDE_PROJECT_DIR=$d bash bin/wave-proof.sh docs/plans/swarm-parallel/contracts/sp-{flags,stamp}.md); echo rc=$?; grep -vc ' test-read ' <<<"$o"; grep -c ' tests/dispatch-hygiene.test.sh$' <<<"$o"; find $d -mindepth 1 | wc -l`
   exit: 0
   stdout: `rc=1` then `9` then `1` then `0`
   mutation: old test list: no `1`.
3. run: `cmp {,.claude/}bin/wave-proof.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory' && grep -c sp-proofbreadth CHANGELOG.md` (after last commit)
   exit: 0
   stdout: `1`
   mutation: stale copy: exit 1.
4. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs unit-size; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (timeout 600000)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1 && grep -qF '(wp-17)' tests/wave-proof.test.sh` (timeout 600000)
   exit: 0
   stdout: empty
