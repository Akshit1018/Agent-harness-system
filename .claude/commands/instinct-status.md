# /instinct-status — View Learned Patterns

Shows patterns Claude has learned from your sessions via the continuous learning system.

---

## STEP 1 — Show session memory

```bash
echo "=== Session Memory ==="
ls -lt .claude/memory/*.md 2>/dev/null | head -10
echo ""
echo "Last 3 sessions:"
for f in $(ls -t .claude/memory/*.md 2>/dev/null | head -3); do
  echo ""
  echo "--- $(basename $f) ---"
  cat "$f"
done
```

---

## STEP 2 — Show observations (if continuous-learning skill active)

```bash
if [ -f ".claude/observations.jsonl" ]; then
  echo "=== Observations Log ==="
  echo "Total entries: $(wc -l < .claude/observations.jsonl)"
  echo "Last 5:"
  tail -5 .claude/observations.jsonl
else
  echo "observations.jsonl not found — continuous learning v2 not active"
  echo "To enable: set HARNESS_HOOK_PROFILE=strict"
fi
```

---

## STEP 3 — Show instinct files (if any evolved)

```bash
INSTINCT_DIR=".claude/instincts"
if [ -d "$INSTINCT_DIR" ]; then
  echo "=== Instincts ==="
  for f in "$INSTINCT_DIR"/*.md; do
    echo ""
    echo "--- $(basename $f) ---"
    cat "$f"
    echo ""
  done
else
  echo "No instincts yet. Run /evolve after several sessions to generate them."
fi
```

---

## STEP 4 — Summary

Output:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
INSTINCT STATUS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Sessions saved: [N]
Observations: [N entries]
Instincts: [N files]
Most recent: [date]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Run /evolve to cluster sessions into reusable instincts.
```
