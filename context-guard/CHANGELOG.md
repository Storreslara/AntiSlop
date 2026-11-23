# Changelog

## [Unreleased]

- Plugin skeleton (cg-scaffold): manifest, hooks, stub register and consume-handoff, scaffold test.
- consume-handoff (cg-consume): delivers the armed handoff once on /clear, yields to a typed next.md or an antislop consumed handoff, tests and interop test.
- consume-handoff hardening (cg-consume-harden): exits untouched on a symlinked store, armed, handoff file or archive dir; a partial archive loads nothing, empties armed and prints one systemMessage notice.
