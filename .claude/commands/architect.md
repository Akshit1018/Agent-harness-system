# /architect — System Design & ADR Creation

Run before starting a major feature, choosing between architectural approaches, or when structure needs to change.

---

## Usage

```
/architect "Design the database schema for multi-tenant SaaS"
/architect "Choose between microservices vs monolith for this scale"
/architect "Design the authentication system"
```

---

## Spawn ARCHITECT (model: opus)

```
Spawn ARCHITECT agent:
"Design this system: [USER'S REQUEST]

Context:
- Read DECISIONS.md for prior architectural choices (don't repeat or contradict)
- Read CODEBASE_MAP.md for current structure
- Read STATUS.md for project goals and constraints

Deliverable:
1. Evaluate 2-3 viable approaches with tradeoffs
2. Recommend the simplest approach that meets requirements
3. Write an ADR to DECISIONS.md (append a new ## ADR-N entry)
4. Include implementation notes for whoever builds it"
```

---

## After ARCHITECT completes

Show ADR summary:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ARCHITECTURE DECISION RECORDED
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ADR: [number and title]
Decision: [one line]
Key tradeoff: [what was accepted]
Full ADR in DECISIONS.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Proceeding in 30s. Type 'stop' to revise.
```

Update STATUS.md if this decision changes any planned tasks.
