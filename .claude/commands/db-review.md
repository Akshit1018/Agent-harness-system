# /db-review — Database Schema & Migration Review

Run when adding migrations, designing new tables, or writing complex queries.

---

## Usage

```
/db-review                        ← review all recent DB changes
/db-review migrations/            ← review specific migration folder
/db-review src/db/schema.ts       ← review specific schema file
```

---

## Spawn DATABASE-REVIEWER

```
Spawn DATABASE-REVIEWER agent:
"Review database changes: [SCOPE or 'all recent changes']

Check:
- Schema: foreign keys, indexes, nullable intent, field lengths
- Migrations: reversible? lock risk? data migration safety?
- Queries: N+1 patterns, missing pagination, raw SQL safety
- Index gaps: columns used in WHERE/ORDER BY without indexes

Write findings to .reports/db-review.md
Format: ## Critical / ## Important / ## Minor
End file with DONE"
```

---

## Wait and show results

```bash
while ! tail -1 .reports/db-review.md 2>/dev/null | grep -q "^DONE$"; do
  sleep 5
done
```

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DB REVIEW COMPLETE
Critical: [N] | Important: [N] | Minor: [N]
Full report: .reports/db-review.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Critical findings (unsafe migrations, N+1 on large tables) → fix before proceeding.
