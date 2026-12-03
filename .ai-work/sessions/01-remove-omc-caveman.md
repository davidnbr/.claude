# 01-remove-omc-caveman (2026-12-02)

## Goal
Cut the oh-my-claudecode and caveman plugins (OMC ships OpenClaw code). Keep their skills, agents, HUD and notifications as our own plain config. Add a hard rule against framework plugins. Read nothing sensitive in `~/.claude`.

## Touched
- explorations/2026-12-02-omc-caveman-plugin-audit.md: created
- changes/archive/2026-12-02-01-remove-omc-caveman-plugins/: spec; all tasks done (ledger rows 1.1 to 4.7 of 2026-12-02)
- changes/archive/2026-12-02-01-remove-omc-caveman-plugins/managed-settings.json: created (content for task 1.3), ui-ux-pro-max source added in row 4.6
- notes/2026-12-02-plugin-removal-sources.md: created

## Instructions and approvals from chat
- Never read sensitive files in `~/.claude` (credentials, `.mcp.json`, history, transcripts, projects, shell snapshots, env values). Read `settings.json` only through key filters.
- Allowlist hard rule; port every prompt-only skill; HUD and notifications as our own; dedupe by best Claude Code patterns. Recorded in the tasks.md ledger.
- No subagents: every check, pass and review runs in the main session.
- No commit until the user asks.
- 3.4 deletions approved; graphify removed; claude-mem removed with auto memory on and a resume hook, after a full coverage check (ledger rows 3.4, 3.1, 3.6).
- Drop reporag; deterministic scripts over skill shell blocks; keep `sync-mcps.sh` and `statusline-command.ps1` (ledger row 4.2).
- Desktop-only notifications; thedotmack dropped (row 4.3). `~/.claude-mem` archived, not migrated (row 4.5).
- ui-ux-pro-max kept for `automation_kommo_v2` only, local scope, allowlisted machine-wide (row 4.6).
- Commit asked; the setup goes to a company-managed Windows PC (rows 4.13, 4.14).
- Third-party notice and license files: user deletes them, no references kept; no attribution footers or rules of any kind (rows 4.14 to 4.16).

## Stopped at
Windows prep done (guard covers PowerShell, `docs/plugin-policy.md`). The user got five `git add` and `git commit` blocks to run. The sandbox blocks `.git` writes.

## Next
1. Check `git log --oneline -6` shows the five commits and `git status --short` is empty.
2. On the Windows PC: follow `docs/plugin-policy.md`, "Set up on Windows".
3. Optional, later: in `automation_kommo_v2`, `/plugin` Installed tab shows ui-ux-pro-max on; off in other repos.

## Open questions
- None.
