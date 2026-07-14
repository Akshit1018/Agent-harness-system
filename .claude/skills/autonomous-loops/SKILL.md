---
name: autonomous-loops
description: Design and manage autonomous execution loops. Activate when building self-driving pipelines, running /loop-start, or designing multi-task automation. Covers loop patterns, failure modes, and human oversight integration.
---

# Autonomous Loops — Design Guide

## Core loop pattern

Every autonomous loop has 4 components:

```
READ STATE → EXECUTE → UPDATE STATE → CHECK STOP CONDITIONS → REPEAT
```

```python
# Claude Code autonomous loop mental model
while tasks_remain():
    task = get_next_task()          # Read STATUS.md
    
    if should_stop(task):           # Check: destructive? ambiguous? blocked?
        report_and_pause()
        break
    
    result = execute(task)          # Do the work
    
    update_state(result)            # Update STATUS.md
    spawn_scouts(next_tasks)        # Background research
    run_gate()                      # Quality check
    
    if gate_failed():
        attempt_fix(max=3)
        if still_failing():
            report_and_pause()      # Human checkpoint
            break
    
    report_progress_if_needed()     # Every 3 tasks
```

## Stop conditions — When loop MUST pause

Never auto-proceed on:

| Condition | Action |
|-----------|--------|
| Destructive operation (drop DB, delete files, prod deploy) | TYPE 3 checkpoint — wait forever |
| Gate fails 3x in a row | TYPE 1 — report then stop |
| Missing secret/credential | TYPE 1 — tell human what's needed |
| Ambiguous requirements | TYPE 1 — ask specific question |
| Context at 70%+ | Run /compact then continue |
| Error seen before (already tried to fix twice) | Stop, report exact error |

## Scout integration in loops

After every task completion, scouts must run BEFORE next task starts:

```
Task N complete
    ↓
Spawn SCOUT-1 → research Task N+1 (background, haiku)
Spawn SCOUT-2 → research Task N+2 (background, haiku)
    ↓
Start Task N+1 (scouts run concurrently)
    ↓
Check .scout/task-N+1-brief.md before starting N+1
  If brief exists → use it
  If brief not ready → proceed without, scout still running for N+2
```

## Progress reporting (TYPE 1 — non-blocking)

Every 3 tasks or 30 minutes:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
LOOP PROGRESS — [timestamp]
Tasks done this session: N
Current: [task name]  
Remaining: N tasks
Gate status: ✅ / ❌
Est completion: ~X min

Continuing in 10s. Type 'stop' to pause.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Context management during long loops

Long loops burn context. Proactive management:

1. **Monitor**: Check context usage every 5 tasks
2. **Compact early**: Run `/compact` at 60% (before hitting limit)
3. **Checkpoint**: Write everything to STATUS.md before compacting
4. **Resume**: After compact, re-read STATUS.md to rebuild context

```bash
# Check if autocompact threshold reached
# CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=50 in settings.json handles this automatically
# Manual: /compact
```

## Idempotency — Safe to re-run

Every task in the loop should be idempotent:

```typescript
// ❌ Not idempotent — fails if run twice
await db.createTable('users')

// ✅ Idempotent — safe to re-run
await db.createTable('users').ifNotExists()
// or:
const exists = await db.tableExists('users')
if (!exists) await db.createTable('users')
```

This matters because loops get interrupted. Re-running a partial loop shouldn't break things.

## Loop types

**Sequential loop** — tasks depend on each other, run in order:
```
Task 1 → Task 2 → Task 3
(each task depends on previous completing correctly)
```

**Parallel batch** — independent tasks, run simultaneously (max 10 Claude subagents):
```
[Task A, Task B, Task C] → wait for all → [Task D, Task E]
```

**Hybrid** — some sequential, some parallel (most real projects):
```
Setup → [Feature A, Feature B, Feature C in parallel] → Integration → Tests
```

## Failure recovery

```
Loop fails at Task 5
    ↓
STATUS.md shows: ✅ 1,2,3,4 | ❌ 5 (blocked: [reason]) | 📋 6,7,8
    ↓
Human reads STATUS.md
    ↓
Fix blocker
    ↓
Restart: Claude reads STATUS.md, resumes from Task 5
    (Tasks 1-4 are done — don't redo them if idempotent)
```

This is why STATUS.md must be updated BEFORE moving to next task — not after.
