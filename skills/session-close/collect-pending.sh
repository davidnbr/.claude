#!/usr/bin/env bash
# Read-only. For each .ai-work/roadmap.md under the given roots: open tasks per change and roadmap sync gaps.
# Counts top-level task boxes above "## Ledger" only: sub-items and copied history are not tasks.
# Builtins and one awk per roadmap: each process start is slow on endpoint-protected Windows hosts.
set -u
shopt -s nullglob
[ $# -gt 0 ] || { echo "usage: collect-pending.sh <root> [root...]" >&2; exit 2; }

link_re='\]\(([^)]*changes/[^)#]+)[^)]*\)'
printf -v today '%(%Y %m %d)T' -1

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
    awk -v today="$today" -v id_re='[A-Z]*[0-9]+[.-][0-9]+' '
      function flush(   days, i, id) {
        if (f == "") return
        for (i = 1; i <= n; i++) {
          id = ids[i]
          buf = buf open[i] (id in rows ? sprintf("  [ledger: %d rows, last %s]", rows[id], last[id]) : "") "\n"
        }
        printf "### %s status=%s open=%d\n%s", f, (s == "" ? "unknown" : s), n, buf
        if (s !~ /^(proposed|in-progress|blocked|deferred|done|moved)$/) printf "BAD STATUS: %s (%s)\n", f, (s == "" ? "missing" : s)
        if (s !~ /^(done|moved)$/ && n > 8) printf "LARGE: %s (open=%d > 8)\n", f, n
        if (s ~ /^(in-progress|blocked)$/ && first != "") {
          days = int((mktime(today " 0 0 0") - mktime(gensub(/-/, " ", "g", first) " 0 0 0")) / 86400)
          if (days > 30) printf "LONG: %s (%s, %d days > 30)\n", f, s, days
        }
      }
      FNR == 1 { flush(); f = FILENAME; sub(/.*\/changes\//, "changes/", f); sub(/\/[^\/]*$/, "", f); s = ""; n = 0; buf = ""; first = ""; ledger = 0; delete rows; delete last }
      /^## Ledger/ { ledger = 1 }
      s == "" && /^Status:/ { s = $0; sub(/^Status:[ \t]*/, "", s) }
      !ledger && /^- \[ \]/ { open[++n] = substr($0, 1, 160); ids[n] = match($0, id_re) ? substr($0, RSTART, RLENGTH) : "" }
      /^\| [0-9]{4}-[0-9]{2}-[0-9]{2} \|/ { d = substr($0, 3, 10); if (first == "" || d < first) first = d
        split($0, col, "|"); cell = col[3]; delete seen
        while (match(cell, id_re)) {
          id = substr(cell, RSTART, RLENGTH); cell = substr(cell, RSTART + RLENGTH)
          if (!(id in seen)) { seen[id]; rows[id]++; if (d > last[id]) last[id] = d }
        }
      }
      END { flush() }
    ' "${files[@]}"
  done
done
exit 0
