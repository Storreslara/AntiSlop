#!/usr/bin/env bash
# Status line: model, 10-cell context bar, percent; always exit 0.
in=$(cat)
cfg='{}'
dir=$(jq -r '.workspace.project_dir // empty' <<<"$in" 2>/dev/null)
[ -n "$dir" ] && [ -f "$dir/.claude/persona-config.json" ] && cfg=$(jq -c '.statusline // {}' "$dir/.claude/persona-config.json" 2>/dev/null || echo '{}')
out=$(jq -r --argjson cfg "$cfg" '
  def key: (.model.id // "" | ascii_downcase) as $i
    | (["haiku","sonnet","opus","fable"] | map(select(. as $k | $i | contains($k))) | .[0]) // "default";
  ({haiku:100000,sonnet:200000,opus:250000,fable:300000,default:200000} + ($cfg.yellowAtTokens // {})) as $y
  | ($cfg.redAtPercent // 80) as $red
  | (.model.display_name // .model.id // "?") as $name
  | .context_window.used_percentage as $p
  | (.context_window.context_window_size // 0) as $w
  | if ($p | type) != "number" then "\($name) ctx n/a" else
      (($y[key] // $y.default) as $t
       | (if $w > 0 then ([$t * 100 / $w, $red] | min) else $red end) as $yp
       | (if $p >= $red then 31 elif $p >= $yp then 33 else 32 end) as $c
       | ([($p / 10 | round), 10, 0] | sort | .[1]) as $n
       | "\($name) \u001b[\($c)m\("█" * $n)\("░" * (10 - $n)) \($p | round)%\u001b[0m")
    end' <<<"$in" 2>/dev/null)
printf '%s\n' "${out:-ctx n/a}"
exit 0
