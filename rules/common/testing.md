# Testing Rules — Always Follow

---

## Core principle: TDD

Write tests BEFORE implementation for:
- New features with clear acceptance criteria
- Bug fixes (reproduce the bug with a failing test first)
- API endpoints (test the contract)

Write tests AFTER for:
- Exploratory refactors
- Boilerplate / scaffolding

## Coverage target

- Minimum 80% coverage for new code
- 100% for critical paths: auth, payment, data mutations
- Do NOT chase coverage metrics by testing trivial code — test meaningful behavior

## What to test

**Always test:**
- Happy path (expected input → expected output)
- Error cases (invalid input, missing data, API failures)
- Edge cases (empty arrays, zero values, max limits)
- Auth boundary (authenticated vs unauthenticated access)

**Don't bother testing:**
- Third-party library internals
- Trivial getters/setters
- Framework boilerplate

## Test structure

```
describe("[component/function name]", () => {
  describe("[scenario]", () => {
    it("should [expected behavior]", () => {
      // Arrange: set up test data
      // Act: call the thing being tested
      // Assert: verify the result
    })
  })
})
```

## Before committing

```bash
# Run full test suite
npm test  /  pytest  /  go test ./...  /  php artisan test

# All tests must pass
# No new test failures allowed
```

## Test data

- Use factories/fixtures — not production data
- Reset state between tests (no shared mutable state)
- Never hardcode external service URLs in tests — use mocks

## Agent rules

- Gate.sh runs tests automatically — fix failures before shipping
- Never skip tests to meet a deadline — fix the test or fix the code
- If a test is flaky: fix it or delete it — don't leave it failing intermittently
