---
name: release
description: Use when the user wants to cut a release (patch, minor, major or an explicit semver) - derives the repo's release rules from its version files and CI, caches them in .ai-work/notes/release-rules.md, runs the checklist, drafts release notes, and asks before every commit, tag and push.
argument-hint: "[patch|minor|major|X.Y.Z] [--refresh]"
disable-model-invocation: true
---

# Release

A repo-aware release helper. It derives every command from the repo. Nothing is hard-coded.

## 1. Load or build the rules
Rules file: `.ai-work/notes/release-rules.md`.
- Missing, or `--refresh`: run step 2 and write it.
- Present: read it. If CI files (`.github/workflows/`, `.gitlab-ci.yml`, `.circleci/`, `Jenkinsfile`, `bitbucket-pipelines.yml`) changed after its `last-analyzed` date, redo the changed sections and report the change.

## 2. Analyze the repo
- **Version sources:** every file that holds the current version (`package.json`, `pyproject.toml`, `Cargo.toml`, `build.gradle`, `VERSION`, chart files), with the field or pattern. Any release tool (`release-it`, `semantic-release`, `changesets`, `goreleaser`, `bump2version`, a `make release` target).
- **Trigger:** tag push (`v*`), manual dispatch, merge to main, release branch, commit pattern.
- **Test gate:** the test command and the CI job that runs it. Note any bypass.
- **Distribution:** npm, PyPI, crates.io, container registry, GitHub Release. Which CI job publishes.
- **Notes:** `CHANGELOG.md` convention (Keep a Changelog, Conventional Commits, generated, none).
- **Gaps:** no release workflow, no tags (`git tag --list`), build output not ignored.

File shape:
```markdown
# Release rules
<!-- last-analyzed: YYYY-MM-DD -->
## Version sources
## Trigger
## Test gate
## Distribution
## Release notes
## CI files
## Gaps
```

## 3. Pick the version
Use the argument if given. Otherwise show the current version and what patch, minor and major give, and ask with `AskUserQuestion`. Check that the result is valid semver.

## 4. Checklist
- All release changes committed and pushed
- CI green on the target branch (`gh run list --branch <branch> --limit 3`)
- Test gate passes locally
- Version bumped in every source file
- Release notes ready

## 5. Release notes
Use the repo's convention. Default:
- Group: Breaking changes (first, each with a migration path), Features, Fixes, Deprecations.
- One sentence per item, with the PR or issue link.
- Leave out changes users never see.
- With Conventional Commits, draft from `git log <prev-tag>..HEAD --no-merges --format=%s` and let the user edit.

## 6. Run it
Ask before each step that changes shared state. Use full sentences for the question.
1. Bump the version in each source file.
2. Run the test gate.
3. Commit: `chore(release): vX.Y.Z`.
4. Annotated tag: `git tag -a vX.Y.Z -m "vX.Y.Z"`.
5. Push the branch, then the tag.
6. If CI publishes on tag, name the workflow that takes over. If not, give the manual publish command.

## 7. Verify
- `gh run list --workflow <release workflow> --limit 3`
- `gh release view vX.Y.Z`
- The registry shows the new version.

A pushed tag is not a release. Only the published artifact, observed, proves it.

## Rules
- Never force-push a tag. Never delete a published tag without explicit approval.
- Never publish with a failing test gate.
- Offer to scaffold a release workflow when none exists. Do not add one unasked.
