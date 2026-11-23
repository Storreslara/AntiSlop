Unit: v2-hook-tests

## Objective
Plan `2026-11-23-mod-suite-v2`, test-only (v2-handoff-fixes PASS note). In `tests/session-start-handoff.test.sh`:
- `hook="${SESSION_START_HOOK:-$PWD/hooks/scripts/session-start.sh}"`; `rc` stays the status of `bash "$hook"` itself.
- Inject failures with a PATH shim, never by editing the hook: a temp dir holding an executable `mktemp` (or `mv`) that is `#!/bin/sh` + `exit 1`, prepended to PATH for the hook run only.
- New checks named exactly as in criterion 1. `mktemp fails` and `mv fails`: exit 0, HX-7 not in the output, `next.md` still present. `empty handoff`: empty `next.md`, output has no `session handoff`. `unreadable handoff dir`: `chmod 000 .claude/handoff`, exit 0, not loaded (owner runs non-root; restore the mode after).
One `[Unreleased]` bullet naming `v2-hook-tests`. Commit before criterion 4.
Mutations run on a temp copy of `hooks/scripts/` (the hook sources `lib/`) passed as `SESSION_START_HOOK`; `hooks/` and `.claude/hooks/` are never written, so nothing needs restoring (criterion 2 ends with `git diff --quiet`).

## Affected files
- `tests/session-start-handoff.test.sh`
- `CHANGELOG.md`

## Do NOT touch
- `hooks/`, `.claude/hooks/`, `tests/validate.sh`, `docs/plans/`

## Acceptance criteria
1. run: `o=$(bash tests/session-start-handoff.test.sh 2>/dev/null); for n in 'mktemp fails: exit 0' 'mktemp fails: not loaded' 'mktemp fails: next.md kept' 'mv fails: exit 0' 'mv fails: not loaded' 'mv fails: next.md kept' 'empty handoff: nothing loaded' 'unreadable handoff dir: exit 0' 'unreadable handoff dir: not loaded'; do printf '%s\n' "$o" | grep -qxF "OK   $n" || echo "$n"; done`
   exit: 0
   stdout: empty
2. run: `T=$(mktemp -d); m(){ rm -rf $T/scripts; cp -r hooks/scripts $T/; sed -i "$1" $T/scripts/session-start.sh; SESSION_START_HOOK=$T/scripts/session-start.sh bash tests/session-start-handoff.test.sh 2>/dev/null | grep -qF "FAIL $2" || echo "$2"; }; m 's#-XXXXXX.md" 2>/dev/null)"#-XXXXXX.md" 2>/dev/null || echo "$handoff_next.x")"#' 'mktemp fails: not loaded'; m 's#mv -f "$handoff_next" "$handoff_moved" 2>/dev/null#{ mv -f "$handoff_next" "$handoff_moved" 2>/dev/null || cp "$handoff_next" "$handoff_moved"; }#' 'mv fails: not loaded'; m 's/\[ -z "$handoff_text" \] || //' 'empty handoff: nothing loaded'; m 's/^exit 0$/exit 3/' 'mktemp fails: exit 0'; git diff --quiet -- hooks .claude/hooks || echo dirty`
   exit: 0
   stdout: empty
   mutation: each `m` line is the mutation (mktemp failure falls back to a path and loads; mv failure falls back to cp and loads; empty guard dropped; hook exits 3); a check that stays OK prints its name.
3. run: `bash tests/session-start-handoff.test.sh >/dev/null 2>&1; echo rc=$?; grep -q 'SESSION_START_HOOK' tests/session-start-handoff.test.sh && echo hookvar`
   exit: 0
   stdout: `rc=0` then `hookvar`
4. run: `bash tests/validate.sh >/dev/null 2>&1 || echo validate` (Bash tool timeout 600000)
   exit: 0
   stdout: empty
