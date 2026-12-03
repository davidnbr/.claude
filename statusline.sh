#!/usr/bin/env bash
# Claude Code status line (bash twin of statusline-command.ps1): two lines, ANSI colored, no network calls.
# Input schema: https://code.claude.com/docs/en/statusline.md
input=$(cat)
j() { printf '%s' "$input" | jq -r "$1" 2>/dev/null; }

e=$'\033'; R="${e}[0m"; D="${e}[2m"
C_MODEL="${e}[36m"; C_EFF="${e}[35m"; C_CTX="${e}[33m"; C_COST="${e}[32m"
C_DIR="${e}[34m"; C_CLEAN="${e}[92m"; C_DIRTY="${e}[91m"; C_WARN="${e}[91m"
SEP="${D} | ${R}"

model=$(j '.model.display_name // "unknown"')
effort=$(j '.effort.level // empty')
agent=$(j '.agent.name // empty')
ctx=$(j '.context_window.used_percentage // empty | floor')
cost=$(j '.cost.total_cost_usd // empty | . * 10000 | round / 10000')
five=$(j '.rate_limits.five_hour.used_percentage // empty | floor')
seven=$(j '.rate_limits.seven_day.used_percentage // empty | floor')
dir=$(j '.workspace.current_dir // .cwd // empty')

pct() { # colour a percentage red at 80 or more
  if [ "$2" -ge 80 ] 2>/dev/null; then printf '%s%s: %s%%%s' "$C_WARN" "$1" "$2" "$R"; else printf '%s%s: %s%%%s' "$C_CTX" "$1" "$2" "$R"; fi
}

line1="${C_MODEL}${model}${R}"
[ -n "$effort" ] && line1+="${SEP}${C_EFF}effort: ${effort}${R}"
[ -n "$agent" ] && line1+="${SEP}${C_EFF}agent: ${agent}${R}"
[ -n "$ctx" ] && line1+="${SEP}$(pct context "$ctx")"
[ -n "$five" ] && line1+="${SEP}$(pct 5h "$five")"
[ -n "$seven" ] && line1+="${SEP}$(pct 7d "$seven")"
[ -n "$cost" ] && line1+="${SEP}${C_COST}usage: \$${cost}${R}"

line2=""
[ -n "$dir" ] && line2="${C_DIR}dir: ${dir##*/}${R}"
if [ -n "$dir" ] && git -C "$dir" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$dir" --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [ -n "$(git -C "$dir" --no-optional-locks status --porcelain 2>/dev/null | head -1)" ]; then
    line2+="${SEP}${C_DIRTY}branch: ${branch} *${R}"
  else
    line2+="${SEP}${C_CLEAN}branch: ${branch}${R}"
  fi
fi

printf '%s\n' "$line1"
[ -n "$line2" ] && printf '%s\n' "$line2"
exit 0
