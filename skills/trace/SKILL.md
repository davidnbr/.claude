---
name: trace
description: Use for an ambiguous "why did this happen?" question (a regression, latency, odd config or routing behavior, a surprising test or experiment result) - builds competing hypotheses, gathers evidence for and against each, runs a rebuttal round and names the one probe that best separates the leaders. Explains causes; does not fix.
argument-hint: "<observation to trace>"
---

# Trace

Explain why an observed result happened. Do not jump to a fix. For a known bug that needs a fix, use the `debugger` agent in fix mode.

## Contract
Keep these apart in every trace:
1. Observation: what was seen, quoted exactly
2. Hypotheses: deliberately different explanations
3. Evidence for each
4. Evidence against each, and gaps
5. Current best explanation
6. Critical unknown: the missing fact that keeps the leaders apart
7. Discriminating probe: the cheapest next step that collapses the uncertainty

## Evidence strength (strongest first)
1. Controlled reproduction or direct experiment
2. Primary artifacts with clear origin: logs, metrics, traces, configs, git history, file:line behavior
3. Independent sources that agree
4. Inference from one code path
5. Circumstantial clues: timing, naming, resemblance to an old bug
6. Intuition or analogy

Rank a hypothesis down when stronger evidence contradicts it.

## Steps
1. Restate the observation exactly.
2. Write 3 different hypotheses. Default lanes, unless the problem suggests better ones:
   - Code path or implementation
   - Config, environment or orchestration
   - Measurement or assumption mismatch: the check itself is wrong. Example: one key applied across many tenants or streams, a filter that does not match the schema grain, a column name assumed to exist in every runtime.
3. Work each lane yourself, one at a time. Use `debugger` subagents in trace mode, one per lane, only when the user asks for subagents. For each lane: evidence for, evidence against, the prediction it makes that the others do not, and its critical unknown.
4. Apply the lenses that can find a missed cause:
   - Systems: retries, queues, backpressure, feedback loops, upstream and downstream failures
   - Pre-mortem: assume the leader is wrong. What would embarrass this trace later?
   - Science: controls, confounders, measurement bias, falsifiable predictions
5. Rebuttal round: the strongest runner-up attacks the leader. The leader answers with evidence, not assertion. Re-rank if it loses.
6. Merge hypotheses only when they share one causal mechanism, or independent evidence points to the same cause. Similar wording is not convergence.
7. Run the discriminating probe when it is cheap and safe. Otherwise recommend it.
8. Do not edit product code until one mechanism explains all the evidence. Stop when the evidence names the cause or the exact blocker. Fix only when the task asks for a fix.

## Rank a hypothesis down when
- Stronger evidence contradicts it.
- The observation it predicts is absent.
- It needs extra unverified assumptions.
- It explains fewer facts than the leader.
- It lost the rebuttal round.

Say which reason applied.

## Output
### Observed result
### Ranked hypotheses
| Rank | Hypothesis | Confidence | Evidence strength | Why it ranks here |
|---|---|---|---|---|
### Evidence for and against, per hypothesis
### Rebuttal round
### Convergence notes
### Most likely explanation
### Critical unknown
### Discriminating probe
