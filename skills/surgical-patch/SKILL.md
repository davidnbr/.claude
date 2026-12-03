---
name: surgical-patch
description: Use to fix a bug or make a small behavior change at the narrowest layer that owns it - reproduce first, change one place, keep everything around it the same, add regression proof. Not for refactors or new features.
argument-hint: "<bug or change>"
---

# Surgical Patch

1. **Reproduce** the failure first when it is cheap. Otherwise capture the strongest evidence you can: the exact error, log line or failing input.
2. **Trace** the symptom to the mechanism that causes it. Cause unclear? Run `/trace` first.
3. **Change the narrowest layer** that owns the wrong behavior. Not a caller that hides it.
4. **Keep everything else**: unrelated behavior, the user's uncommitted changes, names, formatting. No cleanup, renames or new abstractions outside the fix.
5. **Prove it**: add one regression test that fails without the fix, when the repo has tests. Run it, then the nearest wider gate (the module's suite, typecheck or build).

Stop when the failure is fixed and the regression proof passes. Report the cause, the change and the proof.
