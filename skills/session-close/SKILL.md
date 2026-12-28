---
name: session-close
description: Use at the end of a session, or when the user says "before we finish", "wrap up", "close the session" or "handoff". Puts every change, task done, improvement, enhancement, finding, check, step and decision of the session into the .ai-work ledgers of the changes worked on, syncs their roadmap.md, ticks the tasks that the evidence shows are done, then gives the pending tasks and a ~1000-word handoff prompt. Gives the Planner updates only when the user asks for them ("session-close planner update").
argument-hint: "[planner update] [all]  (planner update = also show the Planner blocks; all = sweep every roadmap of the three roots)"
---

# Session close

Leave nothing in chat that the next session needs. The `.ai-work/` files are the source of truth.
Planner mirrors the roadmaps. The handoff prompt points at the files and does not replace them.

## Scope

By default the close covers only the session scope:

- the changes this session worked on (tasks, ledger rows or files touched for them);
- the `.ai-work/` folders that hold them (the folder of the change's roadmap, for example
  `~/northhighland/infrastructure-management/atera-dotnet-upgrade`). If the session touched no
  change, use the `.ai-work/` of the current folder or repo.

Other changes, other projects and other repos stay out of the report, the handoff prompt and the
Planner blocks. A gap or flag outside the scope is not fixed and not listed.
With the `all` argument, the close sweeps every roadmap under the roots below.

Planner updates are off by default. Show them only when the arguments or the user's message name
Planner (`planner`, `planner update`). `all` alone does not turn them on.

## Roots

These three roots hold every `.ai-work/` that the Planner board mirrors (used with `all`):

- `~/northhighland/infrastructure-management` (one `.ai-work/` per subproject)
- `~/northhighland/infrastructure-as-code`
- `~/OneDrive - North Highland/Documents/Infrastructure` (and nested ones, such as `General/Jira_Migration`)

## Steps

1. **Collect.** Run the read-only collector on each scope folder (the folder that holds
   `.ai-work/`), for example:
   `bash ~/.claude/skills/session-close/collect-pending.sh ~/northhighland/infrastructure-management/atera-dotnet-upgrade`
   With `all`, pass the three roots instead. It prints each roadmap, each change with its status and open tasks, `BROKEN LINK` lines and
   `NOT IN ROADMAP` lines. Every `BROKEN LINK`, `NOT IN ROADMAP` and `BAD STATUS` line is a sync
   gap. Fix it in step 5 or list it in the report. `LARGE` and `LONG` lines are size flags
   ("Change size" in `roadmap-format.md`), not sync gaps. Never split a change in this skill.
   If this session works in a linked worktree, compare its `.ai-work/` with the main checkout's
   files (`ls`, `diff -q`). When the main checkout has newer or uncommitted `.ai-work/` files, write
   only new files in the worktree. Draft edits to existing files in the scratchpad and show them.
2. **Ledger pass.** Reread the whole conversation. For each `.ai-work/` touched in this session,
   append one ledger row per item to the change's `tasks.md`. Cover each kind:
   - changes made (files, scripts, config, live systems), with path or target;
   - tasks done (the box is checked in step 3);
   - improvements and enhancements, with the reason;
   - findings, tagged VERIFIED, PARTIAL or OPEN;
   - checks and probes: the command or the place checked, the result, PASS or FAIL;
   - steps the user ran, and what they reported;
   - decisions and approvals given in chat, quoted short;
   - failures, dead ends and what was ruled out;
   - new tasks found (add them to `## Tasks` as unchecked).
   A finding that crosses changes goes in `notes/findings.md`. Sources go in a sources note. Work
   with no change yet goes in an exploration or a session file. Append only. Never rewrite rows.
3. **Task check.** The boxes in `tasks.md` are often behind the ledger. For each change in scope,
   go through every open task, not only the ones this session worked on. The collector prints
   `[ledger: N rows, last <date>]` after an open task that has ledger rows. Read those rows, the
   session's work and the task text, then give one verdict:
   - **Done**: every part of the task has evidence (a ledger row, a file, a command result, or the
     user said so). Change `[ ]` to `[x]` and add a ledger row that names the evidence.
   - **Partly done**: keep it open. Say what is left. If the rest is separate work, split it into
     a new task and tick the finished part.
   - **Looks done, no proof**: check it with a read-only command or file read. If you cannot, keep
     it open and list it in the report as "confirm".
   - **Dropped or deferred by the user**: mark it the way that file already does, with a ledger row.
   - **Open**: no change.
   Rows about a task do not prove that it is done: a runbook that was written is not a test that
   ran. When no open task is left, check the `DoD:` line. Set `Status: done` only if it is met.
4. **Session file.** Fill `Touched`, `Instructions and approvals from chat`, `Stopped at`, `Next`
   and `Open questions` in the session file. Create it with the next free number if none exists.
5. **Roadmap sync.** For each roadmap that has a touched change or a sync gap, apply
   `~/.claude/skills/session-close/roadmap-format.md`. Update the row's Status, Next step and
   Updated date. Update Pending by topic, Recently done and Learnings. If a roadmap still uses an
   old format, follow "Moving an old roadmap" in that file. Show the user the diff before you save,
   because it rewrites a whole file. Never move status text into a roadmap cell.
6. **Verify.** Run the collector again. Each open task with ledger rows must have a step 3 verdict. Every gap from step 1 must be gone or listed in the report.
   Check that every unchecked task of a change in scope shows in its roadmap's Pending by topic.
   Check the changed files for secrets, tokens, personal data and customer data. Run
   `git status --short` in each touched repo and list the uncommitted `.ai-work/` files.
7. **Report**, in the order below. Leave out part 3 unless the user asked for Planner updates.

## Report

### 1. Pending tasks
Start with one line: the tasks ticked in this close (number and short name), or "none". Then list the
tasks to confirm, each with the question for the user.
For each change in scope: one line per open task with task number, the task, and the owner or
what it waits for. Put blocked items first. End with the sync gaps that remain in the scope
folders. Then, for each `LARGE` or `LONG` change in scope, one line with a split proposal (the
outcomes it would become). With `all`, group by root, then project, then change, and add one line
per other active change with its open count and Next step, plus the count of flagged changes.

### 2. Handoff prompt
A fenced block of 900 to 1100 words, written for an agent with no memory of this session. Plain
prose and short lists. It covers only the changes in scope. It must contain:
- the goal of the work and why it matters;
- each `.ai-work/` path to read first, in order (roadmap, latest session file, the `tasks.md` of
  each change in scope);
- the current state: what works, what is proven, what is only claimed;
- what this session did, in a few lines, with links to the ledger rows;
- the next 3 to 5 actions in order, each with its acceptance check;
- open questions and who answers them;
- the rules that apply: dry-run first, no deletes without a gate, secrets never in chat or files,
  no WebFetch (search plus curl), cite sources, mask personal and customer data in output;
- the commands to verify the state before any edit.
Put no secrets, tokens, personal data or customer data in the prompt.

### 3. Planner updates (only when asked)
Build the blocks after step 3, from the `tasks.md` files as they are now. Every task that is `[x]`
there is `[x]` in the checklist. Put `(tick now)` after each one that was ticked since the last
Planner update: the ledger rows and `git log -p` of `tasks.md` show the dates. If the last update
date is not known, mark those ticked in this session. When the 20-item limit cuts the list, keep
the open and the `(tick now)` items and drop the oldest done ones.

One block per Planner task linked to a change in scope whose roadmap row changed in this session
(every roadmap row with `all`). The board is the plan "Tasks". Its buckets are stages, not projects: Backlog, Up next,
In progress, On Hold, Completed. One change can have several linked Planner tasks (milestones).
The links are in the Infrastructure repo's `.ai-work/notes/2026-12-16-planner-roadmap-mapping.md`
until `~/.claude/planner-map.json` exists. Show each block as copy-ready text:

```text
Task: <existing Planner task name> | NEW: [<project>] NN-<change-name>
Links to: [<project>] NN-<change-name>
Bucket: Backlog | In progress | On Hold | Completed
Progress: Not started | In progress | Completed
Checklist (20 items or fewer, open tasks first; keyed task only):
  [ ] 1.3 <task>
  [x] 1.2 <task>
Notes (add at the top, keep the old text):
  YYYY-MM-DD: <what was done and why, 3 lines or fewer>. Next: <next step>. Record: <repo>/.ai-work/changes/NN-<name>/tasks.md
```

The keyed task `[<project>] NN-<change-name>`, and a linked task that the mapping marks "Same
work", follow the change status:

| Status | Bucket | Progress |
|---|---|---|
| proposed, deferred | Backlog (leave it in Up next if the user put it there) | Not started |
| in-progress | In progress | In progress |
| blocked | On Hold | In progress |
| done | Completed | Completed |
| moved | close it; give the new key | Completed |

- A linked milestone task follows its own milestone, not the change: move it to Completed only
  when that milestone is done. Add a Notes line only when the session touched the milestone.
- A change that is not `done` needs one open linked task. If every linked task is Completed, or
  there is none, give a NEW block for the keyed task. Keep the existing name of a "Same work" task.
- A Pending-by-topic row with no change uses the key `[<project>] topic: <Topic>`. Skip rows owned
  by another roadmap.
- Never set or clear labels: they hold the user's priority. Never edit or delete a Planner task
  that has no link.
After the blocks, add a ledger row "Planner blocks given" to each change shown, so the next update
knows its start date. This skill does not write to Planner. The user pastes the updates, or a sync script applies them
when one exists.

## Rules

- Do not end the session with a fact that exists only in chat.
- Do not commit unless the user asks. List what is uncommitted.
- Reread each file you wrote as a reviewer before you report.
- If a step cannot run (no access, no repo), say which and why in the report.
