# AntiSlop

<table align="center"><tr><td>
<pre>
######################
######################
----------##----------
--------######--------
------####--####------
----####------###-----
--####----------###---
-###-------------####-
##--------##-------###
##--------##--------##
##--------##--------##
##--------##--------##
##--------##--------##
###-------###------###
-####------####--####-
---###-------######---
---#####-------###----
-####-####------####--
###-----####------####
##--------##--------##
##--------##--------##
##--------##--------##
##--------##--------##
##--------##-------###
-###-------------####-
--####----------###---
----####------###-----
------####--####------
--------######--------
----------##----------
</pre>
</td></tr></table>

A persona-based Claude Code plugin: a thin orchestrator routes each request to
a specialised agent, an independent reviewer gates every unit of code, and
hooks enforce what prompts alone can't. 

## Install

Requires Claude Code >= 2.1.248, `jq` (every hook needs it), `git`, and `gh`
if GitHub Issues is your tracker. Node.js runs `bin/cli.js`; `pipx` is only
for the optional Code Review Graph MCP (`bin/install-deps.sh` installs it).

The status line (`bin/statusline.sh`) and the session handoff (`/antislop:handoff-clear`)
are Claude Code features; other hosts neither show nor load them.

```
/plugin marketplace add Storreslara/AntiSlop
/plugin install antislop@antislop-marketplace
/antislop:install-antislop
```

`install-antislop` runs once per project: it asks which personas you want,
writes `.claude/agents/`, `.claude/persona-config.json` and a
`.claude/settings.json` merge, and verifies the hooks. Confirm with `/agents`.
A local clone works too: `claude --plugin-dir /path/to/clone`. After a plugin
upgrade, resync with `/antislop:update-antislop` (deterministic, no LLM cost).

Codex and Cursor: `node /path/to/AntiSlop/bin/cli.js --target=codex` (or
`--target=cursor`) from your project root scaffolds the four core personas.

## Personas and workflow

Prompt the main session as usual. It runs as the orchestrator, which routes to
the right persona and reports back; you never address personas by name.

| Persona | Model | Role |
|---|---|---|
| `orchestrator` | sonnet | Always on. Main agent; routes, never implements. Set `orchestratorModel` to `inherit` to keep your own session model. |
| `explorer` | haiku | Always on. Structural lookups via the Code Review Graph. |
| `lead-programmer` | haiku | Always on. Implements a dispatched unit TDD-first. |
| `reviewer` | opus | Independent PASS/FAIL verdict; cannot edit code. The core safety property. |
| `spec-master` | opus | Ambiguous goal to spec with machine-checkable criteria. |
| `scribe` | haiku | Wiki, `CONTEXT.md`, ADRs; never touches source. |
| `milestone-auditor` | opus | Audits the plan, not the code; findings only, no verdict. |
| `agent-auditor` | haiku | Read-only observability over agent activity (`/antislop:audit-agents`). |
| `improvement-optimizer` | sonnet | Opt-in (`--personas=improvement-optimizer`). Reads the improvement-ledger digest and drafts fixes as text; read-only tools, cannot edit or run anything. |
| `researcher` | sonnet | Literature search via an arXiv MCP; project-scoped, not a plugin agent. |

The first three are mandatory; the rest are chosen at install. Skipping
`reviewer` removes the only independent check on implementer output and needs
explicit confirmation.

A unit's path: spec-master writes the spec and, for each unit,
a five-field dispatch contract scored by `node bin/contract-score.js
--rubric=v2` before handoff; the orchestrator dispatches lead-programmer;
reviewer returns PASS or FAIL. Implementation starts on `haiku` and climbs an
escalation ladder (`haiku`, `sonnet`, `opus`, two attempts per tier): a tier's
second FAIL moves the unit up automatically, and only the second FAIL on
`opus` stops to ask you (ADR-0040). `/antislop:start-feature-team` runs the
personas as concurrent teammates instead; off by default.

## Configuration

`.claude/persona-config.json`, validated against
`templates/persona-config.schema.json`:

| Key | Default | Meaning |
|---|---|---|
| `testAndLintCommand` | — | Single test+lint command; the stop-gate no longer runs it. |
| `protectedPaths` | — | Globs that need human approval before Write/Edit. |
| `gatedAgents` | `["lead-programmer"]` | Personas whose stop raises a pending-review flag. |
| `defaultImplementerModel` | `haiku` | Tier the escalation ladder starts from. |
| `orchestratorModel` | `sonnet` | Model of the main session (the orchestrator): `sonnet`, `opus`, `haiku` or `inherit` (your own session model). Apply a change with `node <plugin>/bin/cli.js --update --force-render`. |
| `humanReviewMode` | `critical` | Retired (0.32.0): nothing escalates; only session-start's microworld warning reads it. |
| `reviewGating.mode` | `enforce` (`off` on a fresh install) | `off` makes reviewer verdicts advisory and the review gates inert. A fresh install writes `off`; an existing install without the key stays `enforce`. Flip with `/antislop:gate off` or `on`. |

`pluginVersion`, `personaSelection`, `substitutions` and `fileHashes` are
written by install and update; leave them alone. The file is protected: an
edit prompts for confirmation and shows as config drift until committed. A
unit that needs you reaches you as a `needs-human:` note, which the orchestrator
relays with `AskUserQuestion`.

`bash tests/validate.sh`, the usual `testAndLintCommand`, prints only failures,
warnings, skips and unclassified output, then a `Full log:` path; pass
`--verbose` or set `ANTISLOP_VALIDATE_VERBOSE=1` for every line (CI does).
By default it runs the sections in parallel lanes; `--serial` runs them one after another.

## Context guard (experimental)

A "New session with handoff" button (press `1` with an empty prompt) writes a
handoff document and clears the session. It needs Claude Code with function
hooks, and runs from a checkout:

```
cd <repo> && CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 claude --plugin-dir <repo>/context-guard --plugin-dir <repo>
```

Clicking needs the fullscreen renderer: run `/tui fullscreen` first. Without
function hooks the button does not appear, and the typed
`/antislop:handoff-clear` still works. See `context-guard/README.md`.

## Docs

- `CONTEXT.md` — domain glossary. `docs/harness-glossary.md` — gates,
  markers, hooks, dispatch plumbing. `docs/adr/` — decision records.
- `docs/design.md`, `docs/trust-model.md` — residual risks and trust boundary.
- `docs/microworld/README.md`, `docs/microworld-dashboard-capabilities.md` —
  per-unit runnable fixtures and the dashboard.
- `docs/self-improvement-loops.md` — the three feedback loops; Loop C is the
  per-project improvement ledger, driven by `/antislop:improvement-review`.
- `skills/install-antislop/SKILL.md` — full install flow. `CONTRIBUTING.md` —
  contributing; for odd behaviour try `/antislop:update-antislop` first.

Add a persona by dropping a `.md` with a clear `description:` into
`.claude/agents/` (add it to `gatedAgents` if it writes code). To remove
AntiSlop, delete what setup wrote under `.claude/` and `docs/adr/`, revert the
`agent` key and env entry in `.claude/settings.json`, then
`/plugin uninstall antislop`.

## Credits

- [mattpocock/skills](https://github.com/mattpocock/skills) — 12 skills vendored
  under `skills/` (MIT; see `skills/THIRD-PARTY-NOTICES.md`).
- [code-review-graph](https://github.com/tirth8205/code-review-graph) — the
  structural graph MCP `explorer` queries.
- [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills)
  — `coding-discipline` is adapted from it.
