# /code-review — Invoke Code Review

Run after implementing a feature, before shipping, or when code quality seems off.

---

## Usage

```
/code-review                    ← review all recent changes
/code-review src/auth/          ← review specific directory
/code-review src/api/users.ts   ← review specific file
```

---

## STEP 1 — Identify scope

```bash
# If no specific target given — review recent changes
git diff HEAD --name-only 2>/dev/null || find . -newer CODEBASE_MAP.md -type f -not -path '*/node_modules/*' | head -20
```

---

## STEP 2 — Invoke CODE-REVIEWER agent

Use the `code-reviewer` agent (`.claude/agents/code-reviewer.md`) with this prompt:
```
Review these files/changes: [SCOPE]

Focus on:
- Logic errors and bugs
- Missing error handling
- Security issues (hardcoded secrets, SQL injection, auth gaps)
- Dead code and unused imports
- Functions over 50 lines
- N+1 query patterns

Write findings to .reports/code-review.md
Format: ## Critical / ## Important / ## Minor
End file with DONE on last line.
```

---

## STEP 3 — Wait for completion

```bash
# Poll until done
while ! tail -1 .reports/code-review.md 2>/dev/null | grep -q "^DONE$"; do
  sleep 5
done
```

---

## STEP 4 — Show summary + act on Critical findings

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
CODE REVIEW COMPLETE
Critical: [N] | Important: [N] | Minor: [N]
Verdict: [PASS / WARN / FAIL]
Full report: .reports/code-review.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

If FAIL (Critical issues exist) → fix before proceeding.
If WARN → add Important issues to STATUS.md Queue.
If PASS → continue with next task.
