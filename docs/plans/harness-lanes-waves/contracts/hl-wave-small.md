Unit: hl-wave-small

## Objective
Let small units form a wave, and catch nested release files. `bin/wave-proof.sh`: remove the `heavy` count, its `proof: fail lane` line and the `unit-size.sh` call that only fed it; keep every other `proof:` kind and format. Release-file: besides `CHANGELOG.md`, `.claude-plugin/plugin.json` and `package.json`, fail any entry ending `/CHANGELOG.md` or `/.claude-plugin/plugin.json`.
`tests/wave-proof.test.sh`, all new checks above the closing `[ "$failures" -eq 0 ] || exit 1`: replace the two (wp-4) lane checks with (hl-w1) small units `s1`, `s2` give `proof: pass units=s1,s2` exit 0; (hl-w2) a unit listing `context-guard/CHANGELOG.md` gives `proof: fail release-file r3 context-guard/CHANGELOG.md`; (hl-w3) `x/.claude-plugin/plugin.json` likewise. Add (hl-w4)-(hl-w5), setup borrowed from `tests/unit-bookkeeping.test.sh`: a throwaway repo, a small unit committed in a `git worktree add` worktree, its lane recorded under the main repo's `.claude/bookkeeping/`; `unit-bookkeeping.sh check` run from the worktree with `CLAUDE_PROJECT_DIR` set to the main repo prints (hl-w4) `check: pass unit=<u> ...`, and with an uncommitted file in the worktree (hl-w5) `check: fail unit=<u> reason=uncommitted`. If (hl-w4) cannot pass without editing `bin/unit-bookkeeping.sh`, stop as blocked and name the failing rule.
One `[Unreleased]` bullet in `CHANGELOG.md` naming `hl-wave-small`, no version bump. Regenerate copies with `node bin/cli.js --update --force-render` and commit them.

## Affected files
- `bin/wave-proof.sh`
- `tests/wave-proof.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `bin/unit-bookkeeping.sh`, `bin/unit-size.sh`, `agents/`
- `.claude-plugin/plugin.json`, `package.json`

## Acceptance criteria
1. run: `bash tests/wave-proof.test.sh 2>&1 | grep -cE '^OK +\(hl-w[1-5]\)'` prints `5`.
   mutation: restore `[ "$heavy" -ge 2 ] || fail lane` → (hl-w1) FAIL.
2. run: `bash tests/wave-proof.test.sh >/dev/null 2>&1; echo $?` prints `0`.
   mutation: match release files by whole path only → (hl-w2) FAIL and exit 1.
3. run: `grep -c 'fail lane' bin/wave-proof.sh` prints `0`.
4. run: `sed -n '/^## \[Unreleased\]/,/^## \[[0-9]/p' CHANGELOG.md | grep -c '(hl-wave-small)'` prints `1`.
5. run: `cmp bin/wave-proof.sh .claude/bin/wave-proof.sh && echo same` prints `same`.
   mutation: skip the regeneration → `cmp` differs.
6. run: `bash tests/validate.sh 2>&1 | grep -E '^Counts:'` shows `FAIL=0`.
