#!/usr/bin/env bash
# Run: bash hooks/tests/statusline-test.sh   (exit 1 on any failure)
S="$(dirname "$0")/../../statusline.sh"
fail=0
strip() { sed 's/\x1b\[[0-9;]*m//g'; }
t() {
  out=$(printf '%s' "$2" | bash "$S" | strip); rc=$?
  if [ $rc -eq 0 ] && [ "$out" = "$3" ]; then echo "OK   $1"; else echo "FAIL $1"; printf 'want: %s\ngot:  %s\n' "$3" "$out"; fail=1; fi
}
t "full, non-repo dir" '{"model":{"display_name":"Opus"},"effort":{"level":"high"},"workspace":{"current_dir":"/"},"context_window":{"used_percentage":82.4},"cost":{"total_cost_usd":0.123456},"rate_limits":{"five_hour":{"used_percentage":23.5},"seven_day":{"used_percentage":41.2}}}' \
  "Opus | effort: high | context: 82% | 5h: 23% | 7d: 41% | usage: \$0.1235
dir: "
t "minimal" '{"model":{"display_name":"Opus"}}' "Opus"
t "null context" '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":null}}' "Opus"
t "invalid json" 'not json' ""
exit $fail
