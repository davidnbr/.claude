---
name: ralph
description: Use when a task must be finished completely, story by story, with no scope cut - turns it into stories with testable acceptance criteria in tasks.md, works each one until its criteria are proven, then runs a review pass, a deslop pass and a regression run. Pairs with the built-in /goal to keep turns going.
argument-hint: "<task or .ai-work/changes/NN-name path> [--no-deslop]"
---

# Ralph

Finish the whole task. Partial work never counts as done.

A vague request ("ralph improve the app") goes to `/plan-work` first. A request with a file, symbol, issue number, error, test target or numbered steps is clear enough to start.

## Keep it running
Skills cannot hold a session open. Give the user a `/goal` condition to type. The `/goal` evaluator checks it after every turn and starts another turn until it holds. It judges only what the transcript shows, so the condition must name a check Claude runs. Source: https://code.claude.com/docs/en/goal.md.

Example:
```text
/goal every story in .ai-work/changes/03-add-auth/tasks.md is checked, `npm test` exits 0, and no test file was deleted, or stop after 30 turns
```

## Steps
1. **Stories.** In `.ai-work/changes/NN-<verb-name>/tasks.md`, split the task into stories small enough for one pass. Each story gets concrete acceptance criteria ("`parse()` returns `[]` for empty input", "`tests/auth.test.ts` passes"). Never keep generic criteria like "implementation is complete". Order foundations first.
2. **Pick** the first unchecked story.
3. **Build it.** Do the work yourself. Use subagents only when the user asks for them. Add new sub-tasks you discover as new stories.
4. **Prove each criterion** with fresh evidence: run the test, build, lint or typecheck and read the output.
5. **Criterion proven false?** If a measurement shows a criterion is wrong (the plan said 16 files, there are 12), do not delete it and do not pretend it passed. Strike it through, add the corrected criterion under it, and append a ledger row: original text, correction, reason, evidence.
6. **Check it off** only when every active criterion holds. Append a ledger row with the evidence and anything learned.
7. **Loop** to step 2 until no story is open.
8. **Review pass.** Review the changes against the acceptance criteria. Check correctness, reuse, and whether a much simpler approach exists. Look at callers and callees too, not only changed files. Use `code-reviewer` or `architect` as a subagent only when the user asks. Fix what it finds and review again.
9. **Deslop pass.** Unless `--no-deslop`: run `/ai-slop-cleaner` on the changed files only.
10. **Regression run.** Re-run tests, build and lint after the cleanup. If something broke, fix it or revert the cleanup, then run again.
11. **Report.** Continue from step 8 to step 11 in one go. An approval in step 8 is not a stopping point.

## Stop and ask when
- A blocker needs the user: missing credentials, unclear requirement, external service down.
- The same failure comes back 3 times. Report it as a likely fundamental problem.
- The user says stop.

## Never
- Cut scope, delete or skip tests, or weaken a check to get green.
- Claim done with "should work" or "looks good".

## Done means
- Every story checked, no open item in `tasks.md`.
- Fresh test and build output shows success.
- Refuted criteria kept and amended in the ledger.
- Review, deslop and regression passes done.
