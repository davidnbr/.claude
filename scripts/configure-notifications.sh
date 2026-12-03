#!/usr/bin/env bash
# Configure the notification hooks (hooks/slack-notify.sh). Prints no secret.
# Usage: configure-notifications.sh status | slack | desktop | test
set -euo pipefail
F="${CLAUDE_NOTIFY_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/claude-notify/config.json}"
DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
die() { echo "ERROR: $*" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || die "jq is required"

# stdin JSON -> $F, written atomically at mode 600.
write_cfg() {
  local tmp
  mkdir -p "$(dirname "$F")"
  tmp=$(umask 077; mktemp "$F.XXXXXX")
  if jq . >"$tmp"; then mv -f "$tmp" "$F"; else rm -f "$tmp"; die "bad JSON, config unchanged"; fi
}

status() {
  [ -f "$F" ] || { echo "no config: desktop only ($F)"; return 0; }
  echo "mode: $(stat -c '%a' "$F")"
  jq -c '{enabled: (.slack.enabled // false), webhook_set: ((.slack.webhookUrl // "") | length > 0)}' "$F"
}

case "${1:-}" in
  status) status ;;
  slack)
    [ -t 0 ] || die "run this in your own terminal: it prompts for the webhook URL"
    read -rsp 'Slack webhook URL (input hidden): ' U; echo
    case "$U" in https://hooks.slack.com/*) ;; *) die "not a Slack webhook URL, config unchanged" ;; esac
    # The URL goes through the environment, never through argv.
    { [ -f "$F" ] && cat "$F" || echo '{}'; } | NOTIFY_URL="$U" jq '.slack = {enabled: true, webhookUrl: $ENV.NOTIFY_URL}' | write_cfg
    unset U; status ;;
  desktop)
    [ -f "$F" ] && jq '.slack.enabled = false' "$F" | write_cfg
    status ;;
  test)
    printf '{"message":"test from configure-notifications"}' | bash "$DIR/hooks/slack-notify.sh" "🔔 Test"
    echo "sent: check Slack or the desktop" ;;
  *) die "usage: $0 status | slack | desktop | test" ;;
esac
