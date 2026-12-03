# Plugin policy: no agent frameworks

This config bans agent frameworks and memory plugins. Do not install or run oh-my-claudecode (OMC), caveman, claude-mem or OpenClaw, or anything similar, on any machine that uses this config.

Why:

- OMC and caveman ship OpenClaw code (provider routing and agent wrapping). The audit is in `.ai-work/explorations/2026-12-02-omc-caveman-plugin-audit.md`.
- These plugins register hooks on many lifecycle events and run Node or MCP processes on every prompt or tool call. That code runs with your permissions and is hard to review.
- claude-mem sent every tool call to a model and stored the summaries in a local database. That database can hold command output and secrets.

The useful parts are kept here as plain files: skills in `skills/`, agents in `agents/`, the status line in `statusline.sh` and `statusline-command.ps1`, and notifications in `hooks/slack-notify*.sh`. The full change history is in `.ai-work/changes/archive/2026-12-02-01-remove-omc-caveman-plugins/tasks.md`.

## The three layers

| Layer | File | What it stops | Limits |
|---|---|---|---|
| 1. Managed allowlist | `managed-settings.json` in the system folder (copy: `docs/managed-settings.json`) | Claude Code refuses to add a marketplace or install, update or refresh a plugin from a source that is not on the list, at every scope. | Needs admin rights to install. On a company machine, a higher-ranked company policy can make Claude Code ignore this file (see below). |
| 2. Guard hook | `hooks/block-plugin-install.sh`, registered in `settings.json` under `PreToolUse` for `Bash`, `PowerShell`, `Edit`, `Write` and `MultiEdit` | Claude cannot run `claude plugin install`, `enable`, `update` or `marketplace add`. Claude cannot install or clone a named framework with npm, pip, git and similar tools. Claude cannot turn on a plugin or add a marketplace in a settings file. | Stops Claude only. It does not stop you. It needs `bash` and `jq`. Without `jq` it denies every guarded call on purpose. |
| 3. Rule | `CLAUDE.md`, section "Plugins (HARD RULE)" | Tells Claude the policy and the allowed marketplaces. | Advisory. Layers 1 and 2 enforce it. |

Allowed marketplaces:

- `anthropics/claude-plugins-official`.
- `nextlevelbuilder/ui-ux-pro-max-skill`, only for one personal project at local scope. That project declares the marketplace in its own untracked `.claude/settings.local.json`. The shared `settings.json` must never list it. Remove this entry from the managed file on machines that do not need it, such as the Windows PC.

## Set up on Linux

1. Install the managed file. It needs sudo.

   ```bash
   sudo install -d -m 755 /etc/claude-code
   sudo install -m 644 ~/.claude/docs/managed-settings.json /etc/claude-code/managed-settings.json
   sha256sum ~/.claude/docs/managed-settings.json /etc/claude-code/managed-settings.json
   ```

   Expected: the two hashes are the same.

2. Check that `jq` is installed: `jq --version`. Expected: a version line such as `jq-1.7.1`. If you get "command not found", install `jq` with your package manager.

3. Run the guard test: `bash ~/.claude/hooks/tests/block-plugin-install-test.sh`. Expected: every line starts with `OK` and the exit code is 0.

## Set up on Windows (company-managed machine)

Run these steps in PowerShell. Steps 1 and 2 do not need admin rights. Step 3 needs admin rights, so your IT team may have to do it.

1. Install Git for Windows. Claude Code then uses Git Bash for its Bash tool and for hooks. Without Git Bash, Claude Code runs hooks in PowerShell, and the `bash` hooks in this config fail. Source: https://code.claude.com/docs/en/setup.md, "Install on native Windows". If Claude Code cannot find Git Bash, set `CLAUDE_CODE_GIT_BASH_PATH` to `C:\Program Files\Git\bin\bash.exe` in the `env` block of `settings.json`.

2. Install `jq` so that the guard can read tool calls:

   ```powershell
   winget search jq
   winget install jqlang.jq
   jq --version
   ```

   Expected: a version line such as `jq-1.7.1`. If `winget search` shows a different package ID, use that ID. Restart Claude Code after the install so that the new PATH applies.

3. Install the managed file in an **admin** PowerShell. The path on Windows is `C:\Program Files\ClaudeCode\managed-settings.json`. Source: https://code.claude.com/docs/en/managed-settings.md.

   ```powershell
   New-Item -ItemType Directory -Force -Path 'C:\Program Files\ClaudeCode' | Out-Null
   Copy-Item "$env:USERPROFILE\.claude\docs\managed-settings.json" 'C:\Program Files\ClaudeCode\managed-settings.json' -Force
   Get-FileHash "$env:USERPROFILE\.claude\docs\managed-settings.json", 'C:\Program Files\ClaudeCode\managed-settings.json'
   ```

   Expected: the two `Hash` values are the same. If you get "Access to the path is denied", the shell is not running as admin, or company policy blocks the folder. Send this file and this section to your IT team.

4. **Check that the company policy does not hide this file.** Claude Code reads managed settings from several sources: server-managed (claude.ai admin console), then MDM or the `HKLM\SOFTWARE\Policies\ClaudeCode` registry key, then this file. By default it uses only the highest-ranked source that has a policy, and it ignores the rest without a warning. Source: https://code.claude.com/docs/en/managed-settings.md, "How Claude Code combines managed sources". Start `claude`, run `/status` and read which managed settings source is active.
   - If the source is this file, layer 1 is active.
   - If the source is a company policy, this file is ignored. Ask IT to add the `strictKnownMarketplaces` list from `docs/managed-settings.json` to the company policy, or to set `managedSourcesBehavior` to `"merge"` in their source.

5. Run the guard test in Git Bash: `bash ~/.claude/hooks/tests/block-plugin-install-test.sh`. Expected: every line starts with `OK` and the exit code is 0.

### Known gaps on Windows

These items are not tested on Windows:

- `hooks/block-secret-leak.py` and `hooks/spec-gates.sh` watch only the `Bash` tool. They do not see `PowerShell` tool calls.
- `hooks/block-secret-leak.py` needs `python3` on the Git Bash PATH.
- Desktop notifications in `hooks/slack-notify.sh` use `notify-send` (Linux) or `osascript` (macOS). On Windows no pop-up appears. Slack still works if you configure it.
- The status line on Windows is `statusline-command.ps1`. Point `statusLine` in `settings.json` at it on that machine.

## If one of these plugins is already installed

Run these commands in your own terminal (Bash or PowerShell). Uninstall and remove are allowed under the policy.

```bash
claude plugin uninstall oh-my-claudecode@omc
claude plugin uninstall caveman@caveman
claude plugin uninstall claude-mem@thedotmack
claude plugin marketplace remove omc
claude plugin marketplace remove caveman
claude plugin marketplace remove thedotmack
```

A command for a plugin that is not installed fails with a "not found" message. That is expected. Then delete the leftovers: the `omc`, `caveman` and `thedotmack` folders under `~/.claude/plugins/cache/` and `~/.claude/plugins/marketplaces/`, any `~/.claude/.caveman-*` and `~/.claude/.omc*` files, and `~/.claude-mem/`. Archive `~/.claude-mem/` first if you want to keep its data.

## Check that nothing runs

- `claude plugin list` shows none of the banned plugins.
- In a new session, no skill or agent name starts with `oh-my-claudecode:`, `caveman:` or `claude-mem:`, and no hook output says "OMC" or "CAVEMAN MODE".
- `settings.json` has no `enabledPlugins` or `extraKnownMarketplaces` entry for them.
