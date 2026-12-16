#!/usr/bin/env bash
# Read-only. For each .ai-work/roadmap.md under the given roots: open tasks per change and roadmap sync gaps.
# Builtins and one awk per roadmap: each process start is slow on endpoint-protected Windows hosts.
set -u
shopt -s nullglob
[ $# -gt 0 ] || { echo "usage: collect-pending.sh <root> [root...]" >&2; exit 2; }

link_re='\]\(([^)]*changes/[^)#]+)[^)]*\)'

for root in "$@"; do
  [ -d "$root" ] || { echo "MISSING ROOT: $root"; continue; }
  for roadmap in "$root"/.ai-work/roadmap.md "$root"/*/.ai-work/roadmap.md \
    "$root"/*/*/.ai-work/roadmap.md "$root"/*/*/*/.ai-work/roadmap.md; do
    [ -f "$roadmap" ] || continue
    dir=${roadmap%/roadmap.md}
    echo "## $roadmap"
    text=$(<"$roadmap")
    rest=$text
    while [[ $rest =~ $link_re ]]; do
      link=${BASH_REMATCH[1]}
      [ -e "$dir/$link" ] || echo "BROKEN LINK: $link"
      rest=${rest#*"${BASH_REMATCH[0]}"}
    done
    files=()
    for change in "$dir"/changes/[0-9][0-9]-*/; do
      name=${change%/}; name=${name##*/}
      [[ $text == *"changes/$name"* ]] || echo "NOT IN ROADMAP: changes/$name"
      files+=("$change"*tasks.md)
    done
    [ ${#files[@]} -gt 0 ] || continue
    awk '
      function flush() { if (f != "") { printf "### %s status=%s open=%d\n%s", f, (s == "" ? "unknown" : s), n, buf } }
      FNR == 1 { flush(); f = FILENAME; sub(/.*\/changes\//, "changes/", f); sub(/\/[^\/]*$/, "", f); s = ""; n = 0; buf = "" }
      s == "" && /^Status:/ { s = $0; sub(/^Status:[ \t]*/, "", s) }
      /^[ \t]*- \[ \]/ { n++; buf = buf substr($0, 1, 160) "\n" }
      END { flush() }
    ' "${files[@]}"
  done
done
exit 0
