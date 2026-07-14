# Code Review Checklist — Senior Engineer Standards
## Load when: /code-review command, reviewing PRs, pre-ship quality check

---

## The 60-Second Scan (do this first)

Before reading code line by line:
1. What is this change trying to do? (read commit message, PR description)
2. Does the diff make sense for that goal?
3. Is there too much changed at once? (should it be split?)
4. Are there tests?

If you can't answer #1 clearly → ask before reviewing.

---

## Logic & Correctness

```
□ Does it do what it claims?
□ Edge cases handled: null, empty, zero, negative, max values
□ Off-by-one errors in loops and array access
□ Race conditions in async code
□ Integer overflow for numeric operations
□ Division by zero
□ Floating point comparison (never: a === 0.1, use: Math.abs(a - 0.1) < 0.001)
```

## Error Handling

```
□ All errors are caught or propagated (no silent failures)
□ Error messages are useful (what happened, not just "error")
□ Failures fail loudly in dev, gracefully in prod
□ External API failures handled (timeouts, retries, fallbacks)
□ No empty catch blocks: catch(e) {}
```

## Security

```
□ User input validated and sanitized
□ No sensitive data in logs (passwords, tokens, PII)
□ No hardcoded secrets
□ Authorization checked (not just authentication)
□ SQL queries parameterized
□ HTML output escaped
```

## Performance

```
□ No N+1 queries (check loops that make DB calls)
□ Pagination on queries that could return many rows
□ No blocking operations in async context
□ Expensive operations cached where appropriate
□ No memory leaks (event listeners removed, subscriptions cleaned up)
```

## Code Quality

```
□ Functions under 50 lines (if longer: can it be split?)
□ Names are descriptive (no: x, temp, data, stuff, helper)
□ No commented-out code (use git history instead)
□ No console.log / debug prints left in
□ No dead code (unused functions, imports, variables)
□ Complex logic has a comment explaining WHY (not what)
□ Magic numbers have named constants
```

## Tests

```
□ Happy path covered
□ Error cases covered
□ Edge cases covered (null, empty, boundary values)
□ Tests are readable (test name describes what it verifies)
□ No tests that test implementation (only test behavior)
□ Tests pass in isolation (no shared state between tests)
```

## Maintainability

```
□ Would a new team member understand this in 6 months?
□ Is there duplication that should be extracted?
□ Does it follow existing patterns in the codebase?
□ Are dependencies necessary? (no leftover imports)
□ Breaking changes documented?
```

---

## Review Output Format

```
## Code Review — [file or PR]

### ✅ Good
- [what's done well — always mention at least one thing]

### 🔴 Critical (must fix)
- [line/function]: [what's wrong and why it matters]
  Suggested fix: [specific suggestion]

### 🟡 Important (should fix)
- [line/function]: [issue]
  Suggestion: [...]

### 🟢 Minor (nice to have)
- [small improvements, style, naming]

### Summary
[Overall assessment — 1-2 sentences]
Approve / Request Changes / Needs Discussion
```
