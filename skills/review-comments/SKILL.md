---
name: review-comments
description: Use when the user wants short, paste-ready code review comments ("terse review", "one line per finding") - formats findings as location, severity, problem and fix. Formats only; for a full review use /complete-pr-review or /code-review.
argument-hint: "[diff, PR or file]"
---

# Review Comments

One line per finding: location, problem, fix.

## Format
`<file>:L<line>: <severity>: <problem>. <fix>.` Drop the file part for a one-file diff.

Severities:
- `bug`: broken behavior; will cause an incident.
- `risk`: works but fragile (race, missing null check, swallowed error).
- `nit`: style, naming, small cleanup. The author may ignore it.
- `q`: a real question, not a hidden suggestion.

## Keep
- Exact line numbers.
- Exact symbol names in backticks.
- A concrete fix. Never "consider refactoring this".
- The why, when the fix does not make it obvious.

## Drop
- "I noticed that", "It seems like", "You might want to consider".
- Praise on each comment. Say it once at the top if at all.
- A restatement of what the line does.
- Hedging. If unsure, use `q`.

## Examples
- `L42: bug: user can be null after .find(). Add a guard before .email.`
- `L88-140: nit: 50-line function does 4 things. Extract validate, normalize, persist.`
- `L23: risk: no retry on 429. Wrap in withBackoff(3).`

## Write a full paragraph for
- Security findings: give the class, the impact and a reference (CWE or OWASP).
- Architecture disagreements: give the reasoning.
- A new contributor who needs the why.

Then go back to one line per finding.

## Scope
Format only. Do not write the fix, approve, request changes or post comments unless the user asks.
