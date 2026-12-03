---
name: execute
description: Use when the task is understood and approved and the job is to build it - takes an agreed plan or a clear request to working code with evidence. For gated, ledgered delivery with empirical probes use /verified-tackle instead.
argument-hint: "<task or .ai-work/changes/NN-name path>"
---

# Execute

Take a task from agreed intent to working code, with evidence that it works.

## Steps
1. Confirm the task is clear enough to build. If it is not, run `/plan-work` first.
2. Read the plan, if one exists. Read the code each step touches. Reuse existing helpers and patterns (see the Refactoring Protocol in `~/.claude/CLAUDE.md`).
3. Split the work into units. Do the units yourself in this session. Use `executor` subagents for independent units only when the user asks for subagents.
4. Make the smallest correct change per unit.
5. Verify each unit as you go: run the narrowest test or command that proves it.
6. Tick each task in the change's `tasks.md` and append a ledger row with the evidence.

## Scale
- One unit: implement, verify, done.
- Several units: keep a task list and work through it in order.
- Long or open-ended: keep the list in `tasks.md` and continue until it is empty or blocked.

## Rules
- Prefer deletion over addition when behavior stays the same.
- No new dependency without an explicit request.
- Keep diffs small and reversible.
- Placeholder TODOs, `test.skip`, `.only` and stub tests are blockers, not progress.
- Do not approve your own work. Finish with `/verify-done`, and with `/complete-pr-review` or `/code-review` for review.
- Commit only when the user asks.

## Done means
- No open task in the list.
- Tests pass, or each failure is reported with its output.
- Evidence is collected for each claim.

## Output
- Files changed
- What was built
- Evidence it works (commands and results)
- What is still open
