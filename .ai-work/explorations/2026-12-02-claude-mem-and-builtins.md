# claude-mem, agent teams and ultrawork vs Claude Code built-ins (2026-12-02)

Sources: [notes/2026-12-02-plugin-removal-sources.md](../notes/2026-12-02-plugin-removal-sources.md). Only the plugin cache was read. `~/.claude-mem/` (settings and database) was not opened.

## claude-mem 17.1.1: what it does

| Claim | Status | Evidence |
|---|---|---|
| Hooks on 9 events: Setup, SessionStart, UserPromptSubmit, PreToolUse (`file-context`), PostToolUse and PostToolUseFailure (`observation`), Stop (`summarize`), SubagentStop, SessionEnd | VERIFIED | `plugins/cache/thedotmack/claude-mem/17.1.1/hooks/hooks.json` |
| Every tool call becomes an "observation" that a model compresses. The model provider is configurable: Claude, Gemini, OpenRouter, OpenAI-compatible, custom module (`CLAUDE_MEM_PROVIDER`, `CLAUDE_MEM_*_MODEL`) | VERIFIED (keys); PARTIAL (which provider this machine uses: config not read) | `grep CLAUDE_MEM_ scripts/*.cjs` |
| Tool inputs and outputs (file contents, command output) therefore go to that model provider | PARTIAL (inferred from hook names plus provider keys, not traced in code) | same |
| A transcript watcher scans `**/*.jsonl` session transcripts | VERIFIED | `scripts/transcript-watcher.cjs` |
| Telemetry to PostHog is on by default; off with `DO_NOT_TRACK=1`, `CLAUDE_MEM_TELEMETRY=0` or `npx claude-mem telemetry disable` | VERIFIED | `scripts/worker-service.cjs`: default branch returns `enabled: true` |
| Cloud sync to `sync.cmem.ai` exists; it needs a token (`CLAUDE_MEM_CLOUD_SYNC_TOKEN`), so it is opt-in | VERIFIED (keys); PARTIAL (whether enabled here: config not read) | same grep |
| Ships 30 skills, most unrelated to this config (wowerpoint, screenpipe, childhood, cloud-sync, oh-my-issues, ...) | VERIFIED | `ls skills` |
| Its MCP instructions tell Claude to use `work_state_write` as "your canonical to-do list". That competes with `.ai-work/changes/*/tasks.md` | VERIFIED | MCP server instructions in session context |
| Current model error: `CLAUDE_MEM_MODEL` points to an unavailable model | VERIFIED earlier in session | session 01 |

## What covers the same need without it

| Need | Covered by | Status |
|---|---|---|
| Instructions every session | `CLAUDE.md`, `rules/` | VERIFIED (memory.md) |
| Learned preferences and corrections per project | Built-in auto memory: `~/.claude/projects/<project>/memory/MEMORY.md`, first 200 lines or 25KB loaded. On by default, off here because `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` | VERIFIED (https://code.claude.com/docs/en/memory.md) |
| Decisions, evidence, resume point | `.ai-work/` ledgers, explorations, session files (committed, reviewable) | VERIFIED (this repo) |
| Semantic search across old sessions' tool output | Nothing built in. `/resume` reopens a session; grep over `.ai-work` finds decisions | OPEN gap; low value given the ledgers |

## Coverage matrix: every claude-mem feature (user asked for complete verification)

Usage history was not checked: it lives in transcripts and `~/.claude-mem/`, both off limits. The SessionStart index shows claude-mem is recording this project.

| claude-mem feature | Our cover | Verdict | Evidence |
|---|---|---|---|
| Learned preferences and corrections | Built-in auto memory (`user`, `feedback`, `project`, `reference` notes) once `CLAUDE_CODE_DISABLE_AUTO_MEMORY` is removed | COVERED | memory.md "Auto memory" |
| Context injected at session start | Auto memory `MEMORY.md` (200 lines / 25KB) loads automatically. `.ai-work` resume (roadmap, latest session "Next") loads only if Claude follows `CLAUDE.md` | PARTIAL: `.ai-work` part is advisory. A SessionStart hook would make it deterministic | memory.md; CLAUDE.md "Work Organization > Rules" |
| `work_state_*` to-do lists | `.ai-work/changes/*/tasks.md` | COVERED | CLAUDE.md |
| Stop summaries, `handoff` skill | `.ai-work/sessions/NN-*.md`; built-in `/compact`; `claude -p --resume <id> "summarize..."` | COVERED (manual, by rule) | sessions.md lines 237, 251-258 |
| Resume a past conversation | Built-in `/resume` picker with search, `--continue`, `--resume <name>` | COVERED | sessions.md lines 154, 183-197 |
| Semantic search over every past tool call, any age (`mem-search`, `timeline`, `get_observations`, `knowledge-agent`, corpora) | Picker search matches session names, titles, summaries and prompts only. Transcripts deleted after 30 days (`cleanupPeriodDays`). Ledgers hold only what was logged | GAP | sessions.md lines 197, 273 |
| Automatic capture of unlogged ad-hoc work | None. Ledgers need Claude to write them | GAP | n/a |
| File history injected before Read/Edit (`file-context` hook) | `git log` / `git blame` on request | GAP (manual only) | hooks.json |
| `make-plan`, `do`, `build` | `plan-work`, `execute`, `autopilot` | COVERED | `skills/` |
| `babysit`, `childhood` | Built-in `/steward`, `/ship` | COVERED (babysit); PARTIAL (post-release checks) | session skill list |
| `learn-codebase`, `smart-explore`, `pathfinder` | `deepinit`, built-in Explore agent, `architect` agent | PARTIAL: no tree-sitter outline tool | `skills/`, `agents/` |
| `standup` | None (git and worktree compare by hand) | GAP, small | n/a |
| `timeline-report`, `weekly-digests`, `request-progress`, `owner-goals` | None; they read the claude-mem database | GAP (only with claude-mem data) | n/a |
| `wowerpoint` | `anthropic-skills:pptx`, artifacts | COVERED | session skill list |
| `cloud-sync`, `backup-setup`, `mode-creator`, `ccs-align`, `version-bump`, `screenpipe`, `oh-my-issues`, `design-is`, `what-the`, `agent-cost-report` | Not needed: claude-mem upkeep, other products, or one-off prompts | NOT NEEDED | skill descriptions |

Verdict: the core needs are covered: preferences, decisions, to-dos, resume, plan and execute, PR watching. These are not covered: semantic recall of old unlogged work, file-history injection, and the timeline and digest reports. Removing claude-mem loses those.

## Agent teams and ultrawork

| Claim | Status | Source |
|---|---|---|
| Agent teams are built in, experimental, enabled by `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` (already set here) | VERIFIED | https://code.claude.com/docs/en/agent-teams.md |
| A teammate can be spawned from a subagent definition ("Spawn a teammate using the security-reviewer agent type ...") | VERIFIED | agent-teams.md "Use subagent definitions for teammates" |
| With teams on, a subagent Claude names may launch as a teammate, so teams can form unasked | VERIFIED | agent-teams.md lines on named subagents |
| "ultrawork" is an OMC mode; no Claude Code doc page mentions it | VERIFIED (0 hits in https://code.claude.com/docs/llms.txt and fetched pages) | llms.txt |
| The built-in parallel mode is dynamic workflows: keyword `ultracode` or `/effort ultracode` | VERIFIED | https://code.claude.com/docs/en/workflows.md |
| This config turns it off: `enableWorkflows: false`, `workflowKeywordTriggerEnabled: false` | VERIFIED | `settings.json`; settings-reference.md |
