# Hub check-in

Run this on every scheduled fire. It reads; the only files it writes are in this hub's .ai-work/.

1. Sessions: run `claude agents --json --all`. List every session, background and interactive, stopped and done ones too: id, name, cwd, state, status, waitingFor, sessionId.
2. Records: find every .ai-work folder, nested ones included:
   find /c/Users/User/<company> /c/Users/User/OneDrive/Documents/Infrastructure -type d -name .ai-work -not -path '*/.claude/worktrees/*' 2>/dev/null
   For each one, read roadmap.md (In progress, Backlog, Pending by topic) and the newest sessions/NN-*.md (Stopped at, Next, Open questions).
3. Match: tie each session to its place and change by cwd. Note a session with no record, and a record whose Next step has no session.
4. Handoffs: for each worker that finished since the last check-in, check that its handoff is saved (CLAUDE.md, Handoffs). If not, ask it with SendMessage.
5. Update this hub's .ai-work/roadmap.md: one row per task with session, place, change, status and next step.
6. Tell me only what changed or needs me, 8 lines at most:
   - needs me: blocked workers and why, questions, approvals;
   - finished or failed since the last check-in;
   - suggested next tasks: the top 3 from Next and Pending by topic, each with its place;
   - suggested reminders: dates and follow-ups found in the records.
   If nothing changed, write one line: "No change since <time>."
7. A check-in starts, steers and stops no worker, creates no reminder and edits no file outside this hub's .ai-work/. It suggests; I decide.
