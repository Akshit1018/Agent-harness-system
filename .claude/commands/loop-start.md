# /loop-start — Start Autonomous Execution Loop

Hands off the queue to LOOP-OPERATOR for autonomous execution.
Use when you want Claude to work through multiple tasks without interruption.

---

## Usage

```
/loop-start             ← run all remaining Queue tasks autonomously
/loop-start 3           ← run next 3 tasks only then stop
/loop-start --strict    ← stop and report after every task (maximum oversight)
```

---

## Pre-flight check

```bash
# Gate must be green before autonomous loop
bash scripts/gate.sh
```

Gate fails → fix before starting loop. Don't start loop on broken state.

---

## STEP 1 — Show what will run (TYPE 1 — non-blocking)

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
LOOP START
Tasks in queue: [N]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Will execute:
1. [task description]
2. [task description]
3. [task description]
[...]

Proceeding in 30s. Type 'stop' to cancel.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## STEP 2 — Invoke LOOP-OPERATOR agent

Use the `loop-operator` agent (`.claude/agents/loop-operator.md`) with this prompt:
```
Execute STATUS.md Queue autonomously.
[If N tasks given: run only next N tasks]
[If --strict: stop and report after every task]

Rules:
- Run gate.sh after every task
- Update STATUS.md after every task  
- Spawn scouts for next 2 tasks after each completion
- STOP and report on: gate failure, destructive ops, ambiguous requirements
- Report progress every 3 tasks (TYPE 1, non-blocking)
```

---

## While loop runs

Main agent available for interruption.
Human can type "stop" at any time → loop reports current state and halts.
Human can type "status" → loop reports progress without stopping.
