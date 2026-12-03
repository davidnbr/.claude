# 01-remove-omc-caveman-plugins: spec

Exploration: [../../../../explorations/2026-12-02-omc-caveman-plugin-audit.md](../../../../explorations/2026-12-02-omc-caveman-plugin-audit.md)
Sources: [../../../../notes/2026-12-02-plugin-removal-sources.md](../../../../notes/2026-12-02-plugin-removal-sources.md)

## Scope

1. Uninstall and disable the oh-my-claudecode (OMC) and caveman plugins and remove their marketplaces.
2. Move the useful parts into `~/.claude` as plain files: skills, agents, a statusline and notification hooks. Use no plugin runtime, no MCP server and no Node scripts.
3. Where an incoming item overlaps an existing one, pick one result: merge, keep ours or take theirs.
4. Add a hard rule that blocks framework plugins from now on.

User decisions (chat, 2026-12-02): allowlist hard rule; port every skill that can run as a prompt; core workflow yes; rebuild HUD and notifications as our own; native statusline script; dedupe with best Claude Code patterns.

## Port rules (apply to every ported file)

- Skills go to `~/.claude/skills/<name>/SKILL.md`. Agents go to `~/.claude/agents/<name>.md`. Use only frontmatter fields from https://code.claude.com/docs/en/skills.md and https://code.claude.com/docs/en/sub-agents.md.
- A skill `description` puts the trigger first and names when to use it. Keep a body short. Move long reference text to a file next to `SKILL.md` and link it.
- Use `disable-model-invocation: true` for workflows with side effects that only the user should start (release, ralph, autopilot, ultragoal, team, self-improve).
- Use `context: fork` with `agent:` when a skill is a self-contained job whose output is a report.
- Agents: set `tools` to the minimum. Read-only roles get no Write or Edit. Set `model` only where the role needs it.
- Replace `.omc/...` paths with the `.ai-work/` layout in `~/.claude/CLAUDE.md` (plans in `changes/NN-*/`, research in `explorations/`, notes in `notes/`).
- Remove every reference to OMC MCP tools (`state_*`, `notepad_*`, `shared_memory_*`, `python_repl`, `lsp_*`, `ast_grep_*`), the `omc` CLI, `OMC_*` variables, OpenClaw, Clawhip and the HUD. Use built-in tools instead (Read, Grep, Glob, Bash, Agent, AskUserQuestion, the built-in task list, ScheduleWakeup for loops).
- Replace `oh-my-claudecode:<agent>` with the local agent name from the matrix below.
- Keep the attribution line `Adapted from oh-my-claudecode (MIT) <skill>` or `Adapted from caveman (MIT) <skill>` as `metadata.source` in frontmatter. Both upstream licenses are MIT; check each LICENSE before copying.

## Decision matrix: agents

| Incoming | Overlaps | Decision | Result file |
|---|---|---|---|
| OMC architect | ours architect-review | merge, read-only, opus | `agents/architect.md`; delete `architect-review.md` |
| OMC code-reviewer, caveman cavecrew-reviewer | ours pr-reviewer (agent) | merge into one reviewer | `agents/code-reviewer.md`; delete `pr-reviewer.md` agent |
| OMC security-reviewer | ours security-auditor | merge, keep ours (IaC/IAM focus) | `agents/security-auditor.md` |
| OMC debugger, OMC tracer | ours error-detective | merge; tracer method (competing hypotheses) becomes a section | `agents/debugger.md`; delete `error-detective.md` |
| OMC verifier | ours work-verifier | merge, read-only | `agents/verifier.md`; delete `work-verifier.md` |
| OMC planner | ours task-decomposition-expert | merge | `agents/planner.md`; delete `task-decomposition-expert.md` |
| OMC analyst, critic | none | take theirs | `agents/analyst.md`, `agents/critic.md` |
| OMC document-specialist | ours search-specialist | merge; curl, no WebFetch (user rule) | `agents/document-specialist.md`; delete `search-specialist.md` |
| OMC explore, caveman cavecrew-investigator | built-in Explore | use built-in; drop both | none |
| OMC designer | ours frontend-engineer | merge into ours | `agents/frontend-engineer.md` |
| OMC executor, caveman cavecrew-builder | none local | merge; builder scope rules become a section | `agents/executor.md` |
| OMC code-simplifier | built-in `/simplify` | use built-in; drop | none |
| OMC git-master | caveman-commit skill | take theirs; preload `commit-message` skill | `agents/git-master.md` |
| OMC qa-tester, scientist, test-engineer, writer | none | take theirs | same names |

Each worker confirms or overrides a row after reading both files, and records the reason in the ledger.

## Decision matrix: skills

| Incoming | Overlaps | Decision |
|---|---|---|
| plan, ralplan, deep-interview, execute | built-in plan mode | port; write plans to `.ai-work/changes/NN-*/` |
| verify (OMC), verify-and-stop (caveman) | ours verified-tackle, verifier agent | merge into `verify` |
| review (OMC), caveman-review | built-in `/code-review`, ours complete-pr-review, pr-reviewer skill | worker reads all and decides; prefer built-in for diffs |
| trace (OMC), investigate-first (caveman) | debugger agent, Empirical Verification rules | merge into `trace` |
| research, external-context (OMC) | ours verified-answer | merge into `research`; output to `.ai-work/explorations/` |
| minimal-code-discipline (OMC), lean-build (caveman) | CLAUDE.md guardrails | merge into `minimal-code-discipline` |
| surgical-patch, safe-refactor, migration (caveman) | none | take theirs |
| ai-slop-cleaner | built-in `/simplify` | keep (deletion-first, different trigger) |
| deepinit | built-in `/init` | keep (hierarchical AGENTS.md) |
| autopilot, ralph, ultragoal, autoresearch, self-improve, team | built-in loop, ScheduleWakeup, agent teams | port without OMC state; `disable-model-invocation: true` |
| drydock, launch, loft, ask-navigator | ours verified-tackle | worker decides per file |
| release, skillify, remember, visual-verdict | ours recall, claude-mem | port; remember writes to CLAUDE.md, `.ai-work/notes/` or claude-mem |
| configure-notifications | ours slack-notify hooks | rebuild as our own: native hook scripts, URLs from env vars |
| hud | none | rebuild as `statusline.sh` (no skill) |
| caveman, ultracave, megacave, caveman-compress, caveman-commit (renamed `commit-message`), caveman-evidence-review | CLAUDE.md terse mode | port; no hooks, CLAUDE.md keeps the default-on rule |
| cancel, debug (OMC), graph, ask, omc-setup, omc-doctor, skill, project-session-manager, wiki, caveman-setup, caveman-stats, caveman-help, caveman-manage, caveman-discover, caveman-learn, caveman-optimize, caveman-explore, cavecrew | OMC or caveman runtime, built-in tools, or an earlier user decision | drop; worker confirms each and logs why |

`wiki` and the OMC memory tools were removed earlier on purpose (see `hooks/strip-omc-memory-hooks.mjs`: "no claude-mem dup").

## Hard rule

- `/etc/claude-code/managed-settings.json` with `strictKnownMarketplaces` = `anthropics/claude-plugins-official` plus `nextlevelbuilder/ui-ux-pro-max-skill` (user exception for one project at local scope, ledger row 4.6). `thedotmack/claude-mem` dropped 2026-12-02, ledger row 4.3. The user installs it with sudo.
- A PreToolUse hook `hooks/block-plugin-install.sh` that denies Bash commands running `claude plugin install|marketplace add|enable` and Edit/Write of `enabledPlugins` or `extraKnownMarketplaces` in settings files.
- A rule in `CLAUDE.md`.

#### Scenario: allowlist blocks a framework marketplace
Given the managed file is installed
When anyone runs `claude plugin marketplace add Yeachan-Heo/oh-my-claudecode`
Then Claude Code refuses with an error that names the managed policy

#### Scenario: Claude cannot install a plugin
Given the hook is registered
When Claude runs `claude plugin install x@y` through Bash
Then the hook denies the call with exit code 2 and a reason

#### Scenario: no plugin code runs after removal
Given the plugins are uninstalled and the settings cleaned
When a new session starts
Then no hook output says "CAVEMAN MODE" or "OMC", and `/plugin` lists neither plugin

#### Scenario: statusline works without OMC
Given `statusLine` points to `statusline.sh`
When the script gets the sample statusline JSON on stdin
Then it prints one line with model, directory, git branch and context percent, and exits 0
