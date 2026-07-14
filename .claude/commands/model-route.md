# /model-route — Model Routing Guide

Quick reference for which model to use when.

---

## Routing Table

| Task | Model | Reason |
|------|-------|--------|
| Read file, grep, search | haiku | Fast, cheap, sufficient |
| Write boilerplate | haiku | No reasoning needed |
| Simple bug fix (1-2 files) | sonnet | Standard task |
| Feature implementation | sonnet | Default for all coding |
| Multi-file refactor | sonnet | Good context handling |
| Debugging complex issue | sonnet → opus if stuck | Escalate if 2nd attempt fails |
| Architecture decision | opus | Needs deep reasoning |
| Security review | opus | Never cut corners |
| Writing plan/spec | opus (plan mode) | Use `opusplan` alias |
| Scout agent | haiku | Background, cost-sensitive |
| Code review agent | sonnet | Balanced |
| Security agent | opus | No shortcuts |
| Audit agents (end of project) | sonnet | Reports, not decisions |

---

## Switch model mid-session

```bash
/model haiku    # Switch to Haiku for current task
/model sonnet   # Back to Sonnet  
/model opus     # Switch to Opus for hard problem
/model opusplan # Opus for planning, Sonnet for execution (hybrid)
```

---

## Cost guide (approximate, relative)

```
Haiku  = 1x   (baseline)
Sonnet = 5x   (default — worth it for most tasks)
Opus   = 25x  (reserve for hard problems only)
```

---

## Anti-patterns

❌ Using Opus for everything → burns quota, hits rate limits
❌ Using Haiku for multi-file refactors → loses context, makes mistakes  
❌ Never upgrading when stuck → retry on Sonnet wastes time, just use Opus
✅ Sonnet 90% of the time → works for nearly all coding tasks

---

## Subagent model assignment

Each agent file in `.claude/agents/` has a `model:` field in its frontmatter.
Claude Code uses this to route to the right model automatically (if your version supports it).

```
scout.md              → model: haiku   (background, cost-sensitive)
planner.md            → model: opus    (deep reasoning for planning)
code-reviewer.md      → model: sonnet  (balanced review)
security-reviewer.md  → model: opus    (no shortcuts on security)
architect.md          → model: opus    (system design)
chief-of-staff.md     → model: opus    (project assessment)
build-error-resolver  → model: sonnet
tdd-guide.md          → model: sonnet
```

If model routing isn't supported: agents run on default model — safe fallback, quality improves.
