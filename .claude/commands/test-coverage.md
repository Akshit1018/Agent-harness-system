# /test-coverage — Check Test Coverage

Verify 80%+ coverage on new code. Find untested critical paths.

---

## STEP 1 — Run coverage

```bash
# Node/TypeScript
npm test -- --coverage 2>&1 | tail -30

# Python
pytest --cov=. --cov-report=term-missing 2>&1 | tail -30

# Go
go test -coverprofile=coverage.out ./... && go tool cover -func=coverage.out | tail -20

# Ruby
bundle exec rspec --format progress 2>&1 | tail -10
```

---

## STEP 2 — Parse results

Look for:
- Overall coverage % (target: 80%+)
- Files with 0% coverage (never tested)
- Critical paths with low coverage: auth/, payment/, api/

---

## STEP 3 — Report and act

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
COVERAGE REPORT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Overall: [X%] (target: 80%)
Status: [✅ ABOVE TARGET / ⚠ BELOW TARGET]

Untested files:
[list files with 0%]

Critical paths coverage:
[auth/*] → [X%]
[payment/*] → [X%]

Lowest coverage:
[file] → [X%]
[file] → [X%]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

If below 80% → add missing tests to STATUS.md Queue.
If auth/payment below 100% → add as high priority.
