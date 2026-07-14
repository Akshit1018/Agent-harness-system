# /sessions — Session History Browser

View, search, and manage saved session memory.

---

## STEP 1 — List all sessions

```bash
echo "=== Session History ==="
ls -lt .claude/memory/*.md 2>/dev/null | awk '{print $6, $7, $9}' || echo "No sessions saved yet."

echo ""
echo "Total sessions: $(ls .claude/memory/*.md 2>/dev/null | wc -l)"
OLDEST=$(ls -t .claude/memory/*.md 2>/dev/null | tail -1)
NEWEST=$(ls -t .claude/memory/*.md 2>/dev/null | head -1)
echo "Oldest: $(basename $OLDEST .md 2>/dev/null)"
echo "Newest: $(basename $NEWEST .md 2>/dev/null)"
```

---

## STEP 2 — Show recent sessions

```bash
echo "=== Last 3 Sessions ==="
for f in $(ls -t .claude/memory/*.md 2>/dev/null | head -3); do
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "Session: $(basename $f .md)"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  cat "$f"
done
```

---

## STEP 3 — Options

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SESSION BROWSER
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total: [N sessions]
Oldest: [date]
Newest: [date]

Commands:
  /sessions list         ← show all sessions
  /sessions read [date]  ← read specific session
  /sessions clear        ← delete all sessions (asks for confirm)
  /instinct-status       ← view patterns evolved from sessions
  /evolve                ← convert sessions into instincts
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## If user says /sessions clear

Ask (TYPE 3 — blocking, destructive):

"This will delete [N] session files from .claude/memory/. The instincts in .claude/instincts/ will remain. Type 'clear sessions' to confirm."

Only proceed on exact confirmation.
