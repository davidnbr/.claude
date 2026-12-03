---
name: autoresearch
description: Use when a metric must be pushed up by repeated experiments ("autoresearch", "self-improve", "keep improving until the score goes up") - runs one change per iteration against a fixed evaluator command, keeps a change only when the score improves, reverts the rest, and logs every iteration. Needs a mission and an evaluator; /deep-interview --autoresearch sets them up.
argument-hint: "<mission file or goal> [--max-iterations N] [--max-minutes M]"
---

# Autoresearch

Improve one measurable thing by small experiments. The evaluator decides. Your opinion does not.

## Needs
- **One mission**: what to improve and the scope (files that may change).
- **One evaluator**: a command that prints JSON `{"pass": true|false, "score": <number>}`. It must be fixed for the whole run. Never edit the evaluator, its fixtures or its tests during a run.
- **A stop rule**: `--max-iterations` (default 10) or `--max-minutes`.

Missing any of these: run `/deep-interview --autoresearch` first.

## Files
`.ai-work/explorations/YYYY-MM-DD-autoresearch-<slug>.md` holds the mission, the evaluator command, the baseline and one row per iteration:

| # | Idea | Approach family | Score | Kept | Commit or revert | Note |
|---|---|---|---|---|---|---|

## Setup
1. Work on a branch: `autoresearch/<slug>`. Never on main.
2. Run the evaluator on a clean tree. Record the baseline score.

## Each iteration
1. **Pick one idea.** Read the log first. Do not repeat a failed idea. After 3 rejected ideas from the same approach family (caching, algorithm swap, data layout, config tuning, dependency change, removal), switch family.
2. **Make one change** inside the mission scope.
3. **Run the evaluator.** Read the real output.
4. **Keep or revert.** Score better than the best so far and `pass` true: commit with the score in the message. Else: `git restore` the change.
5. **Log the row.** A failed iteration does not stop the run.

## Stop when
- The stop rule is reached.
- 5 iterations in a row bring no gain. Report a plateau.
- The evaluator itself fails to run. Fix nothing in it; report.
- The user says stop.

## Report
Baseline, best score, kept commits, the ideas that failed and why, and a next idea. The branch is not merged. The user decides.

To repeat a mission on a schedule, use `/loop` or `/schedule` with the same mission file, one mission per job.
