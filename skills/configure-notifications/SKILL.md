---
name: configure-notifications
description: Use when the user wants to set up, change, test or turn off Claude Code notifications (Slack webhook or desktop pop-up) for "session finished" and "action needed" events. The webhook URL is a secret; the user enters it in their own terminal, never in chat.
argument-hint: "[status|slack|desktop|test]"
disable-model-invocation: true
---

# Configure Notifications

All changes go through one script: `scripts/configure-notifications.sh`. Do not hand-edit the config with ad-hoc shell commands.

## How it works
- `Stop` runs `hooks/slack-notify-stop.sh`. It sends "✅ Finished" only when the session is really done: no background task (monitors and MCP watchers do not count), no pending cron, not a stop-hook loop, not a subagent session. Each decision goes to `hooks/stop-notify.log` (gitignored).
- `Notification` runs `hooks/slack-notify.sh "🔔 Action needed"`.
- `hooks/slack-notify.sh` sends to Slack when the config enables it. Otherwise it shows a desktop pop-up (`notify-send` on Linux, `osascript` on macOS). It always exits 0.
- Config: `${XDG_CONFIG_HOME:-$HOME/.config}/claude-notify/config.json`, mode 600, outside the repo. `CLAUDE_NOTIFY_CONFIG` overrides the path.

## Commands
`settings.json` denies Claude `Read` and `Edit` on `~/.config/claude-notify/`, and the Bash sandbox hides it too. So Claude cannot run these: in Claude's sandbox `status` falsely reports "no config". The user runs every command in their own terminal (whether the `!` prefix escapes the sandbox is not verified).

| Command | Where the user runs it | What it does |
|---|---|---|
| `status` | Own terminal | Prints the file mode and `{"enabled", "webhook_set"}`. Never the URL. Expected: `mode: 600`. |
| `slack` | Own terminal only | Prompts for the webhook URL with echo off, checks it starts with `https://hooks.slack.com/`, saves it at mode 600. Refuses to run without a terminal. |
| `desktop` | Own terminal | Turns Slack off and keeps the URL. |
| `test` | Own terminal | Sends one test message through `hooks/slack-notify.sh`. |

Command: `bash "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/scripts/configure-notifications.sh" <command>`.

## Secret handling
- Never ask for the webhook URL in chat. Never print, `cat` or `Read` the config file. Use `status`.
- `slack` runs in the user's own terminal, not with the `!` prefix, so the URL never enters the transcript.
- A Slack incoming webhook lets anyone who has it post to that one channel. If it leaks, the user deletes it in the Slack app settings (Incoming Webhooks) and creates a new one, then runs `slack` again.

## Turn off
Remove the `Stop` and `Notification` hook entries from `settings.json` (use `/update-config`). The config file can stay.

## Tests
- `bash hooks/tests/configure-notifications-test.sh`: every command, mode 600, no secret in output, refusals.
- `bash hooks/tests/notify-test.sh`: the hooks. Stubs curl and notify-send, checks routing, that the webhook is never in curl's argv, and every stop-gate rule.
