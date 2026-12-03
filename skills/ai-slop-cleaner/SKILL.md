---
name: ai-slop-cleaner
description: Use when the user says "deslop", "anti-slop" or "AI slop", or asks to clean code that works but is bloated, repetitive, over-abstracted or weakly tested - deletion-first, behavior-preserving cleanup in small passes, with a separate --review mode that only judges. Not for new features or redesigns.
argument-hint: "<files or area> [--review]"
---

# AI Slop Cleaner

Clean code without changing what it does. `minimal-code-discipline` prevents slop. This skill removes it.

## Rules
- Keep behavior unless the user asks for a change.
- Lock behavior with focused tests before you edit, when you can. If not, write the verification plan first.
- Stay inside the named files or the changed-file scope. Do not widen it without asking.
- Prefer deletion. Reuse existing helpers. No new dependencies.
- Small, reversible diffs, one smell per pass.

## Steps
1. **Lock behavior.** Name what must stay the same. Run or add the narrowest regression tests.
2. **Plan.** List the smells in scope. Order from safest deletion to riskiest consolidation.
3. **Classify each smell.**
   - Duplication: copied branches, twin helpers
   - Dead code: unused exports, unreachable branches, stale flags, debug leftovers
   - Needless abstraction: pass-through wrappers, single-use layers, speculative options
   - Boundary leaks: wrong-layer imports, hidden side effects, mixed responsibilities
   - Weak tests: behavior not locked, missing edge cases
   - UI defaults (review prompts, not bans): shadows on every surface, stacked eyebrow-title-description text, default blue or purple palettes with no brand reason, uniform 3 or 4 column grids, heavy gradients, small body text
4. **One pass at a time.** Dead code, then duplicates, then naming and error handling, then tests. Re-run the checks after each pass.
5. **Gates.** Tests, lint, typecheck, and any static or security checks for the touched area. If a gate fails, fix it or back out that cleanup.

## Review mode (`--review`)
Judge only. Do not edit.
1. Read the cleanup plan, the changed files and the test evidence.
2. Look for leftover dead code, missed duplicates, wrappers that still blur boundaries, weak tests, and behavior changes nobody asked for.
3. Give a verdict and the required follow-ups. A separate writer pass makes the fixes.

## Output
- Changed files
- Simplifications made
- Behavior lock: the tests and commands run, with results
- Remaining risks
