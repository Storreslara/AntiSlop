---
name: feedback-verify-own-criteria-nonvacuous
description: Before finalizing a spec, RUN each acceptance criterion against the current tree — a criterion that already passes (or trivially passes) is vacuous and gates nothing
metadata:
  type: feedback
---

Run every acceptance criterion I author against the working tree *before*
handing the spec off, and confirm it is currently RED. A criterion that is
already green, or that greps for a string no target file contains, gates
nothing and will be reported as satisfied without the work being done.

**Why:** on the 2026-08-07 commit-anchored-markers spec I wrote
`! grep -rq '<old printf>' hooks/scripts/ commands/ skills/` as a "the old
format is gone" check across four files. Running it revealed the pattern
matched only ONE of the four: one file wraps the same printf across two lines
(so a single-line grep misses it) and another spells a different variant. Three
of the four files could have been left completely un-updated and the criterion
would still have passed. Caught only by executing it, exactly the failure
constitution P1 ("Verify, don't assume") names. Same shape as
lead-programmer's own `feedback_grep_acceptance_line_wrap` memory — but I am the
one who AUTHORS criteria, so the check belongs on my side first.

**How to apply:** prefer one criterion per file over one recursive grep across
a directory. For each, run both halves — the negative (`! grep old`) and the
positive (`grep new`) — and assert the positive currently returns 0 matches.
Multi-line/wrapped source strings are the specific trap: grep is line-oriented,
prose files wrap, so never grep a token longer than a plausible line.
**Second trap - self-reference (2026-08-09, agent-auditor round-2 follow-up):**
when the artifact under test IS the plan document, a whole-file `grep` in a
criterion *counts the criterion's own text*. Writing "the broken pattern is gone:
`! grep -qF '<pattern>' plan.md`" is unsatisfiable the moment the plan quotes
that pattern to explain the defect - and the mirror-image "`grep -c '<marker>'
>= 2`" is already green for the same reason. I hit both, then hit them AGAIN on
the first repair attempt (predicted 3 and 0, measured 4 and 3). The fix is to
scope the grep to the target section, not the file:
`sed -n "/^### <heading>/,/^### /p" plan.md | grep -qF ...`, which structurally
excludes the section the criterion lives in. Also check the marker string is not
already present in the target range for unrelated reasons - `vacuous` was.

**How to apply (self-reference):** any criterion whose target file is the spec
itself must be section-scoped or it is broken by construction. Predict the
expected count, then RUN it; if the measurement disagrees with the prediction,
the criterion is counting itself.

**Third trap - criteria-only sweeps miss PROSE premises (2026-08-10, microworld
dashboard D1).** I ran every criterion in a finalized plan against the tree and
caught one defect (an inherited unsatisfiable grep) — then the orchestrator, doing
a pre-dispatch check, found a *worse* one my sweep structurally could not reach.
D1's prose said "**rewrite** the canonical `## Microworlds` section in place —
same `## ` header, so no new parity-map entry". That section had never existed at
any commit. The criteria were fine; the *narrative* was false, and it drove two
wrong downstream decisions (an affected-file marked conditional that was actually
required, and an acceptance criterion whose stated rationale was the opposite of
what the test proves). Worst part: I already KNEW #130 was unbuilt — I'd noted
"these don't exist yet, that's expected, they're post-conditions" while checking
the very same step's sentinels. The contradiction sat between the prose and the
criteria and I never compared them. Same error then repeated in D9 ("the existing
bundle documentation is updated" — README had zero) and D10 ("those glossary
entries stand" — CONTEXT.md had none).

**How to apply (prose premises):** for every verb in a step that presupposes an
artifact — *rewrite, update, extend, amend, in place, existing, still, preserve,
stands* — run one command proving the artifact exists NOW. `git log -S'<token>'
-- <file>` is the decisive check: empty output means it never existed at any
commit, not merely that it is absent today. Do this especially when the step
inherits language from a plan whose units were never built; a closed-in-favour-of
issue is a *specification*, never an artifact. And when a step edits a file with a
derived-list drift guard (`canonicalHeaders()` in
`tests/adapter-protocol-parity.test.js`), read the guard before asserting whether
a map entry is needed — the guard, not the plan, decides.

**Fourth trap - a criterion can be runnable, correct-shaped, and still evaluated
at the WRONG MOMENT (2026-08-10, microworld dashboard R2/D1/D2/D9).** I wrote
"asserts `git diff --name-only` includes `.claude/persona-config.json`" as the
proof that `bin/cli.js --update` had been run. It can never pass. The reviewer
may only write a PASS marker on a fully-committed tree (`git diff --quiet HEAD`
exits 0), so by the time any criterion is evaluated the bare working-tree diff
is **empty by construction**. Worse, it fails silently - `grep` just finds
nothing - so the reviewer either hand-improvises a substitute or fails the unit
on a technicality. Four occurrences shipped in one "finalized" plan.

This is NOT the vacuous-criterion trap or the prose-premise trap. Each criterion
was individually runnable and individually true-shaped; I authored them against
a mental model of the working tree *mid-implementation* and they were executed
*after the commit that empties it*. Running them at authoring time does not
catch it either, because mid-authoring the tree is often dirty and they appear
to work.

**How to apply (lifecycle):** ask of every criterion "at what moment does the
reviewer run this, and what is true of the tree then?" The tree is COMMITTED and
CLEAN. So: never phrase a criterion against `git diff`, `git diff --name-only`,
or `git diff --stat`. Instead:
- to prove the unit CHANGED X - assert what X now **contains** (sentinel string,
  parsed value, regenerated version stamp);
- to prove the unit did NOT need to change Y - assert Y still contains its
  **expected prior value**, quoted literally with `grep -F`.
Content assertions also beat the range-relative form (`git diff <base>..HEAD`):
a spec is authored before dispatch so no baseline SHA exists to hard-code, and
range-relative breaks on multi-commit units, FAIL->fix cycles, and rebases.
`git status --porcelain` compared before/after a command *within* the review is
fine - that is a delta measured inside the review, not a claim about the commit.

**Fifth trap - the criterion's own SHELL QUOTING can make it vacuous
(2026-08-11, gh138 debug spec).** Verifying eight criteria, C4 flipped from RED
to GREEN between two runs of what looked like the same command. Cause: I had
written the pattern in **double quotes**, and this repo's prose is full of
backticked identifiers — so bash read `` `lead-programmer` `` and `` `run.sh` ``
as **command substitution**. Both expanded to empty, the regex silently
collapsed from `` `lead-programmer`[^.;]*executes `run\.sh` `` to
`[^.;]*executes `, and it matched the *unfixed* file. A criterion that passes on
broken input is the exact thing this memory exists to prevent, and here the bug
was in the quoting, not the logic. Always single-quote grep patterns; on a
backtick-heavy repo, double quotes are a live landmine.

**Related shipping trap, same session:** a markdown **table** is the wrong
container for criteria. Table cells need `\|` escaping, and a code span
containing literal backticks terminates early — so the *published* command
stops being the *verified* one. Ship criteria as a fenced `sh` block, then
extract the block back out of the finished document and run it verbatim. That
last step is the only proof that what a dispatched agent will copy is what I
actually tested.

**Sixth trap - a DELETION check can destroy the very rule it claims to protect
(2026-08-13, gh348 finalization).** I shipped `C9.7 ADR-0003's hivemind split is
not violated: spec-master still never runs to-tickets. `grep -c "to-tickets"
agents/spec-master.md` returns 0.` Both halves are individually sensible and the
criterion is runnable — but the file's three occurrences are all *correct*
statements, and one of them IS the prohibition ("You never run `to-tickets` on
any path (ADR-0003 preserved)"). Satisfying it literally deletes the rule it
names. Vacuity is not the only failure mode: a criterion can be aggressively
non-vacuous and still be **backwards**.

**How to apply (deletion vs survival):** when a criterion's prose says a rule
*survives* but its command says a string is *absent*, they are in conflict —
always. Ask which the rule's own text looks like. If the persona corpus states
the rule using the token being greppped, the correct form is a **survival pin**
(`grep -c '<the rule sentence>'` returns 1, RED-provable by mutation: deleting
the rule makes it 0), not a deletion check. Reserve `== 0` for tokens that are
purely the *defect* — an expired date, a superseded phrase, a false claim.

**Seventh trap - `grep -c` on a line-joined file is a BOOLEAN, not a tally
(same session).** The house line-join idiom `tr '\n' ' ' < f | tr -s ' ' | grep
-c 'phrase'` collapses the file to ONE line, so it returns 0 or 1 forever. A
plan recorded baselines of "2" for it; the real joined `grep -c` was 1 and the
*occurrence* count (`grep -o ... | wc -l`) was 2. The criterion still gated
correctly (it demands 0, and stays at 1 until every occurrence is gone — which
is exactly why the join is load-bearing versus a naive line-grep that goes green
after the first fix), but the recorded baseline was unreachable, so anyone
re-deriving it would think the criterion was broken. State which command
produces which number, and use `grep -o | wc -l` whenever the baseline is a
count rather than a presence.

**Eighth trap - a criterion can pass because a DIFFERENT FILE emits the same
signal (2026-08-14, gh336/#289 Step 1).** C1.12 asserted that
`--personas=researcher` with no `substitutions.arxivMcpLaunch` "exits 1 and
stdout contains `could not be rendered`". The premise was false —
`renderCleanBody`'s `arxiv` branch treats a `null` *or* `undefined` launch as
**fallback mode** (`applyArxivFallback` strips `mcpServers:` and inserts a
WebFetch/WebSearch note), so `researcher.md` renders fine and `--update`
exits 0. Two existing tests (`tests/cli-backfill.test.js:51`, `:1320`) already
depended on that success. The dangerous part: my first repro fixture deleted
the whole `substitutions` object, and it DID exit 1 printing `could not be
rendered` — for `explorer.md`, whose `graph` kind throws on a missing
`graphMcpLaunch`. Had I stopped there I'd have "confirmed" a criterion that is
false, because the exit code and the stdout token are both **file-agnostic
aggregates** over a whole render loop.

**How to apply (attribution):** when a criterion asserts a process-level signal
(exit code, a summary line, a total count) as evidence about ONE named
artifact, the criterion must also pin the *attribution* — assert the specific
file's own state (exists / does not exist, contains sentinel), and build the
fixture so no other input can emit the same signal. Here that means the
fixture MUST record a `graphMcpLaunch` so `explorer.md` cannot fail for an
unrelated reason. Sibling of the vacuity traps but distinct: the command runs,
the assertion is true, and it is still **measuring the wrong thing**.

**Ninth trap - the tool under test can SELF-REPAIR the fixture you armed
(2026-08-14, gh338/#291 Step 2, the C2.5 sibling of trap eight).** Sweeping for
the same stale premise elsewhere, I found C2.5 carried it too, and corrected it
to require a missing `graphMcpLaunch` — the genuinely reachable exit-1 path.
Building the fixture by *deleting* `substitutions.graphMcpLaunch` from an
already-wired project exits **0**, not 1: `backfillSubstitutionsFromDisk`
reverse-engineers the field straight back out of the already-rendered
`explorer.md` (`deriveMcpLaunchFromDisk`), and the fixture ends with the key
re-recorded. Only a *never-wired* project — the destination file still holding
its literal `<REAL_LAUNCH_COMMAND_...>` placeholder, which is the one condition
that makes backfill decline — actually reproduces the refusal.

**How to apply (fixture durability):** an "absent config" fixture is only valid
if the tool cannot re-derive that config from elsewhere. Before pinning one,
grep for a backfill/migrate/derive-from-disk path over the same field, and arm
the fixture at the source the backfill reads, not just the config file. Then
run it and confirm the key is still absent AFTERWARDS — the giveaway here was
diffing `persona-config.json` post-run. Generalizes past this repo: any
idempotent/self-healing tool will quietly heal a negative fixture, so "I
deleted X and it still passed" is evidence about the fixture, not the code.

**Tenth trap - a criterion the AUTHORING PASS itself turns green (2026-08-15,
microworlds Steps 12-15).** I wrote C15.5 `test "$(grep -c '^### Step ' plan.md)"
= 15` and labelled its baseline RED "(11 step headings, not 15)". By the time I
ran it, it was GREEN — because appending Steps 12-15 *is* what took the count
from 11 to 15, and I had already done that in the same pass. Distinct from the
self-reference trap (trap two): nothing was counting its own text. The criterion
was correct, section-scoping was irrelevant, and it was measuring the right
thing — but the *authoring act* performed the work the criterion checks, so it
gates nothing for the implementer.

**How to apply (self-satisfaction):** for any criterion whose target is an
artifact THIS pass edits, run it *after* your last edit, never against the tree
you remember from before drafting. If it is green, it is a **guard** (proves
scope was not exceeded / nothing was renumbered) and must be labelled one — not
a change-proof. Guards are legitimate and worth keeping; silently mislabelling
one as RED is what lies to the implementer about what can fail.

**Same session, trap five and trap "wrapped literal" both recurred and were
caught only by running the commands:** C13.7 greped `PASS <task-id> <UTC
ISO-8601 timestamp> commit:` and returned 0, because that literal is WRAPPED
across `templates/persona-protocol.md:233-235`. I have written this rule down
before and still did it. The mechanical fix that works: prefer a pattern short
enough to be certain it fits one line (`commit: <sha|none> criteria:`, count 1),
and pair it with a second short pin so a reflow cannot silently null both.
C15.4 likewise needed rewriting because the source sentence carried an
apostrophe AND a double quote in backtick-dense prose — the safe move is to
pick a fragment containing **no quote characters at all**.

**Eleventh trap - a criterion can name a REAL, PASSING test that does not probe
what the step changes (2026-08-15, marker-commit-attribution C4.5).** Step 4
corrected marker-format prose in `templates/persona-protocol.md` and both
adapter ports, and I listed `node tests/adapter-protocol-parity.test.js` exits 0
among its criteria. The test exists, runs, and passes — and it is **irrelevant
to that step**. Reading its probe list shows it asserts section *headings* plus
an `ESCALATION_PROBES` array of escalation-prose artifacts (`Comprehension
material only`, `QUIZ.md`, the `quiz:` tokens). Nothing in it touches marker
format, so marker-format divergence between `adapters/codex/` and
`adapters/cursor/` is undetected by any test in the repo. The step was still
gated — sibling criteria greped the changed prose directly in each port — but
the plan implicitly credited C4.5 with regression cover it never had. Surfaced
by an explorer relay, then confirmed by reading the file.

Distinct from trap eight (attribution): there the signal was real but came from
the wrong file. Here the named test is simply **about a different subject**, and
its name (`adapter-protocol-parity`) is what makes the error easy — "parity" reads
as total parity when the implementation is a hand-maintained probe list.

**How to apply (probe-list, not test-name):** before citing an existing test as a
criterion, open it and read what it actually asserts. Named suites in this repo
are curated allowlists (`ESCALATION_PROBES`, `canonicalHeaders()`, the per-port
`{ probe } | { deferred }` maps), not exhaustive comparators — and a `deferred`
entry is a documented hole that passes by design. If the suite does not probe
your step's subject, either add a probe or explicitly label the criterion an
*unrelated-regression guard*, and never let a reader infer it covers the change.
The generalization: a green test proves what it probes, and the burden is on me
to know which.

**Twelfth trap - a criterion the IMPLEMENTER is not permitted to run
(2026-09-04, persona-audit spec).** I authored `grep -c 'mkdir -p
.claude/reviewed' agents/reviewer.md` as a survival pin. Running it, my own
Bash call was refused by `reviewed-path-gate.sh`: the gate scans command TEXT,
and the marker directory appearing inside a quoted word is a write-position
match for every non-reviewer identity. The criterion is perfectly correct and
perfectly unrunnable by the lead-programmer who must verify its own work — the
reviewer could run it (it holds the grant), so this would have surfaced as a
mysterious mid-unit block rather than a clean failure. Distinct from every
earlier trap: the command is right, the target is right, the measurement is
right, and the AUTHOR'S OWN IDENTITY is what makes it unexecutable.

**How to apply (executability by identity):** before shipping a criterion,
ask "which identity runs this, and is that identity permitted to?" Never quote
`.claude/reviewed/` (or any other gated path) inside a criterion — pin a
neighbouring fragment instead (`mkdir -p` alone worked). The general rule: a
criterion must be runnable by the persona that will be held to it, not merely
by me. Running each criterion myself catches this for free, which is the whole
argument for running them.

Same session, **traps five/seven/wrapped-literal recurred together and all
five defects were found ONLY by executing the commands**: two greps pinned
`no append/rotation mechanism`, which WRAPS in both target files (returned 0,
vacuous); `state_(append|write)_unit_marker` already matched twice
(green before any work); and a port assertion greped a token both ports
already contained. Five defective criteria in one authoring pass, zero
detectable by re-reading. The measured lesson is not "be careful" — it is
that re-reading a criterion has never once found one of these, and running it
has found every one.

**Thirteenth trap - a COUNT pin is unsatisfiable when the literal serves more
than one domain, and is satisfiable by the WRONG edit (2026-09-10, fable
gate-audit Step 5 / issue #452).** I shipped "exactly **one** occurrence of
`[A-Za-z0-9._#-]` and exactly **one** of the `[^a-zA-Z0-9._-]` sanitizer
remain under `hooks/scripts/` (both in `lib/state-access.sh`)" as an M5
single-source-of-truth check. `task-master` bounced it mid-flight. Three
separate defects, all invisible to re-reading:
- **Unsatisfiable.** The sanitizer literal has 5 occurrences and only 2 are
  unit-id sanitizers; the other 3 sanitize `agent_id`/`session_id`
  (`lib/stop-gate-core.sh:527`/`:548`, `session-start.sh:35`). A count of 1 is
  unreachable without a behaviour change in a domain the step never scoped.
- **Blind to its own scope.** A THIRD spelling existed —
  `human-decision-gate.sh:76`'s `[A-Za-z0-9_][A-Za-z0-9_#.-]*` — matched by
  neither grep behind the criterion. Neither count would have registered its
  migration either way. Two call sites were also missing from the step
  (`dispatch-hygiene.sh:369`, `lib/stop-gate-core.sh:260`): the real census
  was 8 sites / 7 files / 3 spellings, not the "six sites" the prose claimed.
- **Satisfiable backwards.** A bare count of 3 for the sanitizer is reachable
  by editing an `agent_id` line instead of a unit-id line — the exact opposite
  of the fix, passing the gate. Sibling of trap six (backwards), but the
  mechanism is the count's *anonymity*, not a deletion.

**How to apply (allowlist, never tally):** a "single source of truth" claim is
a claim about WHICH lines survive, so express it as a file/line **allowlist**
with a per-line discriminator (here: the assigned variable name), never as a
total. Before pinning any such criterion, run the broad detector
(`git grep -nE '\[\^?[^]]*[Aa]-[Zz][^]]*\]' -- <dir>`) and **classify every
hit by domain** — the count of hits is never the count of in-scope sites. Then
enumerate the out-of-scope hits in the plan as an explicit "do not touch"
table, or the implementer will migrate them to make the number come out.
Two corollaries: pin the allowlist as a standing TEST (here
`tests/state-access-constraints.test.sh`, run by `validate.sh`, hence by every
later step's merge gate) so a later unit cannot regress an already-PASSed pin;
and require a mutation control naming specifically the sites the original
criterion could not see.

**Companion lesson - "interpolate the shared constant" can silently TIGHTEN a
gate.** Step 5 said `human-decision-gate.sh` "interpolates `UNIT_ID_CHARCLASS`
into that regex". Read as substituting the whole `UNIT_ID_RE`, that newly
rejects a leading-`_` id and caps length at 64 — inside a *sanctioned-write
allowance*, i.e. it denies a marker write that succeeds today. When a
refactor unifies a grammar, say explicitly which PARTS unify (here: the tail
character class only, leaving the leading class and quantifier alone) and pin
the no-tightening property as a before/after-equal criterion. Grammar
divergence is rarely only about the character set — check the anchor, the
first-character class, and the length bound too.

**Wrapped-literal recurrence #4, and the rule that finally follows from it
(2026-09-26, item11 amendment).** I shipped `git grep -c "single-use escape
hatch" -- docs/harness-glossary.md` is 0 as a "the false claim is gone" check.
It returns **no match today**: the phrase wraps at *both* target sites
(`:648-649`, `:851-852`), so it would have passed vacuously before any work, and
the paired positive check I added alongside it was 0 too — both halves null.
Fixed by grepping the single hyphenated token `single-use`, which occurs exactly
twice in the whole file, both at the target sites, making 0 an exact target.
**Default rule, not a caution: never grep a multi-word phrase in prose. Grep one
hyphenated or backticked token, confirm its whole-file occurrence count first,
and only pin a count you have measured.** Same session also caught a `git diff
--quiet HEAD` cascade check that was unsatisfiable because another unit's work
was uncommitted in the tree — see [[feedback-baselines-expire]]; the fix is a
dispatch-time baseline delta, never a clean-tree assertion.

Trap 14 (ocigf-4, 2026-10-05): a smoke criterion that narrows PATH to `/usr/bin:/bin` is host-dependent, because tools like jq can live in ~/.local/bin and an earlier check fails first. Build a PATH from symlinks to `command -v` of exactly the tools you need; that also guarantees the absent tool is absent on any host. Run it on THIS host before handoff. CHK12 claimed coverage and was wrong.

Trap 15 (sp-recheck, 2026-11-20): `grep -c '^OK +\(tag\)'` pinned to `1` cannot pass when the suite reuses one tag across several `want` lines (unit-bookkeeping.test.sh does: l2-b6 x4). Use `o=$(suite) && grep -cm1 ... <<<"$o"` (exit-gated, deduped). Also: a `cmp` placed AFTER `--update --force-render` is tautological for a registered copy (the renderer just rewrote it, or exited 2 on divergence); put the cmp BEFORE the render.

**Fourteenth trap - a `grep -c` whose wanted count is `0` exits 1.** If it is the
LAST command of a `run:` line, "exit: 0 / stdout: `0`" can never both hold
(ms-install FAIL 2026-11-23, criterion 2 ending `| grep -c '^FAIL'`). Append
`|| true`, and prove the guard is not vacuous with a canned-input criterion that
feeds the same pipeline a FAIL line. Also: `review-precheck.sh` ignores any
contract-level "Prefix every run with" line - every `run:` must be self-contained
(source a committed fixture instead).

See [[feedback-no-forced-changes]], [[feedback-baselines-expire]],
[[technique-zero-usage-is-not-evidence]],
[[verify-deferred-issue-premises]],
[[docs-units-need-claim-anchored-criteria]], and
[[project-drift-check-idiom-broken]].

**Trap 14 (2026-11-24, hl-wave-small FAIL):** criteria written as prose
("run: `cmd` prints `5`") with no indented `exit:`/`stdout:` lines are
unreadable by `review-precheck.sh`: `crit_items` cuts the command at the
LAST backtick on the run line (gluing the prose in) and reads want=none, so
every criterion FAILs even on correct code, costing a full review round.
Write `N. run: \`cmd\`` with nothing after the closing backtick except
`(Bash tool timeout 600000)`, then `   exit: N` and `   stdout: \`x\`|empty`.
Verify by running `review-precheck.sh <unit> <commit-with-contract>
--contract <path> --criterion <n>` on each criterion before handoff.
