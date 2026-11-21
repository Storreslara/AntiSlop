Unit: sp-proofbreadth

## Objective
Narrow `bin/wave-proof.sh` (sp-proof notes); keep (wp-1)-(wp-9), exit codes, `proof:` formats, temp only in mktemp -d.
- A test: tracked `tests/**/*.test.{sh,js}`, no `fixtures/` component. `git ls-files` fails: `unmeasurable no test list`.
- Entries: drop leading `./` and trailing `/` (a directory). Equal, or one in the other's directory: `write-overlap <a>:<b> <shorter>`.
- Depends bullets: drop backticks.
- t names p if a token `[A-Za-z0-9._/-]+` of t (less `./`) is p, ends `/p`, starts `p/`, or (file p) ends in p's basename component. Only paths one unit alone writes count.
- `test-read <a>:<b> t`: t named or written by each, both directions.

Cases in `tests/wave-proof.test.sh` above `failures > 0`:
- (wp-7) also run `t3 t1`: `fail test-read t3:t1 tests/both.test.sh`
- (wp-10) both named in `tests/fixtures/f.test.sh`, `tests/lib/h.sh`: pass
- (wp-11) t1 t2, a test holding `data.js rebar.js lib/foo.jsx`: pass
- (wp-12) `./shared/x.js` vs `shared/x.js`: overlap `shared/x.js`; `shared/` vs it: `shared`
- (wp-13) bullet ``- `d2` ``: `fail order d2->d3`
- (wp-14) both write `shared/x.js`; a test naming only it: no test-read
- (wp-15) cwd outside git: exit 2, `proof: unmeasurable no test list`

One `[Unreleased]` bullet naming sp-proofbreadth, no `c41_pattern` phrase.

## Affected files
- `bin/wave-proof.sh`
- `.claude/bin/wave-proof.sh`
- `.claude/persona-config.json`
- `tests/wave-proof.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `agents/`, `bin/cli.js`, `tests/validate.sh`

## Acceptance criteria
1. run: `o=$(bash tests/wave-proof.test.sh 2>&1); r=$?; grep -oE '^OK +\(wp-([1-9]|1[0-5])\)' <<<"$o" | sort -u | grep -c .; exit $r`
   exit: 0
   stdout: `15`
   mutation: drop n.b/e.a → (wp-7) FAIL; all `tests` → (wp-10); substring → (wp-11); keep `./` → (wp-12); backticks → (wp-13); shared → (wp-14); `|| true` → (wp-15).
2. run: `d=$(mktemp -d); o=$(CLAUDE_PROJECT_DIR=$d bash bin/wave-proof.sh docs/plans/swarm-parallel/contracts/sp-{flags,stamp}.md); echo rc=$?; grep -vc ' test-read ' <<<"$o"; n=$(grep -c ' test-read ' <<<"$o"); t=$(grep -E ' test-read .* tests/.+\.test\.(sh|js)$' <<<"$o" | grep -vc /fixtures/); [ $t = $n ] && [ $n -le 10 ] && grep -c ' tests/dispatch-hygiene.test.sh$' <<<"$o"; find $d -mindepth 1 | wc -l`
   exit: 0
   stdout: `rc=1`, `9`, `1`, `0`
   mutation: old test list: no `1`; no test-read: `0`.
3. run: `cmp {,.claude/}bin/wave-proof.sh && grep -qF 'no test list' .claude/bin/wave-proof.sh && node bin/cli.js --update --force-render >/dev/null && git diff --quiet -- .claude ':!.claude/agent-memory' && grep -c sp-proofbreadth CHANGELOG.md` (after last commit)
   exit: 0
   stdout: `1`
   mutation: stale copy: exit 1.
4. run: `for t in bin-helpers-scaffold harness-integrity-gate scope-libs unit-size; do bash tests/$t.test.sh >&/dev/null || echo $t; done` (timeout 600000)
   exit: 0
   stdout: empty
5. run: `bash tests/validate.sh >/dev/null 2>&1 && grep -qF '(wp-15)' tests/wave-proof.test.sh` (timeout 600000)
   exit: 0
   stdout: empty
