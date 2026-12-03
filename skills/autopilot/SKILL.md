---
name: autopilot
description: Use when the user wants an idea built end to end hands-off ("autopilot", "build me", "full auto") - chains spec, plan, build, QA and a multi-lens review using our own skills. Not for a single fix, brainstorming, or a request to only explain or draft.
argument-hint: "<product idea or task>"
---

# Autopilot

Take a short idea to working, verified code. Each phase ends before the next begins.

For a single focused fix use `/execute`. For brainstorming, answer in chat or use `/plan-work`. In a repo with `_bmad-output/` use `/bmad-verified-tackle`; for gated delivery with ledgers and probes use `/verified-tackle`.

## Phases
1. **Spec.**
   - An approved plan exists in `.ai-work/changes/`: skip to phase 3.
   - The idea is vague (no files, features or constraints named): run `/deep-interview` first.
   - Else: pull out requirements, hidden constraints and edge cases, then write `specs/spec.md` for a new change.
2. **Plan.** Run `/plan-work --direct` on the spec. Stop for approval only if the user asked for it. Say in the report that the plan was self-approved.
3. **Build.** Run `/ralph` on the plan.
4. **QA.** Build, lint, test, fix. Up to 5 cycles. Stop early when the same error appears 3 times.
5. **Review.** Three lenses, one at a time, in this session: architecture (does it do the whole job, right layers), security (OWASP Top 10, secrets, input validation), quality (correctness, reuse, tests). Use `architect`, `security-auditor` and `code-reviewer` subagents only when the user asks. Fix what they find and review again, up to 3 rounds.
6. **Close.** `/verify-done`, then update the ledger and the roadmap row.

## Keep it running
Offer the user a `/goal` condition, for example: "every task in `.ai-work/changes/NN-name/tasks.md` is checked and `<test command>` exits 0, or stop after 40 turns".

## Stop and report when
- The same QA error survives 3 cycles.
- Review still fails after 3 rounds.
- The spec stays unclear after the interview.
- The user says stop.

## Done means
- All phases done.
- All review lenses pass.
- Fresh test and build output shows success.
- The user gets a summary: what was built, evidence, what stays open.
