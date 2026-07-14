# Agent Delegation Rules

When to use which agent. Main agent does not do everything itself.

---

## Delegation decision tree

```
New feature needed?
  → Spawn PLANNER first (model: opus)
  → Implement only after plan approved

Code just written/changed?
  → Spawn CODE-REVIEWER (model: sonnet)
  → Fix Critical and Important issues before continuing

Touching auth / payment / API / security module?
  → Spawn SECURITY-REVIEWER (model: opus)
  → Fix Critical before proceeding

About to do next task?
  → Scouts already running in background? Check .scout/
  → If not → spawn SCOUT-1 (task N+1) and SCOUT-2 (task N+2) in background (model: haiku)

Harness feels broken / slow?
  → Spawn HARNESS-OPTIMIZER
  → Follow its recommendations

All tasks complete?
  → /audit (runs AUDITOR, SENTINEL, STRATEGIST, ACCOUNTANT, COMPILER in parallel)
```

---

## Subagents CANNOT do

- Spawn other subagents (hard Claude Code limit — only main agent can spawn)
- Write to STATUS.md (main agent responsibility — avoids conflicts)
- Make push/deploy decisions (always main agent + human checkpoint)

---

## How to invoke agents

Use agents by invoking them via slash commands or by referencing them in your prompt.
Claude Code routes to the agent defined in `.claude/agents/[name].md`.

**Slash commands (preferred — use these):**
```
/plan "feature description"     → invokes planner agent
/tdd "function to implement"    → invokes tdd-guide agent  
/code-review                    → invokes code-reviewer agent
/security-scan                  → invokes security-reviewer agent
/architect "design decision"    → invokes architect agent
/fix-build                      → invokes build-error-resolver
/refactor                       → invokes refactor-cleaner
/docs                           → invokes doc-updater
/db-review                      → invokes database-reviewer
/e2e                            → invokes e2e-runner
/cos                            → invokes chief-of-staff
/lang-review                    → invokes python-reviewer or go-reviewer
/loop-start                     → invokes loop-operator
/audit                          → invokes all 4 audit agents + compiler
```

**Direct invocation (when no command exists):**
```
"Use the harness-optimizer agent to audit the harness"
"Spawn the scout agent to research task 5"
```

## Parallel execution

Independent tasks → invoke multiple agents in sequence or note they can run in background.
Claude Code handles actual parallelism based on your settings.

**Parallel example (independent tasks):**
```
"Run code-review and security-scan on the auth module simultaneously"
```

**Sequential example (dependent tasks):**
```
"Run planner first, then after it completes, start implementation"
```
