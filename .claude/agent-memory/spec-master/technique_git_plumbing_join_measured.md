---
name: technique-git-plumbing-join-measured
description: Measured git 2.43 facts for a tree-free merge (temp index + commit-tree + ff-only); which guards hold and which silently do not
metadata:
  type: reference
---

Measured 2026-11-20 in scratch repos while speccing sp-join-fix9:
- `GIT_INDEX_FILE=<tmp> git read-tree <c>` then `git apply --3way --cached` merges in the temp index; conflicts stay there as stages 1-3; the real index stays byte-identical.
- `git commit-tree` runs no hooks and ignores `commit.gpgSign`; to make it fail in a test use `user.useConfigOnly=true` with no email (point HOME/XDG_CONFIG_HOME at the repo).
- `git update-ref <ref> <sha> ""` refuses an existing ref; a branch named `wave` blocks `refs/heads/wave/<x>`.
- Plain `git merge --ff-only` silently overwrites an ignored file at a path the target adds; `--no-overwrite-ignore` refuses. It does refuse an assume-unchanged local edit to a path it updates.
- `apply --exclude` uses wildmatch without pathname, so `.claude/*` matches nested paths and no pathspec magic is involved.
- A string `s.index(b)` with `b` that also occurs earlier (e.g. "2. **X**" inside "A2. **X**") silently duplicates text in a python splice; assert `count == 1` for the END marker too. [[feedback-verify-own-criteria-nonvacuous]]
