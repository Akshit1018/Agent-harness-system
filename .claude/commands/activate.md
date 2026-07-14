# /activate — Re-inject Harness Brain Mid-Session

Use this anytime:
- Claude forgot it's in harness mode
- New conversation started cold
- Something feels off — Claude not following protocol
- After a long gap in conversation

---

## What this does

Forces a complete harness state reload without losing progress.
Works mid-session, new session, after interruption — anytime.

---

## ACTIVATION SEQUENCE

Run this silently, then show only the final status:

```bash
# 1. Confirm harness exists
echo "=== HARNESS CHECK ==="
ls CLAUDE.md .claude/settings.json scripts/gate.sh 2>/dev/null && echo "HARNESS OK" || echo "HARNESS MISSING"

# 2. Read current state
echo "=== CURRENT STATE ==="
cat STATUS.md 2>/dev/null || echo "STATUS.md missing"

# 3. Read latest memory
echo "=== LATEST MEMORY ==="
LATEST=$(ls -t .claude/memory/*.md 2>/dev/null | head -1)
[ -n "$LATEST" ] && cat "$LATEST" || echo "No memory files"

# 4. Read any ready scout briefs
echo "=== SCOUT BRIEFS ==="
for f in .scout/*.md; do
  [ -f "$f" ] && echo "--- $f ---" && cat "$f"
done

# 5. Check backup if STATUS missing
if [ ! -f "STATUS.md" ]; then
  BACKUP=$(ls -t .claude/status-backups/STATUS-*.md 2>/dev/null | head -1)
  if [ -n "$BACKUP" ]; then
    echo "Restoring STATUS.md from backup: $BACKUP"
    cp "$BACKUP" STATUS.md
  fi
fi
```

After running:

1. Re-read CLAUDE.md completely — re-internalize all rules
2. Re-read STATUS.md — know exact current state
3. Apply any scout briefs for upcoming tasks
4. Apply memory context from latest session file

Then print:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  HARNESS ACTIVATED
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Mode:     Operator Harness v2.0
  Project:  [name]
  Resuming: [current task from NOW section]
  Queue:    [N tasks remaining]
  Scouts:   [N briefs ready]
  Memory:   [last session date]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Continuing from: [exact task name]
```

Then continue working. No re-introduction. No "how can I help".
