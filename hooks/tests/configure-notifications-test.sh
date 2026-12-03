#!/usr/bin/env bash
# out, rc and before are read inside the eval strings passed to ok().
# shellcheck disable=SC2034
# Run: bash hooks/tests/configure-notifications-test.sh   (exit 1 on any failure)
S="$(cd "$(dirname "$0")/../.." && pwd)/scripts/configure-notifications.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/notify-cfg-test.XXXXXX")
trap 'rm -rf "$T"' EXIT
fail=0
ok() { if eval "$2"; then echo "OK   $1"; else echo "FAIL $1"; fail=1; fi; }
export CLAUDE_NOTIFY_CONFIG="$T/cfg/config.json" CLAUDE_CONFIG_DIR="$T/claude"
URL="https://hooks.slack.com/services/T0/B0/SECRETVALUE"
mkdir -p "$T/claude/hooks"
printf '#!/usr/bin/env bash\ncat >"%s/hook-stdin"; echo "$1" >"%s/hook-arg"\n' "$T" "$T" >"$T/claude/hooks/slack-notify.sh"

out=$(bash "$S" status </dev/null 2>&1); rc=$?
ok "status without config: desktop only" '[ $rc -eq 0 ] && grep -q "no config: desktop only" <<<"$out"'
mkdir -p "$T/cfg"
jq -n --arg u "$URL" '{slack: {enabled: true, webhookUrl: $u}}' >"$CLAUDE_NOTIFY_CONFIG"
out=$(bash "$S" status </dev/null 2>&1); rc=$?
ok "status: shows enabled and set" '[ $rc -eq 0 ] && grep -q "{\"enabled\":true,\"webhook_set\":true}" <<<"$out"'
ok "status: no secret printed" '! grep -q SECRETVALUE <<<"$out"'
out=$(bash "$S" desktop </dev/null 2>&1); rc=$?
ok "desktop: Slack off" '[ $rc -eq 0 ] && [ "$(jq -r .slack.enabled "$CLAUDE_NOTIFY_CONFIG")" = false ]'
ok "desktop: URL kept, mode 600" '[ "$(jq -r .slack.webhookUrl "$CLAUDE_NOTIFY_CONFIG")" = "$URL" ] && [ "$(stat -c %a "$CLAUDE_NOTIFY_CONFIG")" = 600 ]'
before=$(cat "$CLAUDE_NOTIFY_CONFIG")
out=$(echo "$URL" | bash "$S" slack 2>&1); rc=$?
ok "slack without a terminal: refuses, config unchanged" '[ $rc -ne 0 ] && [ "$(cat "$CLAUDE_NOTIFY_CONFIG")" = "$before" ]'
ok "slack refusal: no secret printed" '! grep -q SECRETVALUE <<<"$out"'
if command -v script >/dev/null; then
  rm -f "$CLAUDE_NOTIFY_CONFIG"
  # Input arrives after the prompt, as a person types it; earlier input is echoed by the pty, not the script.
  out=$( { sleep 1; echo "$URL"; } | script -qec "bash '$S' slack" /dev/null 2>&1); rc=$?
  ok "slack in a terminal: saves URL at mode 600" '[ $rc -eq 0 ] && [ "$(jq -r .slack.webhookUrl "$CLAUDE_NOTIFY_CONFIG")" = "$URL" ] && [ "$(stat -c %a "$CLAUDE_NOTIFY_CONFIG")" = 600 ]'
  ok "slack in a terminal: URL not echoed" '! grep -q SECRETVALUE <<<"$out"'
  out=$( { sleep 1; echo "http://evil.example/x"; } | script -qec "bash '$S' slack" /dev/null 2>&1); rc=$?
  ok "slack: rejects a non-Slack URL, config unchanged" '[ $rc -ne 0 ] && [ "$(jq -r .slack.webhookUrl "$CLAUDE_NOTIFY_CONFIG")" = "$URL" ]'
else
  echo "SKIP slack terminal cases: util-linux script not installed"
fi
out=$(bash "$S" test </dev/null 2>&1); rc=$?
ok "test: calls the hook with a label and JSON" '[ $rc -eq 0 ] && grep -q "Test" "$T/hook-arg" && jq -e .message "$T/hook-stdin" >/dev/null'
out=$(bash "$S" bogus </dev/null 2>&1); rc=$?
ok "unknown command: usage, nonzero" '[ $rc -ne 0 ] && grep -q usage <<<"$out"'
exit $fail
