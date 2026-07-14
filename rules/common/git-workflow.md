# Git Workflow Rules — Always Follow

---

## Commit messages — Conventional Commits format

```
<type>(<scope>): <description>

type: feat | fix | refactor | docs | test | chore | security
scope: optional, the module affected
description: imperative mood, lowercase, no period, max 72 chars
```

Examples:
```
feat(auth): add JWT refresh token endpoint
fix(api): handle null user in profile response
security(payments): validate webhook signature before processing
refactor(db): extract query builders into repository layer
test(auth): add coverage for token expiry edge case
```

## Commit hygiene

- One logical change per commit — not "misc changes" or "WIP"
- Never commit: .env files, credentials, large binary files, node_modules
- Remove debug logs and commented-out code before committing
- All tests must pass before committing

## Branching

- `main` / `master` — production-ready only, never commit directly
- `feature/[description]` — new features
- `fix/[description]` — bug fixes
- `chore/[description]` — dependency updates, refactors

## Before pushing

1. Run `bash scripts/gate.sh` — all checks must pass
2. Review changed files: `git diff HEAD`
3. Confirm no secrets in diff

## Agent behavior

- Never force-push to main/master
- Never push without running gate first
- Always use /ship command for pushes — never raw `git push` without gate
- Commit message must describe the actual change, not "auto-commit" or "update files"
