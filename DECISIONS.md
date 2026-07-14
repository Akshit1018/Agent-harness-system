# ARCHITECTURE DECISION RECORDS (ADR)

Each decision gets its own entry. Read only when context needed.
Not loaded on boot.

---

## ADR Template

```
## ADR-[N]: [Title]
Date: [YYYY-MM-DD]
Status: [Proposed / Accepted / Deprecated / Superseded]

### Context
[What situation forced this decision? What problem were we solving?]

### Decision
[What did we decide to do?]

### Alternatives Considered
- [Option A] — rejected because [reason]
- [Option B] — rejected because [reason]

### Consequences
[What tradeoffs did we accept? What becomes easier? What becomes harder?]
```

---

## Example

```
## ADR-1: Use PostgreSQL over MongoDB
Date: 2026-03-09
Status: Accepted

### Context
Need persistent storage for leads and transactions. 
Data has clear relationships — leads → contacts → deals.

### Decision
PostgreSQL via Prisma ORM.

### Alternatives Considered
- MongoDB — rejected because relational data fits SQL better
- MySQL — rejected because Postgres has better JSON support for metadata

### Consequences
+ Strong consistency, foreign key constraints
+ Prisma migrations are clean
- Slightly more setup than Mongo for dev environment
```

---

[No decisions yet — project not started]
