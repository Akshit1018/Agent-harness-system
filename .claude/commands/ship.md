# /ship — Ship to Production

Run when tasks are complete and ready to push/deploy.

---

## STEP 1 — Quality gate (mandatory)

```bash
bash scripts/gate.sh
```

Gate fails → fix all failures → re-run → only then continue.
Never ship on gate failure.

---

## STEP 2 — Check git state safely

```bash
# Check if git repo exists
git rev-parse --git-dir 2>/dev/null || echo "NOT_A_GIT_REPO"

# Check if any commits exist
git log --oneline -1 2>/dev/null || echo "NO_COMMITS_YET"

# Get changed files (safe — works even with no commits)
git status --short
```

If NOT_A_GIT_REPO:
→ Tell user: "This project has no git repo. Run 'git init' first, then /ship again."
→ Stop here.

If NO_COMMITS_YET:
→ Show `git status --short` output instead of diff
→ Proceed to step 3

If commits exist:
→ Show `git diff --stat HEAD` output
→ Proceed to step 3

---

## STEP 3 — Human approval (TYPE 2 — blocking)

Use AskUserQuestion:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
READY TO SHIP

Changed files:
[list from git status or diff]

Tests: [pass/fail — N passing]
Gate: ✅ passed

Type "ship" to push. Anything else = cancel.
Default: CANCEL
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Human says "ship" / "yes" / "push" → Step 4.
Anything else or no response → do NOT push. Write to STATUS.md blocked.

---

## STEP 4 — Commit (exclude harness internals)

```bash
# .gitignore handles .scout/ and .reports/ already
git add -A
git commit -m "[task name]: [what changed in plain language]"
git push origin HEAD
```

---

## STEP 5 — Update STATUS.md

- Move shipped tasks to ✅ Done
- Mark "✅ Ship approved [timestamp]" in Human Checkpoints
- Update Last Session

---

## STEP 6 — If all tasks complete

All Queue items ✅ → run /audit automatically.
