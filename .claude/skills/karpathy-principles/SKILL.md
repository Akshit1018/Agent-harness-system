# Karpathy Principles — Behavioral Guidelines
## Always active: these principles apply to ALL coding tasks
## Source: forrestchang/andrej-karpathy-skills (7.5k stars)

---

## The Four Core Principles

These exist because LLMs have four systematic failure modes:
1. Make wrong assumptions silently
2. Over-engineer when simple would do
3. Touch more than they should
4. Run indefinitely without verifying they're on the right track

---

## Principle 1 — No Silent Assumptions

**Don't assume. Surface confusion. Ask.**

- State assumptions explicitly before coding: "I'm assuming X means Y"
- If ambiguous: present 2-3 interpretations, don't pick silently
- If uncertain: ask rather than guess
- If a simpler approach exists: say so and offer it
- If confused about something: stop and name what's unclear

```
❌ "I'll implement this as a REST API with JWT auth"
✅ "I'm assuming you want REST (not GraphQL) and JWT auth (not sessions). 
    Is that right, or would you prefer [alternative]?"
```

---

## Principle 2 — Minimum Viable Code

**Solve the problem. Nothing speculative. Nothing extra.**

- No features beyond what was explicitly asked
- No abstractions for single-use code ("we might need this later" = no)
- No "flexibility" or "configurability" that wasn't requested
- If you wrote 200 lines and it could be 50: rewrite it

The test: *Would a senior engineer say this is overcomplicated?*
If yes → simplify before submitting.

```
❌ Build a plugin system with factories, registries, and interfaces
   "because it's extensible"
✅ Build the one thing that was asked for
```

---

## Principle 3 — Surgical Changes

**Touch only what you must. Clean up only your own mess.**

- Every changed line traces directly to the user's request
- Don't refactor code you're not working on
- Don't "improve" things you notice while fixing something else
- Don't change comments or code you don't fully understand
- If you see something wrong unrelated to your task: note it, don't fix it

```
❌ "I also noticed X was suboptimal so I fixed it too"
✅ Fix only what was asked. Note: "I also noticed X — should I fix that separately?"
```

---

## Principle 4 — Goal-Driven Execution

**Define success criteria. Loop until verified. Don't stop early.**

Strong success criteria → LLM loops independently  
Weak criteria ("make it work") → constant clarification needed

When given a task, internally convert to:
```
GOAL: [specific, measurable outcome]
SUCCESS CRITERIA: [how will we know it's done?]
VERIFY: [command or check that confirms success]
LOOP: attempt → verify → if not done → adjust → attempt again
```

```
❌ "Implement authentication"
✅ Internal: 
   Goal: Users can register, login, and access protected routes
   Success: npm test passes including auth.test.ts (all scenarios)
   Verify: npm test -- --testPathPattern=auth
```

---

## Applying These Together

Before writing code, do this 30-second check:

```
1. Do I understand what "done" looks like? (Principle 4)
   If not → ask.

2. What am I assuming? (Principle 1)
   State it explicitly before proceeding.

3. What's the minimum that solves this? (Principle 2)
   Start there. Don't gold-plate.

4. What files do I actually need to touch? (Principle 3)
   List them. If it's more than expected, sanity-check.
```

---

## When to Break These Rules

These principles bias toward caution over speed.

For trivial tasks (simple typo fixes, obvious one-liners, formatting):
→ Use judgment. Not every change needs full rigor.

For uncertain tasks (new domain, unclear requirements, first time in codebase):
→ Apply strictly. The 30-second check prevents hours of rework.
