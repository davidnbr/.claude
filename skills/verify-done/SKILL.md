---
name: verify-done
description: Use before claiming a feature, fix or refactor is complete - turns "it should work" into evidence from tests, builds and direct checks, and hunts fake completion (TODO stubs, skipped tests, unimplemented branches). The built-in /verify runs the app and watches it; this skill checks the whole claim.
argument-hint: "[claim or change to verify]"
---

# Verify Done

Prove the claim, or say plainly that it is not proven.

## Steps
1. Write down the exact behavior that must be true.
2. Run checks in this order. Stop at the first one that proves the claim end to end.
   1. Existing tests for the changed code
   2. Typecheck, lint and build
   3. Narrow direct commands (call the function, hit the endpoint, run the CLI)
   4. Run the real app and observe it (the built-in `/verify` does this)
   5. Manual steps for the user, with the expected output, when nothing above is possible
3. Hunt fake completion in the changed files: `TODO`, `FIXME`, `test.skip`, `.only`, `xit`, `pending`, `NotImplementedError`, `pass`-only bodies, empty catch blocks, hard-coded test returns.
4. Report.

## Rules
- "Accepted", "valid", "rendered" and "dry-run clean" are intermediate. Only the real run observed landing proves "it works".
- Quote each failure exactly, with the shortest decisive line.
- If no realistic check exists, say so. Do not bluff.
- Do not fix things during verification. Report them. The fix is a separate pass.
- Evidence must be re-runnable: give the command, not only the result.
- Reuse an earlier result only when the repo state is the same as when it ran.
- Run focused checks before wide gates. Stop when the claim is proven. Add no polish, cleanup or extra tests after that.

## Output
- Claim
- Checks run (commands) and results: PASS, FAIL, UNAVAILABLE (tool or environment missing) or BLOCKED (needs the user or access), each with the reason
- Fake-completion hits (file:line), or "none found" with the pattern list used
- Verdict: VERIFIED, PARTIAL (what is missing) or FAILED
