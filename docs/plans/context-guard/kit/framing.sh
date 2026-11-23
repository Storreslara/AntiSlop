# spec-master's measure of consume-handoff.sh's framing: arms a JSON of exactly 9,000 characters (BUDGET)
# in a temp store, runs the real consumer on clear, and prints the injected additionalContext length.
. docs/plans/context-guard/consume-fixture.sh
g=20261123T171502Z-k3v9qa
printf '{"x":"%s"}' "$(head -c 8992 /dev/zero | tr '\0' a)" > "$ST/handoff-$g.json"
echo m > "$ST/handoff-$g.md"; echo "$g" > "$ST/armed"
cg clear
jq -r .hookSpecificOutput.additionalContext "$P/out" | wc -m
