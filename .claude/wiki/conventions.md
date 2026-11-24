# Conventions

- **`bash tests/validate.sh` before committing** — bash syntax, JSON
  validity, agent/skill frontmatter shape, optional-persona conditional
  phrasing, plus the Node backfill unit tests (it shells out to
  `node tests/cli-backfill.test.js` internally, no separate invocation
  needed). This is `testAndLintCommand` in `.claude/persona-config.json`.
- **Version-stamp discipline**: any change to a version-stamped file
  (`agents/*.md`, `templates/*`) needs a `.claude-plugin/plugin.json`
  version bump + a `CHANGELOG.md` entry — the `--update` mechanism only
  regenerates a file when the stamped version actually differs.
- **Never hand-edit MCP wiring or fileHashes** — use
  `bin/cli.js --wire-graph-mcp` / `--wire-arxiv-mcp`; hand-editing risks a
  flattened `mcpServers` map, which connects to nothing with no error.
- **Optional-persona references stay conditionally phrased** ("if present,
  otherwise...") in shared prose (`orchestrator.md`, `lead-programmer.md`,
  `commands/start-feature-team.md`) so a project that skips a persona still
  gets a plain copy that degrades gracefully.
- **No npm dependencies** — `bin/cli.js` uses only Node core modules.
  Optional external tooling (Code Review Graph, mattpocock skills) is
  shelled out to via `install-deps.sh`, never depended on directly.
- **Judgment vs. mechanism split**: `bin/cli.js` does deterministic file
  scaffolding only; anything requiring judgment (persona selection wording,
  substitution discovery, hook-verification interpretation) lives in
  `skills/install-antislop/SKILL.md` instead. Don't blur this line by
  adding judgment calls into `cli.js`.
- **Microworld bundle layout**: each bundle lives at `microworlds/<unit-slug>/`
  and is **gitignored working-tree scratch**, never committed. Contents:
  `manifest.json` (unit slug, watch globs, function entries, timeout);
  `run.sh` (executable, relocatable — resolves its own internal paths relative
  to `$(dirname $0)`, not hard-coded `microworlds/<unit>/`);
  `inputs/` and `expected/` (test fixtures); `README.md` (human-facing
  description for review). `lead-programmer` executes `run.sh` during
  implementation, producing the bundle; `reviewer` verifies bundle presence
  by filesystem check (not a diff check) and never executes a bundle's
  entries; the `PostToolUse` hook re-runs on every edit. Bundles are
  expected to be absent in CI and fresh clones (normal state). On escalation,
  the reviewer snapshots the bundle to `.claude/human-review/<task-id>/`
  (escalation packet, untracked but persistent until resolution).
- **Microworld bundle format v2 — `functions[]` and the entry contract:**
  `manifest.json` gains an optional `functions[]` array (alongside `timeoutSeconds`,
  the check timeout), allowing the dashboard to enumerate and invoke individual
  function entries separately from the bundle's `run.sh` check. Each entry is a dict
  with: `id` (stable, unique-within-the-bundle slug), `group` (grouping label),
  `label` (human-readable UI tab name), `entry` (bundle-relative path to an
  executable), `description`, optional `location` (author-declared pointer to where
  the code lives in the repo), and `inputs` (optional array of named input parameters
  — `name`, `type`, optional `default`, `description` — that defines the JSON object
  passed on stdin). **Entry execution contract:** a function entry is an executable
  that takes one JSON object on stdin and writes output to stdout; invoked in a child
  process with `cwd` set to the project root and `MICROWORLD_BUNDLE_DIR` set to the
  bundle's directory path (so relative paths in the entry's inputs can be resolved).
  An empty argv array, no shell (`shell: false`) — entries are direct child processes
  passed a JSON payload, allowing language-agnostic, deterministic invocation by the
  dashboard's Node consumer. The `location` field is optional, author-declared at
  authoring time, and carries a staleness risk (it goes stale when code moves, with
  no auto-revalidation); see **Function location** in CONTEXT.md. **Authoring
  policy:** `functions[]` is optional in general — a bundle without it is fully valid
  and appears in the dashboard with only its check status and nothing to invoke.
  `lead-programmer` SHOULD author `functions[]` (with `location` on each entry) for
  units meeting the heavy-unit trigger (see
  [ADR 0004](../../docs/adr/0004-reviewer-roast-work-dual-model-routing.md), as
  amended by
  [ADR 0013](../../docs/adr/0013-fable-removed-from-roast-work-advisory-pass.md)),
  and MAY skip `functions[]` and `location` otherwise. Every microworld bundle still
  gets `run.sh` (the check) regardless of trigger status; only `functions[]`
  (human-explorable entries) is conditional on the heavy-unit trigger.
- **`hooks/scripts/lib/state-access.sh` sourcing trap** (unit gh295-1, 2026-09-01) —
  `state-access.sh` sources with `set -euo pipefail`, which overrides a sourcing script's own
  looser `set` options for the remainder of execution. Any hook function whose normal/expected
  return path is non-zero (e.g., a check that returns 1 on success) must explicitly use `|| true`
  or `return 0` before reaching the end of the script, or the script dies silently with no error
  text. This is not a documentation issue — the trap has caught unwary authors before; document
  this in any hook-authoring guide or README for hook developers.
- **A final `grep -c` that expects 0 needs `|| true`** (ms-install, 2026-11-23,
  fix contract ms-install-fix1) — `grep -c` exits 1 when it counts 0, so a
  criterion that wants stdout `0` and exit 0 from one pipeline cannot pass.
  End that pipeline with `|| true`, as ms-install-fix1 criterion 2 does.
- **Make each `run:` line self-contained** (ms-ctxbar, 2026-11-22) — the
  reviewer observed `review-precheck.sh` ignoring a contract's "Prefix every
  run with" line: the prefix helper was undefined, so criteria 1-4 printed
  false fails, and they passed once run with the prefix. Put any helper a
  criterion calls inside that criterion's own `run:` line.
- **`tests/abtest-arms.test.sh` fails on uncommitted `hooks/` edits**
  (ms-specbar-fix1, 2026-11-22) — its guard is `git diff --quiet HEAD -- hooks`
  (line 147). Commit hook edits before running it, as the fix contract's
  criterion 4 does.
- **context-guard plugin module API** (units cg-scaffold to cg-button, 2026-11-23; from the plan's API table and the S2 spike):
  - Function hooks are early access. The module loads only with `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`; without it the band and button never appear, though the `SessionStart` command hook still runs.
  - Modules are listed in `hooks.json` (`"modules": ["./register.tsx"]`).
  - The kit reaches `$` only through events. A helper that receives `$` must be a `function` declaration.
  - The band is `ui.render` with `AbovePrompt`. A `Button` takes `label` (its text; children are only a fallback) and `hotkey`.
  - `$.command.run({ command: 'clear' })` works from `onPress`; S2 proceeded (commit 874948d4).
  - `$.model.fork({ prompt, effort? })` takes no timeout. The 90 s cap is a race against `$.clock.after(90000)`.
  - `session.measure` is an event with fields `context`, `rateLimits`, `cost` and `changed`. The shape of `context` is still unrecorded.
  - The engine rejects a `session.start` without a cwd, so a cwd reaches the plugin only as a string.
- **Quiet `tests/validate.sh`** (2026-11-23) — the wrapper prints nothing on success. A criterion that reads its output sets `ANTISLOP_VALIDATE_VERBOSE=1`.
- **Mutation runners** (2026-11-23) — a kit mutation runner exits 0 and prints nothing when every mutant is caught, and prints `no-change: <name>` when a mutant's target text is absent. Never end it with `&& echo`: that leaked a status and failed a criterion (cg-writer).
- **Anchor every text-format parse** (2026-11-23) — a parse of a marker line, header or id must anchor its pattern (`^`, and the id followed by a space). Review found an unanchored match three times on this plan. Test each anchor with a mutant.
- **An unreadable fact is `unknown (<reason>)`** (2026-11-23) — a read that failed is written as `unknown (reason)`, never as `none`, `0` or a value.
- **`pkill -f` kills your own shell** (2026-11-23) — when the pattern also appears in your command text, `pkill -f <pattern>` matches your own shell. Kill by PID, or keep the pattern out of the command.
- **Callers serialize, not the definition** (cg-writer, 2026-11-23) — call `serial()` only from the callers (`/cg-handoff` and the button), never from inside a serial task. A nested `serial()` never settles and blocks every later write for the process.
- **A registered command name must be free** (cg-command-name, cg-honest-docs, 2026-11-23) — `$.command.register` refuses any name that an existing command, skill, alias, built-in or another plugin holds (`handoff` was the owner's skill). Register a name the plugin owns (`/cg-handoff`), catch the refusal, toast it in one line, and make the plugin's own `command.run` hook yield (`next(e)`) when its registration was refused.
- **Check contract prose against the code** (cg-honest-docs, 2026-11-23) — a sentence a contract prescribes word for word is not verified by being prescribed. The cg-honest-docs FAIL came from "the command writes a handoff and clears", which the contract itself wrote and the code did not do (only the button clears). Verify each such sentence before it is written down.
- See also the [project constitution](../constitution.md) for the
  human-ratified version of several of these rules, with rationale.
