#!/usr/bin/env bash
# Run: bash hooks/tests/block-plugin-install-test.sh   (exit 1 on any failure)
H="$(dirname "$0")/../block-plugin-install.sh"
fail=0
t() {
  out=$(printf '%s' "$2" | bash "$H"); d=pass
  [ -n "$out" ] && d=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.permissionDecision')
  if [ "$d" = "$1" ]; then echo "OK   $3"; else echo "FAIL $3 (want $1, got $d)"; fail=1; fi
}
t deny '{"tool_name":"Bash","tool_input":{"command":"claude plugin install x@y"}}' "plugin install"
t deny '{"tool_name":"Bash","tool_input":{"command":"cd /tmp && claude plugin marketplace add Yeachan-Heo/oh-my-claudecode"}}' "marketplace add"
t deny '{"tool_name":"Bash","tool_input":{"command":"claude plugins enable caveman@caveman"}}' "plugins enable"
t deny '{"tool_name":"Bash","tool_input":{"command":"npm i -g oh-my-claude-sisyphus"}}' "npm framework"
t deny '{"tool_name":"Bash","tool_input":{"command":"git clone https://github.com/JuliusBrussee/caveman"}}' "git clone framework"
t deny '{"tool_name":"Write","tool_input":{"file_path":"/h/.claude/settings.json","content":"{\"enabledPlugins\":{\"a@b\": true}}"}}' "settings enable"
t deny '{"tool_name":"Edit","tool_input":{"file_path":"/h/.claude/plugins/known_marketplaces.json","old_string":"a","new_string":"b"}}' "registry edit"
t deny '{"tool_name":"PowerShell","tool_input":{"command":"claude plugin install x@y"}}' "PowerShell plugin install"
t deny '{"tool_name":"PowerShell","tool_input":{"command":"npm install -g oh-my-claudecode"}}' "PowerShell npm framework"
t pass '{"tool_name":"PowerShell","tool_input":{"command":"Get-ChildItem"}}' "unrelated PowerShell"
out=$(printf '{"tool_name":"Read"}' | PATH=/nonexistent /bin/bash "$H" 2>/dev/null)
if printf '%s' "$out" | grep -q '"permissionDecision":"deny"'; then echo "OK   no jq: fails closed"; else echo "FAIL no jq: fails closed"; fail=1; fi
t pass '{"tool_name":"Bash","tool_input":{"command":"claude plugin uninstall caveman@caveman"}}' "uninstall allowed"
t pass '{"tool_name":"Bash","tool_input":{"command":"claude plugin list"}}' "list allowed"
t pass '{"tool_name":"Bash","tool_input":{"command":"git status"}}' "unrelated bash"
t pass '{"tool_name":"Edit","tool_input":{"file_path":"/h/.claude/settings.json","old_string":"\"a@b\": true","new_string":"\"a@b\": false"}}' "disable allowed"
t pass '{"tool_name":"Read","tool_input":{"file_path":"/x"}}' "other tool"
exit $fail
