---
name: plan-work
description: Use before coding when a request is broad, vague or high-risk and needs a written, reviewed plan. Modes - interview (ask one question at a time), direct (plan from a detailed request), consensus (planner, architect and critic passes until the critic approves), review (critique an existing plan). Writes the plan to .ai-work/ and stops at "pending approval". Never implements.
argument-hint: "[--direct|--consensus|--review] [--deliberate] <task or plan path>"
---

# Plan Work

Plan first, build later. This skill only reads context and writes plan files. It never edits source code, commits, pushes or starts execution.

## Pick the mode

| Mode | When | What happens |
|---|---|---|
| Interview | Default for broad requests (vague verbs, no files named, touches 3 or more areas) | Ask one question at a time, then plan |
| Direct | `--direct`, or the request already names files, symbols, steps or acceptance criteria | Plan at once |
| Consensus | `--consensus`, "ralplan", or high-stakes work | Planner, architect and critic passes in a loop |
| Review | `--review`, or "review this plan" | Critic pass on an existing plan |

Fog test first: can you state the goal in one sentence, and name the first three decisions? If either answer is no, run `/deep-interview` before planning. If one decision can only be settled by seeing it, use `/loft`.

Deliberate depth: add it with `--deliberate`, or when the work touches auth or security, data migration, destructive or irreversible changes, a production incident, compliance or PII, or a public API break.

## Where plans go

Follow `~/.claude/CLAUDE.md` "Work Organization". A project `_bmad-output/`, `openspec/`, `CLAUDE.md` or `AGENTS.md` location wins.

- `.ai-work/changes/NN-<verb-name>/tasks.md`: the task list and ledger. Always.
- `.ai-work/changes/NN-<verb-name>/specs/spec.md`: the design, when someone must review it.
- One row in `.ai-work/roadmap.md` with status `proposed`.

Size check before you write `tasks.md` ("Change size" in `~/.claude/skills/session-close/roadmap-format.md`): a `DoD:` line, 8 tasks or fewer, each task one session or less with one check that proves it. If the work is bigger, plan several changes under one roadmap topic, each with its own outcome, and ask the user which one comes first.

## Interview mode

1. Classify each question before you ask it.
   - Codebase fact ("where is X?", "what pattern do we use?"): find it yourself with Glob, Grep and Read. Never ask the user.
   - Preference, scope, priority, risk tolerance: ask the user with `AskUserQuestion`, one question, 2 to 4 options.
   - A free-form value (a name, a port): ask in plain text.
2. Build each question on the last answer.
3. Present design options one at a time: approach, pros, cons. Recommend only after the user reacts.
4. Look for hidden requirements, edge cases and risks (the analyst lens).
5. Stop asking when the plan is clear enough to write. Do not over-interview.

## Consensus mode

Run the lanes yourself, in order, in this session. Use subagents (`planner`, `architect`, `critic`) only when the user asks for them. Each lane judges the same fixed plan snapshot and does not change it.

1. **Planner pass.** Write the plan and a short decision record:
   - Principles (3 to 5)
   - Decision drivers (top 3)
   - Options (2 or more), with bounded pros and cons. If only one option is viable, say why each other option fails.
   - Deliberate depth adds a pre-mortem (3 failure scenarios) and a test plan for unit, integration, e2e and observability.
2. **Architect pass.** Give the strongest case against the favored option, at least one real trade-off, and a synthesis when one exists. Flag broken principles.
3. **Critic pass.** Do not read the architect output first. Check that options match principles, alternatives are fair, risks have mitigations, acceptance criteria are testable and verification steps are concrete. Verdict: `APPROVE`, `ITERATE` or `REJECT`. In deliberate depth, reject a weak pre-mortem or test plan.
4. On `ITERATE` or `REJECT`: merge both reviews into a revision, then repeat passes 2 and 3. Stop after 5 rounds and show the best version with a note that the critic did not approve.
5. On `APPROVE`: apply the accepted improvements, add a short change log, and add an ADR: Decision, Drivers, Alternatives considered, Why chosen, Consequences, Follow-ups.

A lane run in the same context as the author is weaker than a fresh one. Say so in the output, and offer a subagent critic pass if the user wants independence.

## Review mode

Read the plan file. Apply the critic pass. Return `APPROVED`, `REVISE` (with specific fixes) or `REJECT` (replan).

## Every plan holds

- Requirements summary
- Acceptance criteria: testable, with numbers in place of vague words ("p99 < 200 ms", not "fast")
- Implementation steps with file references
- Risks and mitigations
- Verification steps
- Consensus mode: the decision record and the ADR

Quality bar: most claims cite a file and line, almost every criterion is testable, every file reference exists.

## End

Mark the plan `pending approval`. Then ask with `AskUserQuestion`: approve and run `/execute`, approve and run `/verified-tackle`, request changes, or reject. "Just do it" without a named path ends planning. It is not execution approval.
