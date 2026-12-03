#!/usr/bin/env bash
# block-plugin-install.sh: PreToolUse hard rule. Claude never installs or enables
# plugins or marketplaces; the user does it by hand after review.
# Policy and setup: docs/plugin-policy.md
set -u

# Fail closed: without jq this guard cannot read the call (Git Bash on Windows ships no jq).
if ! command -v jq >/dev/null 2>&1; then
  printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Plugin guard needs jq on PATH. Install jq (Windows: winget install jqlang.jq), then restart Claude Code."}}'
  exit 0
fi

input=$(cat)
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty')

deny() {
  jq -n --arg r "$1" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
  exit 0
}

frameworks='oh-my-claude|oh-my-claudecode|omc-cli|caveman|openclaw|clawhip'

case "$tool" in
  Bash|PowerShell)
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
    if printf '%s' "$cmd" | grep -Eq '(^|[^[:alnum:]_-])claude[[:space:]]+plugins?[[:space:]]+(install|i|enable|update|marketplace[[:space:]]+(add|update))([[:space:]]|$)'; then
      deny "Hard rule: Claude does not install, enable or update plugins or marketplaces. Ask the user to run it after review. Only marketplaces in the managed settings file are allowed (docs/plugin-policy.md)."
    fi
    if printf '%s' "$cmd" | grep -Eiq "(npm|pnpm|yarn|bun|npx|bunx|pip|pipx|uv|go|cargo|brew|git)[[:space:]].*($frameworks)"; then
      deny "Hard rule: agent frameworks such as oh-my-claudecode, caveman and openclaw are banned. Do not install, clone or run them."
    fi
    ;;
  Edit|Write|MultiEdit)
    path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
    case "$path" in
      */plugins/known_marketplaces.json|*/plugins/installed_plugins.json)
        deny "Hard rule: plugin registry files are managed by the user only." ;;
      */settings.json|*/settings.local.json)
        text=$(printf '%s' "$input" | jq -r '[.tool_input.content, .tool_input.new_string, (.tool_input.edits[]?.new_string)] | map(select(. != null)) | join("\n")')
        if printf '%s' "$text" | grep -Eq '"extraKnownMarketplaces"|"[^"]+@[^"]+"[[:space:]]*:[[:space:]]*true'; then
          deny "Hard rule: Claude does not add marketplaces or enable plugins in settings. Ask the user."
        fi
        ;;
    esac
    ;;
esac
exit 0
