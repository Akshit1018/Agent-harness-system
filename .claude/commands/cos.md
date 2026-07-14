# /cos — Chief of Staff: Project Health Check

Run when project feels stuck, priorities are unclear, or you want a full project assessment with agent recommendations.

---

## Usage

```
/cos           ← full project health check + recommendations
/cos reorder   ← just reorder the task queue
/cos stuck     ← analyze what's blocking progress
```

---

## Spawn CHIEF-OF-STAFF (model: opus)

```
Spawn CHIEF-OF-STAFF agent:
"Full project assessment.

Read in order:
1. STATUS.md — current state
2. DECISIONS.md — what was decided and why
3. CODEBASE_MAP.md — what exists
4. .reports/ folder — any audit results
5. .claude/memory/ — last 3 session files

Deliver:
- Project health score (🟢/🟡/🔴)
- Current blockers with impact
- Recommended next 3 actions with specific agent to spawn for each
- Queue reorder recommendation if priorities have shifted
- Risk watch items

[If 'reorder' flag: focus on queue priorities only]
[If 'stuck' flag: focus on blockers and how to unblock]"
```

---

## Output summary

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
CHIEF OF STAFF REPORT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Health: [🟢 Good / 🟡 Attention / 🔴 Critical]
Blockers: [N]
Recommended next action: [specific action]
Full report: see above
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Act on recommendations: update STATUS.md queue, spawn recommended agents.
