# roadmap.md format

One format for every `.ai-work/roadmap.md`. A person must see in one minute what is running, what is
blocked, what comes next and what finished lately. History lives in ledgers, not here.

## Template

```markdown
# Roadmap: <project>
Updated: YYYY-MM-DD | Focus: <one line: what is active now>

## In progress
| # | Change | Status | Goal | Next step | Updated |
|---|---|---|---|---|---|
| 01 | [add-backup-alerts](changes/01-add-backup-alerts/tasks.md) | in-progress | Email alert when a nightly backup fails | Task 1.3: test the alert on one VM (owner) | 2026-12-16 |
| 02 | [plan-dns-move](changes/02-plan-dns-move/tasks.md) | blocked | Move internal DNS zones to Azure Private DNS | Waits for the network team decision on forwarders | 2026-12-10 |

## Backlog
| # | Change | Status | Goal | Next step | Updated |
|---|---|---|---|---|---|
| 04 | [test-restore-drill](changes/04-test-restore-drill/tasks.md) | proposed | Restore one VM from backup and time it | Waits for change 01 | 2026-12-12 |

## Pending by topic
| Topic | Open items | Where |
|---|---|---|
| Backup alerts | Tasks 1.3 to 1.5 | [change 01](changes/01-add-backup-alerts/tasks.md) |
| FortiClient macOS | Test version 8.0.1 on one Mac | [session 04](sessions/04-diagnose-forticlient-macos.md) |

## Recently done
| Date | Item | Result | Where |
|---|---|---|---|
| 2026-12-15 | Change 03 archived | Tree for every stack in place | [ledger](changes/archive/2026-12-15-03-add-tree/tasks.md) |

## Closed changes
| # | Change | Status | Goal | Next step | Updated |
|---|---|---|---|---|---|
| 03 | [add-tree](changes/archive/2026-12-15-03-add-tree/tasks.md) | done | Tree for every stack | none | 2026-12-15 |

## Learnings
- <one line, a rule the next session must know> ([finding](notes/findings.md))

## Explorations
- [YYYY-MM-DD-<topic>](explorations/YYYY-MM-DD-<topic>.md)
```

## Rules

- Keep the order of the sections. The SessionStart hook prints the tables of In progress,
  Backlog and Pending by topic, 50 lines at most.
- **In progress, Backlog, Closed changes**: one row per change, in one of the three tables, so every
  number stays visible. The status picks the table. Move the row when the status changes.
  - In progress: `in-progress` and `blocked`.
  - Backlog: `proposed` and `deferred`, the next one to start first. Work that will not start in the
    next weeks goes here. A started change that is parked gets `deferred` and moves here.
  - Closed changes: `done` and `moved`.
  - Leave out a table that has no rows.
  - `Change` is the folder name without the number, linked to its `tasks.md`.
  - `Status` is one of `proposed`, `in-progress`, `blocked`, `deferred`, `done`, `moved`.
  - `Goal` is one line of 20 words or fewer. Write it when the change is created. Change it only
    when the scope changes, and record why in the ledger.
  - `Next step` is one action and who does it. For `blocked`, name what it waits for. For `done`,
    write `none`. For `moved`, give the new location.
  - `Updated` is the date of the last ledger row of the change.
- **Pending by topic**: one row per topic with open work. A topic is a change, a session with open
  Next or Open questions, or an OPEN finding. `Open items` is 25 words or fewer. Give task
  numbers or a short list, not the story. Remove the row when its last item closes.
- A topic owned by another roadmap gets one pointer row: `Owned by another roadmap` and the path.
  Never copy its story. Its Planner task belongs to the owner project.
- **Recently done**: one row per finished task group, archive or closed topic in the last 30
  days. Delete rows older than 30 days. The ledger keeps the full record.
- **Learnings**: 7 bullets or fewer, each a rule or fact that changes how the next session works.
  Link the note that holds the evidence. Drop a bullet when it moves into a CLAUDE.md file.
- **Explorations**: one link per exploration file, oldest first. Optional.
- `Status:` in each `tasks.md` is one word from the Status list. Put the reason in the ledger. The
  collector prints `BAD STATUS` for anything else.
- Never put any of these in a roadmap cell: dates of past steps, server lists, command output,
  evidence, "Update YYYY-MM-DD" add-ons, secrets, personal data or customer data. Those go in the
  ledger, a note or an exploration.
- A cell that needs more than its limit is a sign that the change is too big. Propose a split
  (see "Change size").
- Planner key: each change row maps to the Planner task `[<project>] NN-<change-name>`. Each
  Pending-by-topic row with no change maps to `[<project>] topic: <Topic>`. Keep these names stable.
  Existing milestone tasks can link to the same change; buckets and links: SKILL.md "Planner updates".

## Change size

A change is a story, a roadmap topic is the epic, and a task is one work item.

- **Change**: one outcome a person can check, with a `DoD:` line under `Spec:` in `tasks.md`.
  Size it to finish in 2 weeks or less, with 8 open tasks or fewer.
- **Task**: one session or less, with one check that proves it is done.
- **Split** bigger work into several changes under one Pending-by-topic row. Split by outcome
  (each change gives a result on its own), not by layer or by tool.
- The collector prints `LARGE` (more than 8 open tasks) and `LONG` (`in-progress` or `blocked`,
  more than 30 days since the first ledger row). These are size flags, not sync gaps.
- Never split an existing change without the user's go. Propose the split, then record the
  decision in the ledger. Add a `DoD:` line when a session next works on a change without one.
- Sources: Scrum Guide 2020 (an item is ready when it can be Done within one Sprint; a Sprint is
  one month or less; work items of one day or less), Atlassian (stories fit a 1 to 2 week
  sprint), INVEST "Small". The limit of 8 tasks is a local judgment.

## Moving an old roadmap to this format

1. Copy each change row into the table for its status. Cut the Goal to its first sentence.
2. Move the status story from the Goal cell into a new ledger row of that change, dated today,
   with the action "roadmap cleanup: status text moved from roadmap".
3. Fill `Next step` from the first unchecked task in `tasks.md`.
4. Rebuild Pending by topic from the collector output (`collect-pending.sh`).
5. Show the old and new roadmap side by side to the user before you save.
