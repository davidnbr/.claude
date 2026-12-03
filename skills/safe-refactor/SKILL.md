---
name: safe-refactor
description: Use to restructure code without changing behavior (extract, consolidate, move ownership, clean up) - sets the behavior boundary and a proof before the first edit, moves one boundary at a time, and runs the same proof after.
argument-hint: "<what to restructure>"
---

# Safe Refactor

1. **Set the boundary.** Write down what must not change: public interfaces, errors and failure behavior, ordering, output, compatibility.
2. **Set the proof before editing.** Run the tests that cover the code and record the result. No tests cover it? Add characterization tests first, or tell the user the risk.
3. **No feature changes.** A behavior change found on the way goes in a separate change.
4. **One boundary at a time.** Each step builds and passes the tests on its own.
5. **No growth.** No new dependency or config unless correctness needs it.
6. **Run the same proof after.** Same commands, same result.

Stop when the behavior matches and the asked-for structure is in place.
