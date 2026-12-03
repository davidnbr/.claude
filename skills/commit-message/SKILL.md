---
name: commit-message
description: Use when writing a git commit message ("write a commit", "commit message") - writes a Conventional Commits message that states intent and why, in the repo's style. Writes the message only; does not stage, commit or amend.
argument-hint: "[staged diff or description]"
---

# Commit Message

Short and exact. Say why. The diff already says what.

## Before writing
Read `git log --oneline -20` for the repo's style: capitals after the colon, scopes in use, ticket prefixes. Repo style wins over the rules below.

## Subject
- `<type>(<scope>)!: <imperative summary>`. Scope and `!` are optional.
- Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`, `ci`, `style`, `revert`.
- Imperative: "add", "fix", "remove". Not "added" or "adds".
- 50 characters or fewer when possible. 72 is the hard cap.
- No period at the end.

## Body
- Leave it out when the subject says enough.
- Always add one for: breaking changes, security fixes, data migrations, reverts.
- Use it for the non-obvious why, migration notes and linked issues.
- Wrap at 72 characters. Bullets with `-`.
- Issue links at the end: `Closes #42`, `Refs #17`.
- Breaking change: a `BREAKING CHANGE:` footer with the migration path.

## Leave out
- "This commit", "I", "we", "now", "currently".
- File names that the scope already gives.
- Emoji, unless the repo uses them.
- AI attribution, unless the user or repo requires a trailer (for example `Co-Authored-By` or `Assisted-by`). Then add it as a trailer only.

## Examples
```
feat(api): add GET /users/:id/profile

Mobile client needs profile data without the full user payload
to cut LTE bandwidth on cold-launch screens.

Closes #128
```

```
feat(api)!: rename /v1/orders to /v1/checkout

BREAKING CHANGE: clients on /v1/orders must move to /v1/checkout
before 2026-06-01. The old route returns 410 after that date.
```

## Output
The message in one code block, ready to paste. Do not run `git commit`.
