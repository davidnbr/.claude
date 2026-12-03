# OMC and caveman plugin audit (2026-12-02)

Goal: find what the oh-my-claudecode (OMC) and caveman plugins install and run, confirm the openclaw link, and list what can move into `~/.claude` as plain files.

Sources: [../notes/2026-12-02-plugin-removal-sources.md](../notes/2026-12-02-plugin-removal-sources.md)

## Installed plugins

| Plugin | Version | Marketplace source | Enabled |
|---|---|---|---|
| oh-my-claudecode@omc | 5.3.0 | git `https://github.com/Yeachan-Heo/oh-my-claudecode.git` | yes |
| caveman@caveman | 5.1.0 | github `JuliusBrussee/caveman` | yes |

## Findings

- VERIFIED. OMC ships an OpenClaw bridge in `dist/openclaw/`. `dist/openclaw/dispatcher.js` runs `sh -c <gateway command>` through `execFile` or sends the session payload by `fetch` to a gateway URL. The payload has the session id, project path, tmux tail, tool name and command.
- VERIFIED. `dist/hooks/bridge.js` calls `_openclaw.wake` on these events: session-start, stop, keyword-detector, ask-user-question, pre-tool-use and post-tool-use. `dist/hooks/session-end/index.js` adds an `openclaw-wake` action.
- VERIFIED. The bridge runs only when `OMC_OPENCLAW=1` and `~/.claude/omc_config.openclaw.json` exist (`dist/openclaw/config.js` lines 11-26). Neither exists on this machine. No `openclaw` binary is on PATH. The bridge was dormant, one variable away from running.
- VERIFIED. caveman ships OpenClaw code in `packages/cli/src/` (provider routing, agent wrapping) and in the Go `proxy/`. Its four Claude Code hooks (`src/hooks/caveman-activate.js`, `caveman-mode-tracker.js`, `caveman-stats.js`) do not call it. The tracker spawns `node` to build stats text.
- VERIFIED. OMC registers 16 hook commands on 11 events (all `node scripts/run.cjs ...`), the MCP server `t` (`bridge/mcp-server.cjs`: LSP, ast-grep, state, notepad, shared memory, `python_repl`), 37 skill shims that load `skill-bodies/<name>/SKILL.md`, 19 agents and 22 commands.
- VERIFIED. caveman registers hooks on SessionStart, SubagentStart, UserPromptSubmit and SessionEnd, 22 skills, 3 `cavecrew-*` agents and 8 commands.
- VERIFIED. User config that depends on OMC: `statusLine` runs `hud/omc-hud.mjs`, which loads `plugins/cache/omc/oh-my-claudecode/*/dist/hud/index.js`. `hooks/strip-omc-memory-hooks.mjs` patches the OMC cache on SessionStart. `settings.json` has `OMC_DISABLE_TOOLS`. About half of `CLAUDE.md` is OMC text.

## Runtime dependency of OMC skill bodies

Count of references per body: MCP/state tools, OMC CLI/node/tmux, `.omc/` paths, notification services.

| Skill | Lines | MCP/state | CLI | .omc | notify |
|---|---|---|---|---|---|
| ai-slop-cleaner | 145 | 0 | 0 | 0 | 0 |
| ask | 64 | 0 | 5 | 1 | 0 |
| ask-navigator | 127 | 0 | 0 | 3 | 0 |
| autopilot | 266 | 0 | 2 | 9 | 0 |
| autoresearch | 90 | 0 | 2 | 3 | 0 |
| cancel | 386 | 32 | 11 | 46 | 0 |
| configure-notifications | 1214 | 0 | 4 | 0 | 185 |
| debug | 35 | 0 | 0 | 0 | 0 |
| deepinit | 321 | 0 | 0 | 0 | 0 |
| deep-interview | 802 | 9 | 2 | 13 | 0 |
| drydock | 337 | 0 | 0 | 9 | 0 |
| execute | 49 | 0 | 0 | 0 | 0 |
| external-context | 84 | 0 | 0 | 0 | 0 |
| graph | 115 | 0 | 3 | 3 | 0 |
| hud | 258 | 0 | 8 | 1 | 0 |
| launch | 152 | 0 | 0 | 6 | 0 |
| loft | 70 | 0 | 0 | 0 | 0 |
| minimal-code-discipline | 59 | 0 | 0 | 0 | 0 |
| omc-doctor | 230 | 0 | 6 | 0 | 0 |
| omc-setup | 215 | 0 | 0 | 0 | 0 |
| plan | 292 | 10 | 2 | 7 | 0 |
| project-session-manager | 592 | 0 | 44 | 0 | 4 |
| ralph | 331 | 2 | 2 | 3 | 0 |
| ralplan | 140 | 0 | 0 | 0 | 0 |
| release | 198 | 0 | 0 | 6 | 0 |
| remember | 41 | 0 | 0 | 0 | 0 |
| research | 39 | 0 | 0 | 0 | 0 |
| review | 42 | 0 | 0 | 0 | 0 |
| self-improve | 398 | 4 | 1 | 5 | 0 |
| skill | 847 | 0 | 0 | 14 | 0 |
| skillify | 66 | 0 | 0 | 1 | 0 |
| team | 1048 | 20 | 22 | 13 | 0 |
| trace | 265 | 0 | 0 | 0 | 0 |
| ultragoal | 103 | 0 | 10 | 3 | 0 |
| verify | 37 | 0 | 0 | 0 | 0 |
| visual-verdict | 77 | 0 | 0 | 0 | 0 |
| wiki | 75 | 0 | 0 | 5 | 0 |

All caveman skills are plain prompts except `caveman-setup` and `caveman-stats`, which call its engine.

## Hard-block options

- VERIFIED. `strictKnownMarketplaces` (allowlist) and `blockedMarketplaces` (blocklist) are managed-scope only. Claude Code ignores them in user and project settings. They are checked on marketplace add and on plugin install, update, refresh and auto-update. Source: https://code.claude.com/docs/en/settings-reference.md
- VERIFIED. The Linux managed file is `/etc/claude-code/managed-settings.json`. Source: https://code.claude.com/docs/en/managed-settings.md
