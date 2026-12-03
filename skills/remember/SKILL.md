---
name: remember
description: Use when the user wants to keep what was learned in a session - sorts each finding into the right durable place (project CLAUDE.md or AGENTS.md, .ai-work notes or ledgers, auto memory, claude-mem) and flags duplicates and stale entries.
argument-hint: "[topic or 'this session']"
---

# Remember

Move reusable knowledge out of chat history into the place where the next session will find it.

## Where things go

| Kind | Destination |
|---|---|
| A rule every session in this repo must follow | Project `CLAUDE.md` or `AGENTS.md` |
| A rule for every project | `~/.claude/CLAUDE.md` or `~/.claude/rules/*.md` (ask first) |
| A finding for one change | That change's ledger in `.ai-work/changes/NN-*/tasks.md` |
| A finding across changes | `.ai-work/notes/findings.md` |
| A decision or verdict | `.ai-work/notes/` |
| Research with sources | `.ai-work/explorations/` and a sources note |
| Where to resume this conversation | `.ai-work/sessions/NN-*.md` |
| A correction or preference Claude should keep for this repo | Auto memory: `~/.claude/projects/<project>/memory/` (`MEMORY.md` index, first 200 lines or 25KB load at start). Source: https://code.claude.com/docs/en/memory.md |
| A personal preference or lesson for every project | `~/.claude/CLAUDE.md` or `~/.claude/rules/`, only after the user approves the wording |

## Steps
1. Gather the session's findings.
2. Classify each one: durable fact, working note, user preference, or duplicate, stale or conflicting.
3. Propose a destination for each. Ask with `AskUserQuestion` before you write to a global file.
4. Write only to the chosen place. Ledgers are append-only.
5. List the duplicates and conflicts that need cleanup.

## Rules
- Keep entries short and actionable.
- Mark an uncertain item as uncertain.
- Never store secrets, tokens, PII or customer data.
- A rule that must always run belongs in a hook, not in a memory file. Say so when you see one.

## Output
- What was stored, and where
- Duplicates or conflicts found
