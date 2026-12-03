---
name: skillify
description: Use when a session solved a repeatable, project-specific workflow that took real effort to find - captures it as a native Claude Code skill (skills/<name>/SKILL.md) with trigger-first description, steps, pitfalls and verification. For building and evaluating a skill from scratch use skill-creator.
argument-hint: "[workflow to capture]"
---

# Skillify

Turn a workflow this session discovered into a skill, so the next session does not rediscover it.

## Gate
Capture it only when all three are true:
- A 5-minute web search would not find it.
- It is specific to this codebase, project or workflow.
- It took real debugging, design or operations effort to find.

Good skills hold decision rules, constraints, pitfalls and verification steps. Generic snippets and library examples belong in docs.

## Steps
1. Name the repeatable task the session did.
2. Extract: inputs, ordered steps, success criteria, pitfalls, verification evidence.
3. Pick the home:
   - Every project: `~/.claude/skills/<name>/SKILL.md`
   - This repo only: `.claude/skills/<name>/SKILL.md`
   - Not a skill (a fact or a rule): use `/remember`
   - Must run every time without fail: a hook, not a skill
4. Check for an existing skill with the same job (`~/.claude/skills/`, `.claude/skills/`) and for a built-in command with the same name (https://code.claude.com/docs/en/commands.md). Extend the existing skill, or pick a name that does not collide.
5. Draft the file. Show it to the user before you write it.
6. List anything still too vague to encode.

## File shape
Frontmatter fields: https://code.claude.com/docs/en/skills.md.

```markdown
---
name: <kebab-case, matches the folder>
description: Use when <trigger>. <what it does, in one sentence>.
argument-hint: "<args>"            # optional
disable-model-invocation: true      # optional: only the user can run it
allowed-tools: Bash(git diff:*)     # optional
---

# <Title>

<one line: the goal>

## Steps
1. ...

## Pitfalls
- ...

## Done means
- <observable check>
```

## Rules
- The description starts with the trigger. Claude picks skills from it.
- Plain Markdown. No XML tags.
- Concrete commands and paths, checked in this session.
- No secrets, tokens or customer data.

## Output
- Skill name and path
- The full draft
- Gate notes and open questions
