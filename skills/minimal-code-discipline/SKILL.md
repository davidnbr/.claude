---
name: minimal-code-discipline
description: Use when the user asks for a lean, minimal or YAGNI change, or when a diff grows past the request - applies existence-first, reuse-before-write, the dependency ladder and the shortest correct diff, while never cutting validation, error handling, security or accessibility.
---

# Minimal Code Discipline

Keep the diff small and obviously correct. `ai-slop-cleaner` removes slop after it lands. This skill stops it from being written.

Do not use it when the user asks for a broad, feature-rich build, or for throwaway scaffolding. Their scope wins.

## The ladder
1. **Existence first.** Does this change need to exist? Skip work that serves only a guessed future need.
2. **Reuse before writing.** Search for an existing helper, type or pattern. Never copy a helper that lives a few files away. Reuse it, or move it to one shared place.
3. **Dependency ladder.** Standard library, then platform feature, then a dependency already installed. Hand-written code last. No new dependency for a few lines of code unless the user approves it.
4. **Understand, then cut.** Read the code and follow its execution path. Then ship the shortest correct diff.
5. **Boring beats clever.**
6. **Mark the ceiling.** A deliberate simplification gets one short comment: the accepted limit and what would justify replacing it.
7. **Root cause.** Fix the cause shared by every caller, not one patch per symptom.

## New feature slice
1. Write the observable acceptance and the non-goals first, from the request and the repo.
2. Trace the path from the entry point through each layer that owns an invariant. Deliver the whole path. Do not squeeze it into one file or a local patch.
3. Leave out modes, providers, config and extension points that acceptance does not need. Each new service, dependency or migration needs a stated reason.
4. Run the path. Stop when acceptance passes. Report only omissions that matter.

## Never cut
- Validation where data crosses a trust boundary
- Error handling that prevents data loss
- Security controls
- Accessibility basics
- Scope the user asked for

## Before done
- Every added line earns its place.
- No duplicate helper, no speculative option or flag.
- The "never cut" list is intact.
- Tests pass and behavior is unchanged except as requested.
