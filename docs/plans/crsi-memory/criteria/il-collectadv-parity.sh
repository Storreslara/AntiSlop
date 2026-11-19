#!/usr/bin/env bash
# il-collectadv: with no advisory-outcomes.jsonl, `collect` writes what the <baseline> copy writes,
# apart from `ts` (always new) and the new per-row `escaped` key.
# Usage: bash docs/plans/crsi-memory/criteria/il-collectadv-parity.sh <baseline-commit>
# The project is a temp copy of this clone's .claude/reviewed (read-only source) in a fresh git repo
# with two fix commits; nothing is written outside the temp dir. Prints `parity: ok`.
set -uo pipefail
base="${1:?usage: il-collectadv-parity.sh <baseline-commit>}"
R="$(git rev-parse --show-toplevel)" || exit 2
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/old" "$T/p/.claude"
git -C "$R" archive "$base" bin | tar -x -C "$T/old" || { echo "parity: cannot archive $base"; exit 2; }
[ -d "$R/.claude/reviewed" ] || { echo "parity: no .claude/reviewed in this clone"; exit 2; }
cp -r "$R/.claude/reviewed" "$T/p/.claude/reviewed"
printf '{"pluginVersion":"9.9.9"}\n' > "$T/p/.claude/persona-config.json"
git -C "$T/p" init -q
for id in $(cd "$T/p/.claude/reviewed" && grep -lE '^PASS [^ ]+ [^ ]+ commit: ' -- *.pass | sed 's/\.pass$//' | head -2); do
  GIT_COMMITTER_DATE=2099-01-01T00:00:00Z git -C "$T/p" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "fix($id): late"
done
run() { rm -rf "$T/p/.claude/improvement-ledger"; node "$1" collect --project "$T/p" >/dev/null 2>&1 || return 1
  jq -cS 'del(.ts) | del(.units[].escaped)' "$T/p/.claude/improvement-ledger/signals.jsonl"; }
a="$(run "$T/old/bin/improvement-ledger.js")" || { echo "parity: baseline collect failed"; exit 1; }
b="$(run "$R/bin/improvement-ledger.js")" || { echo "parity: head collect failed"; exit 1; }
n="$(jq '.units | length' <<<"$a")"
[ "$n" -gt 0 ] && [ "$(jq '.totals.escaped_defects' <<<"$a")" -gt 0 ] || { echo "parity: vacuous fixture"; exit 1; }
[ "$a" = "$b" ] || { echo "parity: outputs differ"; diff <(jq . <<<"$a") <(jq . <<<"$b") | head -5; exit 1; }
echo "parity: ok"
