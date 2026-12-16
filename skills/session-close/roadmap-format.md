# roadmap.md format

One format for every `.ai-work/roadmap.md`. A person must see in one minute what is running, what is
blocked, what comes next and what finished lately. History lives in ledgers, not here.

## Template

```markdown
# Roadmap: <project>
Updated: YYYY-MM-DD | Focus: <one line: what is active now>

## Changes
| # | Change | Status | Goal | Next step | Updated |
|---|---|---|---|---|---|
| 01 | [add-backup-alerts](changes/01-add-backup-alerts/tasks.md) | in-progress | Email alert when a nightly backup fails | Task 1.3: test the alert on one VM (owner) | 2026-12-16 |
| 02 | [plan-dns-move](changes/02-plan-dns-move/tasks.md) | blocked | Move internal DNS zones to Azure Private DNS | Waits for the network team decision on forwarders | 2026-12-10 |

## Pending by topic
| Topic | Open items | Where |
|---|---|---|
| Backup alerts | Tasks 1.3 to 1.5 | [change 01](changes/01-add-backup-alerts/tasks.md) |
| FortiClient macOS | Test version 8.0.1 on one Mac | [session 04](sessions/04-diagnose-forticlient-macos.md) |

## Recently done
| Date | Item | Result | Where |
|---|---|---|---|
| 2026-12-15 | Change 03 archived | Tree for every stack in place | [ledger](changes/archive/2026-12-15-03-add-tree/tasks.md) |

## Learnings
- <one line, a rule the next session must know> ([finding](notes/findings.md))
```

## Rules

- Keep the order of the sections. The SessionStart hook prints only the first 40 lines that start
  with `|`, so the Changes table comes first.
- **Changes**: one row per change, including `done` and `moved` rows, so the numbers stay visible.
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
- **Recently done**: one row per finished task group, archive or closed topic in the last 30
  days. Delete rows older than 30 days. The ledger keeps the full record.
- **Learnings**: 7 bullets or fewer, each a rule or fact that changes how the next session works.
  Link the note that holds the evidence. Drop a bullet when it moves into a CLAUDE.md file.
- Never put any of these in a roadmap cell: dates of past steps, server lists, command output,
  evidence, "Update YYYY-MM-DD" add-ons, secrets, personal data or customer data. Those go in the
  ledger, a note or an exploration.
- A cell that needs more than its limit is a sign that the change is too big. Propose a split.
- Planner key: each Changes row maps to the Planner task `[<project>] NN-<change-name>`. Each
  Pending-by-topic row with no change maps to `[<project>] topic: <Topic>`. Keep these names stable.

## Moving an old roadmap to this format

1. Copy each change row. Cut the Goal to its first sentence.
2. Move the status story from the Goal cell into a new ledger row of that change, dated today,
   with the action "roadmap cleanup: status text moved from roadmap".
3. Fill `Next step` from the first unchecked task in `tasks.md`.
4. Rebuild Pending by topic from the collector output (`collect-pending.sh`).
5. Show the old and new roadmap side by side to the user before you save.
