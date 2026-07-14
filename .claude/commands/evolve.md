# /evolve — Evolve Session Learnings into Instincts/Skills

Analyzes session memory files, finds recurring patterns, creates reusable instincts.

---

## STEP 1 — Read all session memory

```bash
ls .claude/memory/*.md 2>/dev/null
```

Read all memory files. Look for:
- Patterns that repeated across multiple sessions
- User corrections that happened more than once
- Workarounds that were discovered through trial and error
- Project-specific configurations or gotchas

---

## STEP 2 — Cluster patterns

Group observations into themes:
- **Workflow patterns** — how this project gets built
- **Error patterns** — bugs that kept appearing, and their fixes  
- **Tool preferences** — specific commands, packages, approaches preferred
- **Code style** — patterns specific to this codebase
- **Testing patterns** — how tests are structured

Only cluster if a pattern appeared in 2+ sessions.
Ignore one-off fixes and trivial items.

---

## STEP 3 — Create instinct files

For each meaningful cluster, create `.claude/instincts/[name].md`:

```markdown
---
name: [instinct-name]
type: [workflow|error-fix|preference|code-style|testing]
confidence: [0.0-1.0]
observed: [N times]
last_seen: [date]
---

# [Instinct Title]

## Trigger
[When should this instinct activate? What context triggers it?]

## Pattern
[What the pattern is — specific and concrete]

## Application
[How to apply this pattern in practice]

## Evidence
- Session [date]: [what was observed]
- Session [date]: [what was observed]
```

---

## STEP 4 — Optionally promote to CLAUDE.md

If an instinct is high-confidence (0.8+) and universally applicable:
Ask: "Add '[instinct]' to CLAUDE.md? This will make it active for all future sessions."

Only add if human confirms. Never auto-edit CLAUDE.md.

---

## STEP 5 — Output report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
EVOLVE COMPLETE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Sessions analyzed: [N]
Patterns found: [N]
Instincts created: [N]
Instincts updated: [N]

New instincts:
- [name] (confidence: 0.X)
- [name] (confidence: 0.X)

Ready for CLAUDE.md promotion: [N]
Run /instinct-status to review.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## Rules

- Only cluster real patterns — don't invent instincts from single observations
- Keep instincts specific and actionable — vague instincts are useless
- Never auto-modify CLAUDE.md — always ask human first
- Privacy: instincts contain patterns only, never raw code or conversation text
