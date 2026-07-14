# /e2e — Run End-to-End Tests

Tests critical user flows in a real browser. Run before any major ship.

---

## Usage

```
/e2e                    ← run all e2e tests
/e2e auth               ← run auth flow tests only
/e2e --write checkout   ← write missing e2e tests for checkout flow
```

---

## STEP 1 — Check Playwright setup

```bash
npx playwright --version 2>/dev/null || echo "PLAYWRIGHT_NOT_INSTALLED"
ls tests/e2e/ 2>/dev/null || echo "NO_E2E_TESTS"
```

If not installed → install first:
```bash
npm install -D @playwright/test && npx playwright install chromium
```

---

## STEP 2 — If `--write` flag: invoke E2E-RUNNER to write tests first

Use the `e2e-runner` agent (`.claude/agents/e2e-runner.md`) with this prompt:
```
Write e2e tests for: [FLOW]
Use Playwright. Test real user behavior.
Use data-testid attributes for selectors.
Cover: happy path, error states, edge cases.
Save to tests/e2e/[flow].spec.ts
```

---

## STEP 3 — Run tests

```bash
# Headless (CI mode)
npx playwright test ${SPECIFIC_FILE} --reporter=list 2>&1

# If specific flow given
npx playwright test tests/e2e/${FLOW}.spec.ts --reporter=list 2>&1
```

---

## STEP 4 — Show results

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
E2E RESULTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Passed: [N]
Failed: [N]
Skipped: [N]

Failures:
[list any failures with file:test name]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

If failures → add to STATUS.md Queue. Fix before shipping.
