---
name: deepinit
description: Use to document a whole codebase for agents with one short instruction file per significant directory (nested CLAUDE.md, or AGENTS.md if the repo uses that), parents before children, preserving manual notes on re-runs. The built-in /init writes only the root file.
argument-hint: "[path] [--update]"
---

# Deep Init

Write one instruction file per significant directory, so an agent working in that directory gets its local context.

## Which file name
Claude Code loads `CLAUDE.md` files above the working directory at launch, and loads nested ones on demand when it touches a file in that subdirectory. It reads `AGENTS.md` only when no `CLAUDE.md` exists in the working directory or above it. Source: https://code.claude.com/docs/en/memory.md ("How CLAUDE.md files load", "AGENTS.md").

- The repo already uses `CLAUDE.md`, or has neither file: write `CLAUDE.md`.
- The repo uses `AGENTS.md` for other coding tools: write `AGENTS.md`, and keep a root `CLAUDE.md` that imports it with `@AGENTS.md`.
- A rule tied to file types, not to a folder: suggest `.claude/rules/<topic>.md` with `paths:` in place of a folder file.

## Steps
1. **Map.** List directories with Glob. Skip `node_modules`, `.git`, `dist`, `build`, `__pycache__`, `.venv`, `coverage`, `.next`, `.nuxt`, `vendor`, generated output.
2. **Plan.** Order directories by depth. Parents first, so links resolve.
3. **Write each level.** For each directory: read its files, work out its purpose and links, write the file. Do it yourself. Use `writer` subagents per level only when the user asks for subagents.
4. **Update mode.** When a file exists, read it first. Update the generated sections. Keep everything below the `<!-- MANUAL -->` line unchanged.
5. **Validate.**
   - Every parent link resolves.
   - No file sits in a directory that no longer exists.
   - Every significant directory has a file.
   - Every file name in a table exists (check with Glob).

## Skip or shrink
| Directory | Action |
|---|---|
| Empty | Skip |
| Only subdirectories | Short file: purpose and subdirectory table |
| Only generated files (`*.min.js`, `*.map`) | Skip |
| Only config files | Short file on what the config controls |

## Template
```markdown
<!-- Parent: ../CLAUDE.md -->
# <directory>

## Purpose
<one paragraph: what lives here and its role>

## Key files
| File | Description |
|---|---|

## Subdirectories
| Directory | Purpose |
|---|---|

## Working here
- <conventions, patterns, pitfalls>
- Test with: <exact command>

## Depends on
- Internal: <paths>
- External: <packages with versions from the lockfile>

<!-- MANUAL: notes below this line are kept on regeneration -->
```

## Rules
- Facts from the code only. No generic boilerplate ("use best practices").
- Keep each file short. Every line costs context in every session that loads it.
- Test commands must be commands you ran or found in the repo's scripts.
- Never copy secrets or `.env` values into a file.
