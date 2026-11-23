# The target handoff (cg-handoff-doc)

This is what pressing **New session with handoff** should produce, filled from a realistic moment in this repo
(cg-writer in review, 2026-11-23). The owner reads it and says "yes, that is what I want" (or what to change) before
cg-handoff-doc is built. Two files carry the same content: `handoff-<gen>.json` (what `consume-handoff.sh` injects)
and `handoff-<gen>.md` (the same object rendered for a person). The md is shown first, then the JSON.

## handoff-20261123T171502Z-k3v9qa.md

```markdown
# Session handoff 20261123T171502Z-k3v9qa

Session handoff from 2026-11-23T17:15:02Z (button). FACTS were collected by code from git and .claude at write
time and are reliable; one that could not be read says unknown (reason). SUMMARY is the previous model's account: treat it as a lead, and check a claim (git log,
the file, the test) before acting on it. Start with Next step.

## Summary (previous model)

### Goal
Ship the context-guard plugin's single "New session with handoff" button (hotkey 1) with a high-quality handoff
document. Done = cg-writer, cg-handoff-doc and cg-button PASS, and MANUAL-ACCEPTANCE.md results recorded.

### Next step
Dispatch the cg-writer fix (docs/plans/context-guard/contracts/cg-writer-fix1.md, base f0cf4d46); on its PASS
dispatch cg-handoff-doc.

### In progress
- cg-writer: f0cf4d46 FAILed review (nested serial, empty cwd); fix contract written, not dispatched.
- cg-handoff-doc: contract and kit/doc.accept.test.ts written, not dispatched.

### Done
- cg-consume PASS (4ee4c05b); cg-consume-harden PASS (b1771605).
- S2 spike: clear, measure, fork all `proceed` (docs/plans/context-guard/spike-result.md, 9828264a).

### Decisions
- User: "I just want New Session with Handoff, focus efforts on writing the ideal handoff doc" (2026-11-23):
  Fresh session button and cg-threshold dropped.
- User: typed handoff (.claude/handoff/next.md) wins over an armed generation (OQ2 = A).
- Agent: the handoff injected stays under 9,000 characters (hook output over 10,000 is saved to a file instead).

### Open questions
- Whether the next session should quote the user's own words verbatim (OQ, recommended: short quotes only).

### Problems found
- cg-writer FAIL (2026-11-23T16:50:40Z): writeHandoff wrapped itself in serial(), and a nested serial() never
  settles; fix contract docs/plans/context-guard/contracts/cg-writer-fix1.md moves serial to the callers only.
- Tried and rejected: rejecting an over-long summary silently; now it degrades with reason summary-over-cap.

### Tests and checks
- `claude plugin test context-guard` → 0 fail (after f0cf4d46).
- `bash tests/validate.sh` → exit 0 (OK=2255 FAIL=0, cg-scaffold run).

### Files in play
- context-guard/hooks/handoff.ts, context-guard/hooks/doc.ts (new), context-guard/hooks/register.tsx
- docs/plans/context-guard/kit/doc.accept.test.ts

## Facts (collected by code)

- Branch: master. HEAD: f0cf4d46 feat(context-guard): handoff writer and /handoff command (cg-writer)
- Commits this session (since 9828264a): f0cf4d46 feat(context-guard): handoff writer and /handoff command (cg-writer)
- Uncommitted: none. Diff vs HEAD: none.
- Recent commits: f0cf4d46 feat(context-guard): handoff writer ...; 6b80f86f docs(context-guard): cg-writer, cg-button ...;
  9828264a docs(context-guard): S2 fork gate proceed ...; 874948d4 ...; b1771605 feat(context-guard): harden ...
- Active plan: docs/plans/context-guard (unit cg-writer). Units (4 PASS, 0 FAIL, 3 open): cg-hint-off PASS dda9c86a; cg-scaffold PASS ec4ee3fe;
  cg-consume PASS 4ee4c05b; cg-consume-harden PASS b1771605; cg-writer open; cg-handoff-doc open; cg-button open.
- Pending review: 1. WIP sentinels: 39.
- Unreadable: none.
- Warnings: none.
```

## handoff-20261123T171502Z-k3v9qa.json (minified when written; shown pretty here)

```json
{
  "schema": "context-guard-handoff/1",
  "gen": "20261123T171502Z-k3v9qa",
  "created": "2026-11-23T17:15:02Z",
  "source": "button",
  "project": "/home/sebas/AntiSlop",
  "degraded": false,
  "reason": "",
  "readFirst": "Session handoff from 2026-11-23T17:15:02Z (button). FACTS were collected by code from git and .claude at write time and are reliable; one that could not be read says unknown (reason). SUMMARY is the previous model's account: treat it as a lead, and check a claim (git log, the file, the test) before acting on it. Start with Next step.",
  "summary": {
    "Goal": "Ship the context-guard plugin's single \"New session with handoff\" button ...",
    "Next step": "Dispatch the cg-writer fix (docs/plans/context-guard/contracts/cg-writer-fix1.md, base f0cf4d46); ...",
    "In progress": "- cg-writer: f0cf4d46 FAILed review (nested serial, empty cwd); fix contract written, not dispatched. ...",
    "Done": "- cg-consume PASS (4ee4c05b); cg-consume-harden PASS (b1771605). ...",
    "Decisions": "- User: \"I just want New Session with Handoff, ...\" ...",
    "Open questions": "- Whether the next session should quote ...",
    "Problems found": "- cg-writer FAIL (2026-11-23T16:50:40Z): writeHandoff wrapped itself in serial() ...",
    "Tests and checks": "- `claude plugin test context-guard` → 0 fail ...",
    "Files in play": "- context-guard/hooks/handoff.ts, ..."
  },
  "facts": {
    "branch": "master",
    "head": "f0cf4d46 feat(context-guard): handoff writer and /handoff command (cg-writer)",
    "sessionStart": "9828264a",
    "commitsThisSession": ["f0cf4d46 feat(context-guard): handoff writer and /handoff command (cg-writer)"],
    "dirty": [],
    "diffStat": "",
    "recentCommits": ["f0cf4d46 feat(context-guard): ...", "6b80f86f docs(context-guard): ...", "9828264a ...", "874948d4 ...", "b1771605 ..."],
    "plan": { "path": "docs/plans/context-guard", "unit": "cg-writer", "counts": { "PASS": 4, "FAIL": 0, "open": 3 }, "units": [["cg-hint-off", "PASS", "dda9c86a"], ["cg-writer", "open", ""]], "hidden": 0 },
    "pendingReview": 1,
    "wip": 39,
    "unreadable": []
  },
  "warnings": []
}
```

A degraded handoff (fork unanswered, timed out, or its summary rejected) has `"degraded": true`, `"reason"` set
(`nothing-to-fork`, `timeout`, `fork-error`, `summary-missing-headings: Goal,Next step`, `summary-over-cap`),
`"summary": null`, and the md replaces the Summary part with one line:
`> Degraded handoff (nothing-to-fork): facts only. Ask the user what the goal and next step are.`
The Facts part is identical either way.

## Fork prompt (verbatim; `PROMPT` in `context-guard/hooks/doc.ts`)

```text
You are writing the handoff that the next session will read as its only memory of this one. It cannot ask you anything. Use no tools; answer only from this conversation.
Write markdown with exactly these nine headings, in this order, and nothing before the first one:
## Goal

## Done

## In progress

## Next step

## Decisions

## Open questions

## Problems found

## Tests and checks

## Files in play

Rules:
- Be specific and verifiable: cite commit shas, file paths, unit ids, commands and their exit codes or verdicts. Do not describe what you can cite.
- Goal: the user's goal and how they will judge it done, in one or two lines.
- Done: only what is finished, each line with its proof (sha, PASS verdict, test result).
- In progress: what is half-done and exactly where it stopped.
- Next step: exactly one concrete action (a command, or a file and what to change).
- Decisions: what was decided and by whom (user or agent); quote the user's own words for preferences and constraints, briefly.
- Open questions: what is undecided, with the options.
- Problems found: blockers, bugs, surprises, and approaches tried and rejected, with why.
- Tests and checks: the last result of each command run, as command -> result.
- Files in play: paths being changed or that matter next.
- Write "none" when a section is empty and "unknown" when you do not know. Never guess a sha, path or result.
- No secrets, no transcript excerpts, no pleasantries. At most 8 bullets per section and 4000 characters in total.
```

## Rules the writer enforces (code, not the model)

- **Unreadable facts.** A fact the code could not read (a git command that failed, an `fs.list` that threw) is
  written as `unknown (<reason>)`, e.g. `unknown (git exit 128)`, never as `none` or `0`, and is named under
  `facts.unreadable` (md: `- Unreadable: dirty (git exit 128)`). The rest of the document is still written.
- **Validation.** Goal is cut at 600 characters and Next step at 1,500, each with ` [truncated]` and a warning;
  the rest of the summary is kept. Over 6,000 characters (`SUMMARY_CAP`, half again the prompt's 4,000) or any of the nine headings
  missing: the summary is dropped and the handoff is degraded with `summary-over-cap` or
  `summary-missing-headings: <names>`. Rejecting rather than trimming keeps a rambling or malformed summary out
  of the next session; the facts still arrive.
- **Shas.** Every 7-40 hex token in the summary is checked with `git cat-file -e <sha>^{commit}` (at most 20);
  an unknown one becomes `<sha> [not found in git]` and a warning. It is marked, not dropped, so the next session
  sees both the claim and the doubt.
- **Secrets.** Before parsing, the summary (and the facts) pass through `scrub`: private-key blocks, `sk-ant-…`,
  `sk-…`, `gh[pousr]_…`, `github_pat_…`, `AKIA…`, `xox[baprs]-…`, JWTs, and `password|passwd|secret|token|api_key`
  as a name or part of one (`DB_PASSWORD=`, `client_secret:`, `access_token=`, `OPENAI_API_KEY=`, JSON
  `"password": "…"`), quoted or not, `sk-proj-…`, `Authorization: Bearer …`, and `scheme://user:pass@` URL
  credentials. Each becomes `[redacted:<kind>]`. The scrub runs on the facts too (commit subjects, status lines).
  The tests prove these shapes are removed from both files; they do not prove that no secret of another shape exists.
- **Budget.** The injected text must stay under 10,000 characters: Claude Code 2.1.330 saves any hook
  `additionalContext` longer than that to a file and shows the model a preview (`gPe=1e4` in the binary's hook
  output path). The JSON is minified and kept within 9,000 characters (`BUDGET`), leaving room for the
  `context-guard handoff (generation …):` header (measured: a 9,000-character JSON injects 9,059 characters).
  The facts are bounded to 3,200 characters: each string at most 80, commits this session 8, dirty files 10, recent
  commits 5, plan units listed in full up to 12, otherwise the counts plus at most 10 not-passed units and `hidden`.
  Trimmed first, each step only while still over: recent commits
  to 5, dirty files to 15, recent commits to 3, dirty files to 5, commits this session to 10 (each with
  `(+N more)`), then summary sections from the last (Files in play) back to Done, each cut with ` [trimmed]`.
  Goal and Next step are never cut. Every cut adds a `trimmed …` warning.
- **One content, two forms.** The JSON is the record and is what is injected; the md is `renderMd` of the same
  object, so they cannot disagree.
