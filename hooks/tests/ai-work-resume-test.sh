#!/usr/bin/env bash
# out and rc are read inside the eval strings passed to ok().
# shellcheck disable=SC2034
# Run: bash hooks/tests/ai-work-resume-test.sh   (exit 1 on any failure)
H="$(cd "$(dirname "$0")/.." && pwd)/ai-work-resume.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/resume-test.XXXXXX")
trap 'rm -rf "$T"' EXIT
fail=0
run() { printf '%s' "$1" | bash "$H"; }
ok() { if eval "$2"; then echo "OK   $1"; else echo "FAIL $1"; fail=1; fi; }

git init -q "$T/plain"
git init -q "$T/repo"
git -C "$T/repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
mkdir -p "$T/repo/.ai-work/sessions"
printf '# Roadmap\n\n| # | Change |\n|---|---|\n| 01 | add-x |\n' >"$T/repo/.ai-work/roadmap.md"
printf '# 01-old\n\n## Goal\nold goal\n\n## Next\n1. OLD-NEXT\n' >"$T/repo/.ai-work/sessions/01-old.md"
printf '# 02-new\n\n## Goal\nnew goal\n\n## Stopped at\nNEW-STOP\n\n## Next\n1. NEW-NEXT\n\n## Open questions\n- NEW-Q\n' >"$T/repo/.ai-work/sessions/02-new.md"
git -C "$T/repo" worktree add -q "$T/wt" -b wt 2>/dev/null

out=$(run "{\"cwd\":\"$T/repo\"}"); rc=$?
ok "repo: exit 0" '[ $rc -eq 0 ]'
ok "repo: roadmap row" 'grep -q "| 01 | add-x |" <<<"$out"'
ok "repo: latest session named" 'grep -q "Latest session: sessions/02-new.md" <<<"$out"'
ok "repo: open sections shown" 'grep -q NEW-STOP <<<"$out" && grep -q NEW-NEXT <<<"$out" && grep -q NEW-Q <<<"$out"'
ok "repo: goal section hidden" '! grep -q "new goal" <<<"$out"'
ok "repo: older session hidden" '! grep -q OLD-NEXT <<<"$out"'
out=$(run "{\"cwd\":\"$T/repo/.ai-work\"}")
ok "subdirectory resolves to repo root" 'grep -q NEW-NEXT <<<"$out"'
out=$(run "{\"cwd\":\"$T/wt\"}")
ok "linked worktree reads main checkout" 'grep -q NEW-NEXT <<<"$out"'
out=$(run "{\"cwd\":\"$T/plain\"}"); rc=$?
ok "repo without .ai-work: silent" '[ $rc -eq 0 ] && [ -z "$out" ]'
out=$(run "{\"cwd\":\"$T\"}"); rc=$?
ok "not a repo: silent" '[ $rc -eq 0 ] && [ -z "$out" ]'
out=$(run 'not json'); rc=$?
ok "invalid json: silent" '[ $rc -eq 0 ] && [ -z "$out" ]'
out=$(run "{\"cwd\":\"$T/missing\"}"); rc=$?
ok "missing cwd: silent" '[ $rc -eq 0 ] && [ -z "$out" ]'
exit $fail
