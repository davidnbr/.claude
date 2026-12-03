#!/usr/bin/env bash
# Run: bash hooks/tests/notify-test.sh   (exit 1 on any failure)
# Stubs curl and notify-send; never sends a real notification.
H="$(cd "$(dirname "$0")/.." && pwd)"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/cfg/hooks"
cp "$H/slack-notify.sh" "$H/slack-notify-stop.sh" "$T/cfg/hooks/"
cat >"$T/bin/curl" <<'EOF'
#!/usr/bin/env bash
{ echo "ARGV: $*"; while [ $# -gt 0 ]; do
  case "$1" in -K) echo "KFILE: $(cat "$2")"; shift ;; --data) echo "DATA: $2"; shift ;; esac; shift; done
} >>"$OUT/curl"
EOF
printf '#!/usr/bin/env bash\necho "$*" >>"$OUT/desktop"\n' >"$T/bin/notify-send"
chmod +x "$T/bin/"*
export PATH="$T/bin:$PATH" CLAUDE_CONFIG_DIR="$T/cfg" CLAUDE_NOTIFY_CONFIG="$T/notify.json"
WEBHOOK="https://hooks.example.invalid/services/T000/B000/XXXX"
fail=0
ok() { echo "OK   $1"; }
bad() { echo "FAIL $1: $2"; fail=1; }
run() { export OUT="$T/out.$1"; rm -rf "$OUT"; mkdir -p "$OUT"; }
has() { [ -f "$OUT/$1" ] && grep -qF -- "$2" "$OUT/$1"; }

run slack
printf '{"slack":{"enabled":true,"webhookUrl":"%s"}}' "$WEBHOOK" >"$CLAUDE_NOTIFY_CONFIG"
printf '{"session_id":"abcdef123456","cwd":"/x/proj","message":"needs approval"}' | bash "$T/cfg/hooks/slack-notify.sh" "Action"
has curl "KFILE: url = \"$WEBHOOK\"" && ok "slack: URL passed by config fd" || bad "slack" "no -K url"
grep -q "ARGV:.*$WEBHOOK" "$OUT/curl" 2>/dev/null && bad "slack" "webhook visible in argv" || ok "slack: webhook not in argv"
has curl 'Action — needs approval' && has curl 'proj' && has curl 'abcdef12' && ok "slack: message text" || bad "slack" "message text"
[ -f "$OUT/desktop" ] && bad "slack" "desktop also fired" || ok "slack: no desktop"

run disabled
printf '{"slack":{"enabled":false,"webhookUrl":"%s"}}' "$WEBHOOK" >"$CLAUDE_NOTIFY_CONFIG"
printf '{}' | bash "$T/cfg/hooks/slack-notify.sh" "Action"
[ ! -f "$OUT/curl" ] && has desktop 'Claude Code Action' && ok "disabled: desktop only" || bad "disabled" "wrong route"

run noconfig
rm -f "$CLAUDE_NOTIFY_CONFIG"
printf '{}' | bash "$T/cfg/hooks/slack-notify.sh" "Action"
[ ! -f "$OUT/curl" ] && has desktop 'Action' && ok "no config: desktop" || bad "no config" "wrong route"

stop() { run "$1"; printf '%s' "$2" | bash "$T/cfg/hooks/slack-notify-stop.sh"; rc=$?; [ $rc -eq 0 ] || bad "$1" "exit $rc"; }
stop stop_clean '{"session_id":"s1"}'
has desktop 'Finished' && ok "stop: clean stop notifies" || bad "stop_clean" "no notify"
stop stop_bg '{"session_id":"s2","background_tasks":[{"type":"shell"}]}'
[ ! -f "$OUT/desktop" ] && ok "stop: skips with background task" || bad "stop_bg" "notified"
stop stop_monitor '{"session_id":"s3","background_tasks":[{"type":"monitor"},{"type":"MCP task"}]}'
has desktop 'Finished' && ok "stop: ignores monitor and MCP task" || bad "stop_monitor" "no notify"
stop stop_active '{"session_id":"s4","stop_hook_active":true}'
[ ! -f "$OUT/desktop" ] && ok "stop: skips stop_hook_active" || bad "stop_active" "notified"
stop stop_cron '{"session_id":"s5","session_crons":[{}]}'
[ ! -f "$OUT/desktop" ] && ok "stop: skips pending cron" || bad "stop_cron" "notified"
[ -f "$T/cfg/hooks/stop-notify.log" ] && ok "stop: log under CLAUDE_CONFIG_DIR" || bad "log" "missing"
exit $fail
