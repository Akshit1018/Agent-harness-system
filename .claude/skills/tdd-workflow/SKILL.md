---
name: tdd-workflow
description: Full TDD workflow guide. Activate when implementing features, fixing bugs, or when test coverage is low. Detailed Red-Green-Refactor process with stack-specific examples.
---

# TDD Workflow — Complete Guide

## The cycle (non-negotiable order)

```
1. RED    → Write a failing test that defines what "done" means
2. GREEN  → Write minimum code to make it pass (ugly is fine)
3. REFACTOR → Clean up while keeping green
4. REPEAT  → Next behavior
```

Never skip RED. Writing tests after implementation is documentation, not TDD.

## Step 1 — Define behavior as tests

Start with the acceptance criteria, convert each to a test:

```
Acceptance: "User can log in with email + password"
→ test: successful login returns token
→ test: wrong password returns 401
→ test: non-existent email returns 401 (same message — no user enumeration)
→ test: empty email returns 400
→ test: too many attempts returns 429
```

Write ALL of these before implementing ANY of them.

## Step 2 — Run and confirm RED

```bash
npm test -- --testPathPattern="auth"     # Jest
pytest tests/test_auth.py -v             # pytest
go test ./auth/... -run TestLogin -v     # Go
```

**Confirm failure message makes sense.** "Cannot find module" = wrong, fix import first.
"Expected 200, got 404" or "function not defined" = correct RED.

## Step 3 — Minimum implementation

```typescript
// After RED: implement ONLY enough to pass

// ❌ Over-implement
async function login(email: string, password: string): Promise<AuthResult> {
  // Full implementation with caching, analytics, audit log...
}

// ✅ Minimum first
async function login(email: string, password: string): Promise<AuthResult> {
  const user = await db.user.findUnique({ where: { email } })
  if (!user) return { success: false, code: 401 }
  const valid = await bcrypt.compare(password, user.passwordHash)
  if (!valid) return { success: false, code: 401 }
  return { success: true, token: generateToken(user.id) }
}
```

Run tests → GREEN? Move to Refactor.
Still RED? Fix only the failing assertion.

## Step 4 — Refactor with confidence

Tests are your safety net. Refactor freely:

```typescript
// Extract duplicated logic
function invalidLoginResponse(): AuthResult {
  return { success: false, code: 401, message: 'Invalid credentials' }
}

async function login(email: string, password: string): Promise<AuthResult> {
  const user = await db.user.findUnique({ where: { email } })
  if (!user) return invalidLoginResponse()
  
  const valid = await bcrypt.compare(password, user.passwordHash)
  if (!valid) return invalidLoginResponse()
  
  return { success: true, token: generateToken(user.id) }
}
```

Run tests after every refactor change — stay GREEN.

## Stack-specific test runners

**TypeScript/Node:**
```bash
npm test                          # all tests
npm test -- --watch               # watch mode
npm test -- --coverage            # with coverage
npm test -- --testNamePattern="login" # single test
```

**Python:**
```bash
pytest -v                         # verbose
pytest -k "test_login"            # single test
pytest --cov=app --cov-report=term-missing  # coverage
pytest -x                         # stop at first failure
```

**Go:**
```bash
go test ./...                     # all packages
go test -run TestLogin ./auth/    # single test
go test -race ./...               # race detection
go test -cover ./...              # coverage
```

## Mocking external dependencies

Never call real APIs/databases in unit tests:

```typescript
// Jest mock
jest.mock('../db', () => ({
  user: {
    findUnique: jest.fn().mockResolvedValue({ id: '1', email: 'test@example.com', passwordHash: 'hash' })
  }
}))

// Python mock
@pytest.fixture
def mock_db(monkeypatch):
    monkeypatch.setattr("app.db.get_user", lambda email: mock_user)
```

## Coverage targets

| Code area | Minimum coverage |
|-----------|-----------------|
| Business logic | 90% |
| API endpoints | 85% |
| Auth flows | 100% |
| Payment flows | 100% |
| Utilities | 70% |
| Overall new code | 80% |

## Anti-patterns

- **Testing implementation** instead of behavior: test what it does, not how
- **Brittle tests**: testing internal state, not outputs
- **Non-deterministic tests**: using `Date.now()`, `Math.random()` without mocks
- **Slow tests**: real HTTP calls, real DB in unit tests
- **Test interdependence**: shared mutable state between tests
