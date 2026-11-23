# Changelog

## [Unreleased]

- Plugin skeleton (cg-scaffold): manifest, hooks, stub register and consume-handoff, scaffold test.
- consume-handoff (cg-consume): delivers the armed handoff once on /clear, yields to a typed next.md or an antislop consumed handoff, tests and interop test.
- consume-handoff hardening (cg-consume-harden): exits untouched on a symlinked store, armed, handoff file or archive dir; a partial archive loads nothing, empties armed and prints one systemMessage notice.
- handoff writer (cg-writer): `/handoff [disarm]` writes handoff-<gen>.md and .json from a 90 s no-tools fork (degraded git-facts handoff when unanswered), arms last, sets a pending typed next.md aside; serial FIFO writes (serialization is in the callers only; no project directory writes nothing).
- handoff document (cg-handoff-doc): facts collected by code (git, active plan units, pending-review and WIP counts) plus the fork's nine-heading summary; secrets scrubbed, unknown shas marked, summary over 6000 characters or missing headings degrades, minified JSON trimmed to 9000 characters, md rendered from the same object; an unreadable fact reads `unknown (reason)` and is listed under `facts.unreadable`; the scrub also covers suffixed secret names, `sk-proj-` keys, Bearer tokens and URL credentials, and runs on the facts; Goal is capped at 600 and Next step at 1500 characters, the facts at 3200; the newer of a unit's `.pass` and `.fail` wins.
