#!/usr/bin/env bash
# SessionStart. Its jobs (each marked "# Job N:" below) are all no-ops if this project never ran
# install-antislop (no persona-config.json):
#  1) Record this session's starting HEAD sha, so stop-gate.sh can tell
#     whether commits happened this session even when the tree ends clean.
#  2) Drift check: compare persona-config.json's stamped pluginVersion
#     against the installed plugin's own current version, and surface one
#     line of context on mismatch pointing at `--update`.
#  3) Anti-drift re-anchor: on `source` == resume|compact ONLY (not
#     startup/clear, where the main session's persona (orchestrator) already
#     carries the protocol inlined in its own body, so it's freshly in
#     context), re-inject .claude/protocol-digest.md as
#     additionalContext. Compaction/resume is precisely when a long-running
#     session (the orchestrator's main session most of all - it has no
#     maxTurns cap) is likely to have summarized the shared protocol away;
#     this is a recency boost for the rules most prone to drifting, not a
#     substitute for the full protocol doc.
# NOTE: verify the additionalContext output shape against this Claude Code
# version's actual SessionStart hook contract on first real use - the
# hookSpecificOutput.additionalContext form is the documented mechanism, but
# wasn't re-verified empirically the way the agent-namespacing behavior was.
# The `source` field (startup/resume/clear/compact) is per Claude Code's
# documented SessionStart hook contract - reconfirm if this ever drifts.
set -euo pipefail

input="$(cat)"
project_dir="${CLAUDE_PROJECT_DIR:-.}"
dot="${project_dir}/.claude"
config="${project_dir}/.claude/persona-config.json"
[ -f "$config" ] || exit 0

source "$(dirname "${BASH_SOURCE[0]}")/lib/state-access.sh"

raw_session_id="$(echo "$input" | jq -r '.session_id // "unknown"' 2>/dev/null || echo unknown)"
session_id="${raw_session_id//[^a-zA-Z0-9._-]/_}"
baseline_file="${project_dir}/.claude/.session-baseline.${session_id}"

# Write session baseline (create-only-if-absent semantics via state-access.sh)
head_sha="$(git -C "$project_dir" rev-parse HEAD 2>/dev/null || true)"
[ -n "$head_sha" ] && state_write_session_baseline "$session_id" "$head_sha"

context_parts=()

adapted_version="$(jq -r '.pluginVersion // empty' "$config" 2>/dev/null || true)"
current_version=""
if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && [ -f "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json" ]; then
  current_version="$(jq -r '.version // empty' "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json" 2>/dev/null || true)"
fi

if [ -n "$adapted_version" ] && [ -n "$current_version" ] && [ "$adapted_version" != "$current_version" ]; then
  if [ "$(printf '%s\n%s\n' "$adapted_version" "$current_version" | sort -V | head -n1)" = "$current_version" ]; then
    context_parts+=("antislop plugin is v${current_version}, OLDER than the v${adapted_version} this project was adapted at - --update will refuse the downgrade. Ask the user to run: claude plugin update antislop@antislop-marketplace --scope <scope>")
  else
    context_parts+=("antislop plugin is v${current_version} but this project was adapted at v${adapted_version} - run /antislop:update-antislop to resync (cheap, deterministic).")
  fi
fi

if [ "$(jq -r '.reviewGating.mode // "enforce"' "$config" 2>/dev/null || echo enforce)" = "off" ]; then
  context_parts+=("review gating: off - reviewer verdicts are advisory; review-enforcement hooks are inert. Still armed: protected-paths.sh, harness-integrity-gate.sh and config-drift detection, reviewed-path-gate.sh, and the reviewer-dispatch identity and privileged-name guards.")
fi

source_type="$(echo "$input" | jq -r '.source // empty' 2>/dev/null || true)"
digest_file="${project_dir}/.claude/protocol-digest.md"
if { [ "$source_type" = "resume" ] || [ "$source_type" = "compact" ]; } && [ -f "$digest_file" ]; then
  context_parts+=("$(cat "$digest_file")")
fi

# Job 4: Microworld layer status reporting (per D5)
human_review_mode="$(jq -r '.humanReviewMode // empty' "$config" 2>/dev/null || true)"
[ -n "$human_review_mode" ] || human_review_mode="critical"

# Count bundles and watch-map entries
bundle_count=0
[ -d "${project_dir}/microworlds" ] && bundle_count=$(find "${project_dir}/microworlds" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)

watchmap_count=0
watchmap_file="${project_dir}/tests/watch-map.json"
if [ -f "$watchmap_file" ]; then
  watchmap_count=$(jq -r '.entries | length' "$watchmap_file" 2>/dev/null || echo 0)
fi

# Find orphaned .escalated markers (marker exists but packet directory absent)
orphaned_markers=()
reviewed_dir="${project_dir}/.claude/reviewed"
if [ -d "$reviewed_dir" ]; then
  for marker in "$reviewed_dir"/*.escalated; do
    [ -f "$marker" ] || continue
    task_id=$(basename "$marker" .escalated)
    packet_dir="${project_dir}/.claude/human-review/${task_id}"
    if [ ! -d "$packet_dir" ]; then
      orphaned_markers+=("$task_id")
    fi
  done
fi

# Emission logic per D5 emission rules
microworld_msg=""
if [ ${#orphaned_markers[@]} -gt 0 ]; then
  # always warn on orphaned markers, regardless of humanReviewMode
  orphaned_list=$(printf ', %s' "${orphaned_markers[@]}" | sed 's/^, //')
  microworld_msg="Orphaned .escalated marker(s): ${orphaned_list} (packet directory missing)"
elif [ "$human_review_mode" != "off" ]; then
  if [ "$bundle_count" -eq 0 ]; then
    microworld_msg="humanReviewMode: $human_review_mode but zero microworld bundles present"
  else
    microworld_msg="Microworld status: $bundle_count bundle(s), $watchmap_count watch-map entry(ies)"
  fi
fi

if [ -n "$microworld_msg" ]; then
  context_parts+=("$microworld_msg")
fi

# Job 5: Unit A backstop - surface any deferred microworld-rerun result that
# no Stop/SubagentStop already reported this session (hooks/scripts/lib/
# stop-gate-core.sh's "deferred result surfacing" block is the PRIMARY
# channel; this is what still fires if that channel never ran - e.g. a
# session that ends without a gated agent's Stop, or a future
# `reviewGating.mode: off`). Shares the SAME line-count watermark file
# stop-gate.sh advances, so whichever channel sees a result first reports
# it and this one does not re-announce it on a later SessionStart.
microworld_audit="${project_dir}/.claude/microworld-audit.log"
microworld_watermark="${project_dir}/.claude/.microworld-results-reported"
if [ -f "$microworld_audit" ]; then
  total_lines=$(wc -l 2>/dev/null < "$microworld_audit" || echo 0)
  last_reported=0
  [ -f "$microworld_watermark" ] && last_reported="$(cat "$microworld_watermark" 2>/dev/null || echo 0)"
  case "$last_reported" in ''|*[!0-9]*) last_reported=0 ;; esac

  if [ "$total_lines" -gt "$last_reported" ]; then
    broken="$(tail -n "+$((last_reported + 1))" "$microworld_audit" 2>/dev/null \
      | grep -v ' result=pass ' \
      | grep -o 'unit=[^ ]*' | cut -d= -f2 | paste -s -d' ' - || true)"
    printf '%s\n' "$total_lines" 2>/dev/null > "$microworld_watermark" || true
    if [ -n "$broken" ]; then
      context_parts+=("Microworld deferred result(s) not yet surfaced this session: bundle(s) broken - ${broken} (see .claude/microworld-audit.log)")
    fi
  fi
fi

# Job 6: self-report tally (Step 7b) - surfaced only when any count is
# non-zero, so a clean session never sees this line. bin/harness-integrity.sh
# is resolved relative to THIS script's own location, not project_dir - it
# ships alongside hooks/scripts/ in the antislop repo itself and in a
# marketplace-plugin install (both keep the hooks/scripts/../../bin/ layout),
# but is not mirrored into a standalone-scaffolded project's .claude/, so it
# silently no-ops there (same limitation gh415 shipped bin/harness-integrity.sh
# with).
harness_integrity_bin="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/bin/harness-integrity.sh"
self_report_line=""
if [ -f "$harness_integrity_bin" ]; then
  self_report_line="$(bash "$harness_integrity_bin" "$project_dir" \
    --self-report "$(cat "$baseline_file" 2>/dev/null || true)" 2>/dev/null || true)"
fi
if [[ $self_report_line =~ wip-sentinels=([0-9]+)\ defers=([0-9]+)\ skips=([0-9]+)\ abandoned-unrecorded=([0-9]+) ]]; then
  # abandoned-unrecorded (group 4) is a documented, permanent constant 0 -
  # bin/harness-integrity.sh:31-44 explains why it cannot be reliably
  # computed from the current skip: log format. Never check it here; doing
  # so would silently reintroduce a dead disjunct that can never fire.
  if [ "${BASH_REMATCH[1]}" != 0 ] || [ "${BASH_REMATCH[2]}" != 0 ] \
     || [ "${BASH_REMATCH[3]}" != 0 ]; then
    context_parts+=("Self-report (since session baseline): ${self_report_line}")
  fi
fi

# Job 7: disarm-surface config-drift report (Step 4, RD3) - report only,
# NEVER blocks (no hook blocks on drift since lp-stopgate). Reuses the same harness-integrity.sh binary and baseline
# sha Job 6 already resolved.
config_drift_line=""
if [ -f "$harness_integrity_bin" ]; then
  config_drift_line="$(bash "$harness_integrity_bin" "$project_dir" \
    "$(cat "$baseline_file" 2>/dev/null || true)" 2>/dev/null || true)"
fi
if echo "$config_drift_line" | grep -q ' config=drift '; then
  drifted_fields="$(echo "$config_drift_line" | grep -oE 'fields=[^ ]*' | cut -d= -f2)"
  context_parts+=("Disarm-surface config drift since session baseline: ${drifted_fields:-unknown} (report only; see docs/plans/2026-08-25-harness-trust-gaps.md Step 4).")
fi

# Job 8: one-time prompt to rescore the improvement ledger after a plugin
# version change. Never creates the ledger dir; any failure is ignored.
il_dir="${dot}/improvement-ledger"
il_version="$(printf '%s' "$adapted_version" | tr -d '[:space:]')"
if [ -d "$il_dir" ] && [ -n "$il_version" ]; then
  il_seen="$(tr -d '[:space:]' 2>/dev/null < "${il_dir}/.version-seen" || true)"
  [ -n "$il_seen" ] || il_seen=none
  if [ "$il_seen" != "$il_version" ]; then
    context_parts+=("improvement-ledger: plugin version changed ${il_seen} -> ${il_version}; run /antislop:improvement-review to rescore and draft proposals")
    printf '%s\n' "$il_version" 2>/dev/null > "${il_dir}/.version-seen" || true
  fi
fi

# Job 9: on /clear, load a pending .claude/handoff/next.md once. Move it to
# consumed/ first and read the moved copy; if the move fails nothing is loaded,
# so the handoff can never load twice. Never fails the session start.
handoff_next="${dot}/handoff/next.md"
if [ "$source_type" = "clear" ] && [ -f "$handoff_next" ]; then
  if mkdir -p "${dot}/handoff/consumed" 2>/dev/null \
    && handoff_moved="$(mktemp "${dot}/handoff/consumed/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX.md" 2>/dev/null)" \
    && mv -f "$handoff_next" "$handoff_moved" 2>/dev/null; then
    handoff_text="$(cat "$handoff_moved" 2>/dev/null || true)"
    [ -z "$handoff_text" ] || context_parts+=("session handoff:
${handoff_text}")
  fi
fi

if [ "${#context_parts[@]}" -gt 0 ]; then
  joined="$(printf '%s\n\n' "${context_parts[@]}")"
  jq -n --arg msg "$joined" '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $msg}}'
fi
exit 0
