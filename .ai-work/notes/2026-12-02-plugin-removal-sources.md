# Sources: plugin removal (2026-12-02)

| Source | What it confirms | Status |
|---|---|---|
| https://code.claude.com/docs/en/settings-reference.md | `strictKnownMarketplaces`, `blockedMarketplaces`, `disableCommandPluginSources` are managed-scope only; checked on add, install, update, refresh, auto-update; empty `strictKnownMarketplaces` array blocks all | VERIFIED |
| https://code.claude.com/docs/en/managed-settings.md | Linux path `/etc/claude-code/managed-settings.json`; optional `managed-settings.d/` | VERIFIED |
| https://code.claude.com/docs/en/discover-plugins.md | `claude plugin install/enable/disable/uninstall` change the same settings as `/plugin`; removing a marketplace uninstalls its plugins | VERIFIED |
| https://code.claude.com/docs/en/hooks.md | PreToolUse stdin has `tool_name`, `tool_input`; deny via `hookSpecificOutput.permissionDecision: "deny"` | VERIFIED |
| https://code.claude.com/docs/en/skills.md | Skill frontmatter fields (`description`, `disable-model-invocation`, `context: fork`, `agent`, `allowed-tools`, `metadata`, ...) | VERIFIED |
| https://code.claude.com/docs/en/sub-agents.md | Subagent frontmatter fields (`tools`, `disallowedTools`, `model`, `skills`, `memory`, `effort`, ...) | VERIFIED |
| https://code.claude.com/docs/en/statusline.md | statusLine stdin JSON schema | VERIFIED (fetched; fields checked in task 2.4) |
| `grep -rIil openclaw plugins/cache/omc/oh-my-claudecode/5.3.0` | OpenClaw code locations in OMC | VERIFIED |
| `plugins/cache/omc/oh-my-claudecode/5.3.0/dist/openclaw/config.js` lines 11-26 | Gate: `OMC_OPENCLAW=1` plus `omc_config.openclaw.json` | VERIFIED |
| `plugins/cache/omc/oh-my-claudecode/5.3.0/dist/openclaw/dispatcher.js` lines 71-139 | `fetch` to gateway URL; `execFile("sh", ["-c", command])` | VERIFIED |
| `plugins/cache/caveman/caveman/5.1.0/.claude-plugin/plugin.json` | caveman hook registrations | VERIFIED |
| `plugins/known_marketplaces.json` (source fields only) | Marketplace sources for the allowlist | VERIFIED |
| https://owasp.org/Top10/2025/ (redirects to top10.owasp.org) | OWASP Top 10:2025 categories A01-A10 used in `agents/security-auditor.md`. No release date found on the page. | VERIFIED (list); date not verified |
| https://code.claude.com/docs/en/settings-reference.md `strictKnownMarketplaces` and "Allowed source types" | Entry shape `{ "source": "github", "repo": "owner/repo" }`; any allowlist without `{ "source": "skills-dir" }` stops `@skills-dir` plugins loading from `~/.claude/skills/` | VERIFIED (re-fetched 2026-12-02) |
| https://code.claude.com/docs/en/plugins/loading.md "Skills-directory plugins blocked by managed settings" | Only folders with `.claude-plugin/plugin.json` under `skills/` are skills-dir plugins; plain skills are not affected | VERIFIED |
| `find skills -maxdepth 3 -name .claude-plugin -o -name plugin.json` | No skills-dir plugins in this config | VERIFIED (no output) |
| https://code.claude.com/docs/en/managed-settings.md "How Claude Code combines managed sources" | Default `first-wins`: remote (claude.ai) settings with any policy key outrank the file and the file is skipped with no warning; `/status` "Setting sources" shows the source in use; a root-only file that the OS denies is skipped | VERIFIED |
| https://code.claude.com/docs/en/memory.md "Auto memory" | Auto memory on by default; `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` turns it off; `MEMORY.md` first 200 lines or 25KB loaded; stored in `~/.claude/projects/<project>/memory/` | VERIFIED |
| https://code.claude.com/docs/en/agent-teams.md | Experimental, `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`; teammates from subagent definitions; named subagents may launch as teammates | VERIFIED |
| https://code.claude.com/docs/llms.txt | No page mentions "ultrawork" | VERIFIED |
| https://code.claude.com/docs/en/workflows.md, settings-reference.md `enableWorkflows`, `workflowKeywordTriggerEnabled` | Built-in parallel orchestration is `ultracode` dynamic workflows; both keys control it | VERIFIED |
| `plugins/cache/thedotmack/claude-mem/17.1.1/hooks/hooks.json`, `scripts/*.cjs` (grep only) | claude-mem hook events, provider keys, PostHog telemetry default on, cloud-sync keys | VERIFIED |
| `plugins/cache/omc/oh-my-claudecode/5.3.0/docs/shipyard.md` | Shipyard is OMC's delivery methodology behind drydock, ask-navigator, launch, minimal-code-discipline | VERIFIED |
| https://code.claude.com/docs/en/sub-agents.md "Available tools" | `AskUserQuestion` is removed from every subagent, so the planner agent cannot interview | VERIFIED |
| https://code.claude.com/docs/en/settings-reference.md `extraKnownMarketplaces` | Claude Code registers each listed marketplace it does not know; the trust gate applies only to repository `.claude/settings*.json` | VERIFIED (2026-12-03) |
| https://code.claude.com/docs/en/settings-reference.md `enabledPlugins` | No entry or `false` keeps a plugin off; managed `true` cannot be turned off by user `false`; project beats user | VERIFIED (2026-12-03) |
| https://code.claude.com/docs/en/settings-reference.md `enabledMcpjsonServers`, `enableAllProjectMcpServers` | Approve `.mcp.json` servers; neither key is in our `settings.json` | VERIFIED (2026-12-03) |
| https://code.claude.com/docs/en/mcp.md "Project scope", "Project server approvals and workspace trust", "User scope" | `.mcp.json` is per project and asks per server in interactive sessions; `claude -p` and SDK load them without asking; user-scope servers live in `~/.claude.json`; `disabledMcpjsonServers` in any settings file rejects a server | VERIFIED (2026-12-03) |
| https://code.claude.com/docs/en/plugins/org.md line 83 | A `name@claude-plugins-official: true` entry registers the official marketplace; we have only `false` entries | VERIFIED (2026-12-03) |
