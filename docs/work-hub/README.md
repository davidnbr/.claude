# Work hub templates

Copy sources for the terminal hub session on the work machine. Nothing here loads on its own: Claude Code reads `CLAUDE.md` files and `rules/`, not these names, and nothing imports `docs/`.

| File | Copy to |
| --- | --- |
| `hub-CLAUDE.md` | `<company>/hub/CLAUDE.md` |
| `hub-settings.json` | `<company>/hub/.claude/settings.json` |
| `hub-loop.md` | `<company>/hub/.claude/loop.md` |
| `hub-agent-checkin.md` | `<company>/hub/.claude/agents/checkin.md` |

Replace `<company>` with the real folder name. The full guide with sources is the "Claude Code terminal hub for work (Enterprise)" doc.
