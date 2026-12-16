---
name: session-close
description: Use at the end of a session, or when the user says "before we finish", "wrap up", "close the session" or "handoff". Puts every change, task done, improvement, enhancement, finding, check, step and decision of the session into the .ai-work ledgers, syncs every roadmap.md to the shared format, then gives the pending task list, a ~1000-word handoff prompt for the next agent, and the Planner task updates.
argument-hint: "[all]  (all = Planner updates for every roadmap row, not only the rows changed in this session)"
---

# Session close

Leave nothing in chat that the next session needs. The `.ai-work/` files are the source of truth.
Planner mirrors the roadmaps. The handoff prompt points at the files and does not replace them.

## Roots

These three roots hold every `.ai-work/` that the Planner board mirrors:

- `~/northhighland/infrastructure-management` (one `.ai-work/` per subproject)
- `~/northhighland/infrastructure-as-code`
- `~/OneDrive - North Highland/Documents/Infrastructure` (and nested ones, such as `General/Jira_Migration`)

## Steps

1. **Collect.** Run the read-only collector on all three roots:
   `bash ~/.claude/skills/session-close/collect-pending.sh ~/northhighland/infrastructure-management ~/northhighland/infrastructure-as-code "$HOME/OneDrive - North Highland/Documents/Infrastructure"`
   It prints each roadmap, each change with its status and open tasks, `BROKEN LINK` lines and
   `NOT IN ROADMAP` lines. Every `BROKEN LINK`, `NOT IN ROADMAP` and `status=unknown` line is a sync
   gap. Fix it in step 4 or list it in the report.
2. **Ledger pass.** Reread the whole conversation. For each `.ai-work/` touched in this session,
   append one ledger row per item to the change's `tasks.md`. Cover each kind:
   - changes made (files, scripts, config, live systems), with path or target;
   - tasks done (check the box in the same step);
   - improvements and enhancements, with the reason;
   - findings, tagged VERIFIED, PARTIAL or OPEN;
   - checks and probes: the command or the place checked, the result, PASS or FAIL;
   - steps the user ran, and what they reported;
   - decisions and approvals given in chat, quoted short;
   - failures, dead ends and what was ruled out;
   - new tasks found (add them to `## Tasks` as unchecked).
   A finding that crosses changes goes in `notes/findings.md`. Sources go in a sources note. Work
   with no change yet goes in an exploration or a session file. Append only. Never rewrite rows.
3. **Session file.** Fill `Touched`, `Instructions and approvals from chat`, `Stopped at`, `Next`
   and `Open questions` in the session file. Create it with the next free number if none exists.
4. **Roadmap sync.** For each roadmap that has a touched change or a sync gap, apply
   `~/.claude/skills/session-close/roadmap-format.md`. Update the row's Status, Next step and
   Updated date. Update Pending by topic, Recently done and Learnings. If a roadmap still uses an
   old format, follow "Moving an old roadmap" in that file. Show the user the diff before you save,
   because it rewrites a whole file. Never move status text into a roadmap cell.
5. **Verify.** Run the collector again. Every gap from step 1 must be gone or listed in the report.
   Check that every unchecked task of an active change shows in its roadmap's Pending by topic.
   Check the changed files for secrets, tokens, personal data and customer data. Run
   `git status --short` in each touched repo and list the uncommitted `.ai-work/` files.
6. **Report**, in the order below.

## Report

### 1. Pending tasks
Group by root, then project, then change. One line per open task: task number, the task, owner
or what it waits for. Put blocked items first in each group. End with the sync gaps that remain.

### 2. Handoff prompt
A fenced block of 900 to 1100 words, written for an agent with no memory of this session. Plain
prose and short lists. It must contain:
- the goal of the work and why it matters;
- each repo and `.ai-work/` path to read first, in order (roadmap, latest session file, the
  `tasks.md` of each active change);
- the current state: what works, what is proven, what is only claimed;
- what this session did, in a few lines, with links to the ledger rows;
- the next 3 to 5 actions in order, each with its acceptance check;
- open questions and who answers them;
- the rules that apply: dry-run first, no deletes without a gate, secrets never in chat or files,
  no WebFetch (search plus curl), cite sources, mask personal and customer data in output;
- the commands to verify the state before any edit.
Put no secrets, tokens, personal data or customer data in the prompt.

### 3. Planner updates
One block per Planner task whose roadmap row changed in this session (every row with `all`).
The Planner key comes from `roadmap-format.md`. Show it as copy-ready text:

```text
Task: [<project>] NN-<change-name>
Bucket: <project>
Progress: Not started | In progress | Completed
Label: Blocked (only when status is blocked)
Checklist (20 items or fewer, open tasks first):
  [ ] 1.3 <task>
  [x] 1.2 <task>
Notes (add at the top, keep the old text):
  YYYY-MM-DD: <what was done and why, 3 lines or fewer>. Next: <next step>. Record: <repo>/.ai-work/changes/NN-<name>/tasks.md
```

Map the status like this: `proposed` and `deferred` give Not started. `in-progress` and `blocked`
give In progress. `done` gives Completed. For `moved`, give the new key and say to close the old
task. A Pending-by-topic row with no change uses the key `[<project>] topic: <Topic>`.
This skill does not write to Planner. The user pastes the updates, or a sync script applies them
when one exists.

## Rules

- Do not end the session with a fact that exists only in chat.
- Do not commit unless the user asks. List what is uncommitted.
- Reread each file you wrote as a reviewer before you report.
- If a step cannot run (no access, no repo), say which and why in the report.
