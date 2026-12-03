---
name: research
description: Use when the next step depends on something not yet known - investigates a question in the repo and in primary docs and returns sourced findings tagged VERIFIED, PARTIAL or OPEN. Answers questions; never implements. For a single technical question use /verified-answer.
argument-hint: "<question>"
---

# Research

Replace assumptions with evidence. Say plainly what stays unknown.

## Steps
1. State the question so it is clear when it is answered. For a broad external topic ("best practice for X", "A vs B"), split it into 2 to 5 independent facets and answer each one.
2. Search the repo first: Glob, Grep, Read. Local evidence beats memory.
3. For an SDK, framework, CLI or cloud API: read the official docs for the version in use (lockfiles, `package.json`, `requirements*.txt`, provider pins). Use doc MCP servers (Context7, Ref, Microsoft Learn) or WebSearch, then `curl` the page and grep it. Never use Fetch or WebFetch.
4. Search more than one way when the answer can hide: by file, by symbol, by caller, by git history.
5. Run a cheap experiment when the claim is testable. Docs are the floor.
6. Keep going until a new pass finds nothing new.
7. Work the facets yourself. Use `document-specialist` subagents, one per facet and 5 at most, only when the user asks for subagents.

## Rules
- Cite each finding: file:line, a command you ran, or a URL you fetched.
- Tag each claim VERIFIED, PARTIAL or OPEN.
- Report evidence that contradicts the tidy story.
- Do not implement as a side effect.
- Save results worth keeping in `.ai-work/explorations/YYYY-MM-DD-<topic>.md` and sources in `.ai-work/notes/YYYY-MM-DD-<topic>-sources.md`.
- Downloaded pages go to `$TMPDIR`, never into the repo.

## Output
- The question
- Findings, each with its tag and source
- What stays unknown, and why
- The next step, if one follows
