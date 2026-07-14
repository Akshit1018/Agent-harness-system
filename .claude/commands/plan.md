# /plan — Create Implementation Plan

Run BEFORE writing any code for a new feature or significant change.

---

## Usage

```
/plan "Add user authentication with email + password"
/plan "Refactor the payment module to support multiple providers"  
/plan "Fix the N+1 query in the dashboard endpoint"
```

---

## What happens

Spawns the `planner` agent (defined in `.claude/agents/planner.md`, uses opus) to:

1. Read CODEBASE_MAP.md — understand current structure
2. Research best approach for this feature in this stack
3. Create step-by-step implementation plan with acceptance criteria
4. Write plan to STATUS.md under `## Plan: [Feature]`
5. Estimate time for each step

---

## STEP 1 — Invoke PLANNER agent

Use the planner agent with this prompt:
```
Plan this feature: [USER'S REQUEST]

Context:
- Read CODEBASE_MAP.md first to understand structure
- Read STATUS.md for current project state
- Read DECISIONS.md for prior architectural choices

Deliverable: Write full implementation plan to STATUS.md under 
'## Plan: [feature name]' section with steps, acceptance criteria, 
time estimates, and edge cases.
```

---

## STEP 2 — Review plan with human (TYPE 1 — non-blocking)

After PLANNER completes:

Show plan summary:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PLAN READY: [Feature Name]
Steps: N | Est: ~X hours
Complexity: [Low/Medium/High]

Key steps:
1. [step summary]
2. [step summary]
3. [step summary]

Full plan in STATUS.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Proceeding in 30s — type 'stop' to modify.
```

---

## STEP 3 — Add to STATUS.md Queue

Convert plan steps into Queue items.
Spawn scouts for first 2 tasks.
Begin implementation.
