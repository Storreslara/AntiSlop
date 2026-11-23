Unit: v2-statusline-tests

## Objective
Plan `2026-11-23-mod-suite-v2`, test-only (v2-oneline PASS note). In `tests/statusline.test.sh`: run every status line as `bash "${STATUSLINE:-bin/statusline.sh}"` (the fixtures already do); delete the `other session no bar` check; add checks named exactly as in criterion 1, using `docs/plans/mod-suite-v2/oneline-fixture.sh` and `docs/plans/mod-suite/specbar-fixture.sh`. `no spec without pointer`: specbar fixture, pointer removed, no ` | `. `hint configured key` uses `meta+h`. `worst-case width <= 80`: oneline fixture at 100%. Keep `bad stdin exit 0`. One `[Unreleased]` bullet naming `v2-statusline-tests`. Commit before criterion 4.
Mutations run on a mktemp copy passed as `STATUSLINE`; `bin/` and `.claude/bin/` are never written, so nothing needs restoring (criterion 2 ends with `git diff --quiet`).

## Affected files
- `tests/statusline.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `bin/`, `.claude/bin/`, `docs/plans/`, `tests/validate.sh` (already wired)

## Acceptance criteria
1. run: `o=$(bash tests/statusline.test.sh 2>/dev/null); for n in 'spec only for pointer session' 'no spec without pointer' 'hint not at green' 'hint at yellow' 'hint at red' 'hint not on ctx n/a' 'hint default key' 'hint configured key' 'hint off for empty key' 'hint off for non-string key' 'one line with spec and hint' 'worst-case width <= 80' 'bad stdin exit 0'; do printf '%s\n' "$o" | grep -qxF "OK   $n" || echo "$n"; done`
   exit: 0
   stdout: empty
2. run: `T=$(mktemp -d); m(){ cp bin/statusline.sh $T/s.sh; sed -i "$1" $T/s.sh; STATUSLINE=$T/s.sh bash tests/statusline.test.sh 2>/dev/null | grep -qF "FAIL $2" || echo "$2"; }; m 's/\[ "$psid" = "$sid" \] \&\& //' 'spec only for pointer session'; m 's#ptr=$(cat "$dir/.claude/active-spec" 2>/dev/null)#ptr="session=$sid plan=docs/plans/p"#' 'no spec without pointer'; m 's/\$c != 32 and //' 'hint not at green'; m 's/then " | \\($k) handoff"/then ""/' 'hint at yellow'; m 's/\$c != 32/$c == 33/' 'hint at red'; m 's#ctx n/a\\n"#ctx n/a\\n | x handoff"#' 'hint not on ctx n/a'; m 's/else "ctrl+x h" end/else "x" end/' 'hint default key'; m 's/then .handoffKey else/then "ctrl+x h" else/' 'hint configured key'; m 's/ and \$k != ""//' 'hint off for empty key'; m 's/(\$k | type) == "string" and //' 'hint off for non-string key'; m 's/^exit 0$/echo; exit 0/' 'one line with spec and hint'; m 's/ | split(" (")\[0\]//' 'worst-case width <= 80'; m 's/^exit 0$/exit 3/' 'bad stdin exit 0'; git diff --quiet -- bin .claude/bin || echo dirty`
   exit: 0
   stdout: empty
   mutation: each `m` line is the mutation; a check that stays OK under it prints its name.
3. run: `bash tests/statusline.test.sh >/dev/null 2>&1; echo rc=$?; grep -c 'other session no bar' tests/statusline.test.sh || true`
   exit: 0
   stdout: `rc=0` then `0`
4. run: `bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
