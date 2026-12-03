---
name: compress-prose
description: Use when the user asks to shrink a memory or prose file (CLAUDE.md, AGENTS.md, a todo or notes file) to save input tokens - rewrites the prose terse in this session, keeps code, paths, links and structure exactly, and keeps a backup. Needs an explicit file path.
argument-hint: "<file path>"
disable-model-invocation: true
---

# Compress Prose

Make a prose file shorter so it costs fewer tokens on every load. Meaning stays.

## Gate
- Needs a file path. If the user pastes text, ask for a path or offer to save it to a file first.
- Prose files only: `.md`, `.txt`, `.typ`, `.tex`, or no extension.
- Never touch code or config: `.py`, `.js`, `.ts`, `.json`, `.yaml`, `.yml`, `.toml`, `.env`, `.lock`, `.css`, `.html`, `.xml`, `.sql`, `.sh`.
- Never open a file that looks like a secret (`.env*`, `*credentials*`, `*secret*`, keys).
- Skip files that end in `.original.md`.

## Backup
- File tracked in git with no uncommitted change: git is the backup. Say so.
- Otherwise copy it first to `${XDG_STATE_HOME:-$HOME/.local/state}/compress-prose/<name>.original.md`. Never put the copy next to the source, where it could load as context.

## Keep exactly
- Fenced and indented code blocks: every line, space and comment.
- Inline code in backticks.
- URLs, links, paths, commands, environment variables.
- Names of tools, libraries, APIs, people and projects.
- Dates, versions, numbers.
- Every heading text, list nesting, numbering, table shape and frontmatter.

## Cut
- Articles and filler: just, really, basically, actually, simply, generally.
- Courtesy and hedging: "make sure to", "you should", "it might be worth".
- Long phrases: "in order to" becomes "to"; "the reason is because" becomes "because".
- Connective padding: however, furthermore, additionally.
- Bullets that repeat each other. Keep one example where many show the same pattern.

Never drop not, never, no, only, except. A rule that loses a negation becomes the opposite rule.

## Example
Before: "You should always make sure to run the test suite before pushing any changes to the main branch. This is important because it helps catch bugs early."
After: "Run tests before push to main. Catches bugs early."

## Check
1. Diff the result against the backup. Every code block and inline code span is identical.
2. Every heading is still there, in the same order.
3. Count the negations before and after. The counts match.
4. Report the size before and after (`wc -w`).
