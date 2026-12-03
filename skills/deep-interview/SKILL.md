---
name: deep-interview
description: Use when an idea is vague and must become a clear spec before any build ("interview me", "deep interview", "ask me everything", "don't assume", "I have a vague idea") - asks one question at a time aimed at the weakest clarity area, scores ambiguity after each answer, and writes a spec at "pending approval". Never implements.
argument-hint: "[--quick|--deep] [--autoresearch] <idea>"
---

# Deep Interview

Find out what to build before anyone builds it. Ask about hidden assumptions, not feature lists.

Skip it when the request already names files, symbols or acceptance criteria. Then use `/plan-work --direct` or `/execute`. For a light interview inside planning, `/plan-work` is enough.

## Threshold
Ambiguity must drop to 20% or less (`--quick` 30%, `--deep` 10%). Say the threshold in the first line.

## Round 0: confirm the shape
Before scoring, list the 1 to 6 top-level parts that can succeed or fail on their own. Ask once with `AskUserQuestion`: "I read this as N parts: ... Add, remove, merge, split or defer any?" Lock the answer. Deferred parts stay listed but are not scored.

## Each round
1. **Facts first.** Find codebase facts yourself with Glob, Grep and Read. Never ask the user what the repo can tell you. When you ask about existing code, cite the file or symbol.
2. **Target the weakest part and area.** Name it and say in one sentence why it is the bottleneck. With more than one part, rotate between them so one part does not hide gaps in the others.
3. **Ask one question** with `AskUserQuestion`, headed `Round N | <part> | <area> | Ambiguity: X%`.

   | Area | Ask like |
   |---|---|
   | Goal | "When you say 'manage tasks', what does a user do first?" |
   | Constraints | "Must this work offline?" |
   | Success criteria | "What would make you say 'yes, that is it'?" |
   | Context (existing code) | "Auth uses JWT middleware in `src/auth/`. Extend that, or diverge?" |
   | Core thing (names keep shifting) | "You named Tasks, Projects and Workspaces. Which is the core one?" |

4. **Score** each area from 0.0 to 1.0, with one line of reason and the gap left. Use the weakest score across active parts.
   - New project: `ambiguity = 1 - (goal*0.40 + constraints*0.30 + criteria*0.30)`
   - Existing code: `ambiguity = 1 - (goal*0.35 + constraints*0.25 + criteria*0.25 + context*0.15)`
5. **Show progress**: a table of area, score, weight and gap; the ambiguity total; the next target.

## Challenge rounds
Use each one once, then go back to normal questions.
- **Round 4+, contrarian:** "What if the opposite were true? What if this constraint is not real?"
- **Round 6+, simplifier:** "What is the smallest version that still has value?"
- **Round 8+, if ambiguity is still above 30%, core-thing:** "What is this, at its core? Are we treating a symptom?"

## Limits
- From round 3: the user may stop early ("enough", "build it"). Warn if ambiguity is still above the threshold.
- Round 10: warn and offer to continue or stop.
- Round 20: stop and write the spec with the clarity reached.

## Spec
Write `.ai-work/changes/NN-<verb-name>/specs/spec.md`, plus `tasks.md` and a `proposed` roadmap row (`~/.claude/CLAUDE.md` "Work Organization").

Sections:
- Status: `pending approval`. Final ambiguity and threshold.
- Parts: active and deferred, with reasons.
- Goal (one sentence), Constraints, Non-goals.
- Acceptance criteria: testable, with numbers.
- Assumptions exposed and how each was settled.
- Technical context: cited files and patterns.
- Key entities and their relations.
- `#### Scenario:` blocks (Given / When / Then) for the main flows.
- Round log: one line per round (question, answer, score).

## End
Ask with `AskUserQuestion`: plan it with `/plan-work --consensus`, build it with `/autopilot`, refine more, or stop. "Just do it" ends the interview. It does not approve a build.

## `--autoresearch`
Set up an `/autoresearch` mission. Two extra gates: the mission is clear, and there is an evaluator command that prints `{"pass": bool, "score": number}`. Infer the evaluator only from strong repo evidence; otherwise keep asking. Then write the mission file and hand off to `/autoresearch`.
