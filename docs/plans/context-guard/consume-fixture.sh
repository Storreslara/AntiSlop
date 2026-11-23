# Sourced by cg-consume criteria (run from the repo root). A temp HOME and a temp
# project $P (antislop persona-config present, so session-start.sh Job 9 runs).
# $ST is the context-guard store for $P. arm <gen> <token> writes the generation
# (json and md, token inside) then arms it; typed <token> [older] writes antislop's
# .claude/handoff/next.md (older: mtime one hour back). cg <source> [shimdir] runs
# context-guard/hooks/consume-handoff.sh (shimdir prepended to PATH), as <source>
# runs antislop's hooks/scripts/session-start.sh; each sets rc and appends stdout
# to $P/out. both <cg-first|as-first> runs both on clear. loads prints how many of
# the two handoffs reached the output (0, 1 or 2).
R=$PWD; export HOME=$(mktemp -d); P=$(mktemp -d)
mkdir -p "$P/.claude/handoff"; echo '{}' > "$P/.claude/persona-config.json"; : > "$P/out"
ST="$HOME/.claude/handoffs/$(printf '%s' "$P" | sed 's/[^A-Za-z0-9]/-/g')"; mkdir -p "$ST"
arm(){ printf '{"gen":"%s","summary":"%s"}\n' "$1" "$2" > "$ST/handoff-$1.json"; printf '# %s\n' "$2" > "$ST/handoff-$1.md"; printf '%s\n' "$1" > "$ST/armed"; }
typed(){ printf '## Work completed\n%s\n' "$1" > "$P/.claude/handoff/next.md"; [ -z "${2:-}" ] || touch -d '-1 hour' "$P/.claude/handoff/next.md"; }
cg(){ printf '{"session_id":"s","hook_event_name":"SessionStart","source":"%s","cwd":"%s"}' "$1" "$P" | (cd "$P" && PATH="${2:+$2:}$PATH" CLAUDE_PROJECT_DIR=$P bash "${CG_HOOK:-$R/context-guard/hooks/consume-handoff.sh}") >> "$P/out" 2>/dev/null; rc=$?; }
as(){ printf '{"session_id":"s","hook_event_name":"SessionStart","source":"%s","cwd":"%s"}' "$1" "$P" | (cd "$P" && CLAUDE_PROJECT_DIR=$P bash "$R/hooks/scripts/session-start.sh") >> "$P/out" 2>/dev/null; rc=$?; }
both(){ if [ "$1" = cg-first ]; then cg clear; as clear; else as clear; cg clear; fi; }
loads(){ echo $(( $(grep -c 'HX-7' "$P/out") + $(grep -c 'CG-7' "$P/out") )); }
# scen <armed-only|typed-only|typed-newer|typed-older|old-consumed> resets both stores
# and sets up one interop case; every case must give loads = 1 after both.
scen(){ rm -rf "$P/.claude/handoff" "$ST"; mkdir -p "$P/.claude/handoff" "$ST"
  case $1 in armed-only) arm g1 CG-7;; typed-only) typed HX-7;;
    typed-newer) arm g1 CG-7; touch -d '-1 hour' "$ST/handoff-g1.json"; typed HX-7;;
    typed-older) arm g1 CG-7; typed HX-7 older;;
    old-consumed) typed HX-0; as clear; sleep 1; arm g1 CG-7;; esac; : > "$P/out"; }
