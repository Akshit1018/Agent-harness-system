# /tdd — Test-Driven Development Mode

Invoke when implementing any new feature. Enforces Red → Green → Refactor cycle.

---

## Usage

```
/tdd "implement getUserById function"
/tdd "add email validation to signup"
/tdd "fix the race condition in queue processor"
```

---

## STEP 1 — Invoke TDD-GUIDE agent

Use the `tdd-guide` agent (`.claude/agents/tdd-guide.md`) with this prompt:
```
TDD implementation: [USER'S REQUEST]

Strict TDD process:
1. Write FAILING tests first — cover happy path, error cases, edge cases
2. Run tests — confirm they are RED
3. Write MINIMUM code to make tests GREEN
4. Run tests — confirm they pass
5. Refactor if needed — keep tests green

Coverage target: 80%+ for new code, 100% for auth/payment paths
Report: test count, pass rate, coverage %
```

---

## STEP 2 — Gate check after TDD cycle

```bash
bash scripts/gate.sh
```

Gate must pass before moving to next task.

---

## STEP 3 — Update STATUS.md

Mark TDD cycle complete. Log test coverage achieved.

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TDD COMPLETE: [feature]
Tests: [N] written | [N/N] passing
Coverage: [X%]
Gate: ✅
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
