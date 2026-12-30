# Hub check-in

Run this on every scheduled fire. It reads; the only files it writes are in this hub's .ai-work/.
It keeps two files: .ai-work/notes/ai-work-index.txt (one .ai-work path per line) and .ai-work/notes/last-checkin (empty; its time marks the last check-in).

1. Sessions: run `claude agents --json --all`. Compare with roadmap.md: new sessions, changed state, ended ones. For a changed worker in a worktree, `git -C "<cwd>" worktree list` gives the path of its own .ai-work.
2. Changed records only. List the record files changed since the last check-in:
   while IFS= read -r d; do find "$d" \( -name roadmap.md -o -name tasks.md -o -path '*/sessions/*.md' \) -newer .ai-work/notes/last-checkin 2>/dev/null; done < .ai-work/notes/ai-work-index.txt
   Read only those files, plus the records of the places whose sessions changed in step 1.
3. Full scan, only for the morning brief, when the index or last-checkin is missing, or when I say "rescan". Rebuild the index:
   find /c/Users/User/<company> /c/Users/User/OneDrive/Documents/Infrastructure -type d -name .ai-work -not -path '*/.claude/worktrees/*' 2>/dev/null | sort > .ai-work/notes/ai-work-index.txt
   Then read every roadmap.md and the newest sessions/NN-*.md once. Tell me which .ai-work paths are new or gone.
4. Handoffs: for each worker that finished since the last check-in, check that its handoff is saved (CLAUDE.md, Handoffs). If not, ask it with SendMessage.
5. Update this hub's index (.ai-work/roadmap.md): one row per task with session, place, a link to that place's record, status and next step. Work records go in each place's .ai-work (CLAUDE.md, Tracking), not here.
6. Tell me only what changed or needs me:
   - needs me: blocked workers and why, questions, approvals;
   - finished or failed since the last check-in;
   - suggestions, ranked by the rules in CLAUDE.md, Suggestions.
   If nothing changed and nothing is worth suggesting, write one line: "No change since <time>."
7. Last step: `touch .ai-work/notes/last-checkin`.
8. A check-in starts, steers and stops no worker, creates no reminder and edits no file outside this hub's .ai-work/. It suggests; I decide.
