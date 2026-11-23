#!/usr/bin/env bash
# One status line: model, context bar, percent, spec bar, handoff hint; always exit 0.
in=$(cat)
cfg='{}'
dir=$(jq -r '.workspace.project_dir // empty' <<<"$in" 2>/dev/null)
[ -n "$dir" ] && [ -f "$dir/.claude/persona-config.json" ] && cfg=$(jq -c '.statusline // {}' "$dir/.claude/persona-config.json" 2>/dev/null || echo '{}')
out=$(jq -r --argjson cfg "$cfg" '
  def key: (.model.id // "" | ascii_downcase) as $i
    | (["haiku","sonnet","opus","fable"] | map(select(. as $k | $i | contains($k))) | .[0]) // "default";
  ({haiku:100000,sonnet:200000,opus:250000,fable:300000,default:200000} + ($cfg.yellowAtTokens // {})) as $y
  | ($cfg.redAtPercent // 80) as $red
  | (.model.display_name // .model.id // "?" | split(" (")[0]) as $name
  | ($cfg | if has("handoffKey") then .handoffKey else "ctrl+x h" end) as $k
  | .context_window.used_percentage as $p
  | (.context_window.context_window_size // 0) as $w
  | if ($p | type) != "number" then "\($name) ctx n/a\n" else
      (($y[key] // $y.default) as $t
       | (if $w > 0 then ([$t * 100 / $w, $red] | min) else $red end) as $yp
       | (if $p >= $red then 31 elif $p >= $yp then 33 else 32 end) as $c
       | ([($p / 10 | round), 10, 0] | sort | .[1]) as $n
       | "\($name) \u001b[\($c)m\("█" * $n)\("░" * (10 - $n)) \($p | round)%\u001b[0m\n"
         + (if $c != 32 and ($k | type) == "string" and $k != "" then " | \($k) handoff" else "" end))
    end' <<<"$in" 2>/dev/null)
base=${out%%$'\n'*}
hint=""; [ "$out" != "$base" ] && hint=${out#*$'\n'}
spec_line() {
  local sid ptr psid plan id ids m n head cache bar slug
  sid=$(jq -r '.session_id // empty' <<<"$in" 2>/dev/null)
  [ -n "$dir" ] && [ -n "$sid" ] && ptr=$(cat "$dir/.claude/active-spec" 2>/dev/null) || return 0
  psid=${ptr#session=}; psid=${psid%% *}
  plan=${ptr#* plan=}; plan=${plan%% *}
  [ "$psid" = "$sid" ] && [ -d "$dir/$plan/contracts" ] || return 0
  ids=$(cd "$dir/$plan/contracts" && ls *.md 2>/dev/null | grep -v -- '-fix[0-9]' | sed 's/\.md$//')
  m=$(grep -c . <<<"$ids"); [ "$m" -gt 0 ] || return 0
  head=$(git -C "$dir" rev-parse HEAD 2>/dev/null) || return 0
  cache="$dir/.claude/.spec-bar-cache"
  if [ "$(cut -d' ' -f1,2 "$cache" 2>/dev/null)" = "$head $plan" ]; then
    n=$(cut -d' ' -f3 "$cache")
  else
    n=$(git -C "$dir" log --name-only --format=$'\x01%B\x02' 2>/dev/null | awk -v ids="$ids" '
      BEGIN { RS = "\001"; split(ids, a, "\n"); for (i in a) want[a[i]] = 1 }
      { t = $0; sub(/\002.*/, "", t); f = $0; sub(/^[^\002]*\002/, "", f)
        k = split(f, fl, "\n"); out = 0
        for (i = 1; i <= k; i++) if (fl[i] != "" && fl[i] !~ /^docs\/plans\//) out = 1
        if (!out) next
        c = split(t, tk, /[^A-Za-z0-9_-]+/)
        for (i = 1; i <= c; i++) if (tk[i] in want) seen[tk[i]] = 1 }
      END { c = 0; for (i in seen) c++; print c }')
    [ -n "$n" ] && echo "$head $plan $n" > "$cache"
  fi
  n=${n:-0}
  bar=$(printf '%*s' $((n * 5 / m)) '' | sed 's/ /█/g')$(printf '%*s' $((5 - n * 5 / m)) '' | sed 's/ /░/g')
  slug=$(sed 's/^[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}-//' <<<"${plan##*/}")
  printf ' | %s \033[34m%s %s/%s\033[0m' "${slug:0:12}" "$bar" "$n" "$m"
}
spec=$(spec_line 2>/dev/null)
printf '%s%s%s\n' "${base:-ctx n/a}" "$spec" "$hint"
exit 0
