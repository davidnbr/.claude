#!/usr/bin/env bash
# SessionStart: print the .ai-work resume point (roadmap rows plus the latest session's open sections) as context.
# Always exits 0: a missing repo, folder or tool means no output, never a blocked session.
in=$(cat)
cwd=$(printf '%s' "$in" | jq -r '.cwd // empty' 2>/dev/null)
[ -n "$cwd" ] && [ -d "$cwd" ] || exit 0
root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || exit 0
dir="$root/.ai-work"
if [ ! -d "$dir" ]; then
  # Linked worktree: .ai-work may exist only in the main checkout.
  main=$(git -C "$cwd" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')
  [ -n "$main" ] && dir="$main/.ai-work"
fi
shopt -s nullglob
sessions=("$dir"/sessions/[0-9][0-9]-*.md)
latest=""
[ ${#sessions[@]} -gt 0 ] && latest=$(printf '%s\n' "${sessions[@]}" | sort | tail -1)
[ -f "$dir/roadmap.md" ] || [ -n "$latest" ] || exit 0
{
  echo "Resume point from $dir. Read the linked files before you edit."
  if [ -f "$dir/roadmap.md" ]; then
    echo "## roadmap.md"
    awk '/^## /{p = ($0 !~ /^## (Recently done|Closed changes|Learnings|Explorations)[[:space:]]*$/); h = $0; next} p && /^\|/{if (h) print "#" h; h = ""; print}' "$dir/roadmap.md" | head -50
  fi
  if [ -n "$latest" ]; then
    echo "## Latest session: ${latest#"$dir"/}"
    awk '/^## /{p = ($0 ~ /^## (Stopped at|Next|Open questions)[[:space:]]*$/)} p' "$latest" | head -60
  fi
} | head -c 8000
exit 0
