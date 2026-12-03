---
name: loft
description: Use when a design question stalls in words and the user must see or click it to decide ("we have to see it first", "steps or cards?", "does this state model feel right?") - builds a throwaway artifact on a loft/ branch (a pure logic module in a clickable page, or 3 structurally different UI variants behind one switcher), records the user's decision, and keeps the artifact out of main.
argument-hint: "<one design question>"
---

# Loft

Settle the shape before building the real thing. The artifact is a tool for seeing. It is never a head start on the deliverable. The user's reaction is the decision.

## Do not loft when
- The repo or one question to the user answers it.
- The goal itself is unclear. Use `/deep-interview`.
- An ADR or spec already settled it.
- It is a bug. Use `/trace`.

## Pick the fork
**Logic fork** (state, rules, data shape, algorithm):
1. Write the core as a pure module: no DOM, no I/O, no framework. Once confirmed, it can move into the codebase unchanged.
2. Wrap it in one HTML page: one button per scenario, edge cases in order, full state shown after each click.

**UI fork** (layout, navigation, density):
1. One route with 3 variants that differ in structure: information layout, navigation model, density. Three color schemes answer nothing.
2. A switcher on the page cycles the variants. Use real data where you can.

## Rules
- One question per loft. Two questions are two lofts.
- Branch `loft/<name>`. Nothing from it reaches main.
- Run it with the repo's simplest existing serve command, or as one HTML file. No new build step.
- No tests, no persistence, no error handling past the happy path.
- Expect pushback. Revise on the branch in the same session.
- If it starts to grow into production code, stop. That is real work for `/plan-work`.

## Record the answer
1. Write the decision where it belongs: the spec's design section, the ADR, or the change's ledger. Use the user's words and one line of why.
2. Commit the artifact on its `loft/` branch as the record. Do not push or merge it unless the user asks.
3. The real work starts fresh from the decision.

## Done means
The user reacted, the decision is written down, the artifact sits on its branch, and main has no line of it.
