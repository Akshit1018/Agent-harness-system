# /loop-status — Check Loop Progress

Quick snapshot of where the autonomous loop is.

---

## STEP 1 — Read STATUS.md

```bash
cat STATUS.md
```

---

## STEP 2 — Check scout pipeline

```bash
echo "=== Scout Pipeline ==="
echo "Ready briefs:"
ls .scout/*.md 2>/dev/null | wc -l

echo "Stale .tmp (crashed scouts):"
ls .scout/*.tmp 2>/dev/null | wc -l

echo "Brief contents:"
for f in .scout/*.md; do
  echo "--- $(basename $f) ---"
  head -3 "$f"
done
```

---

## STEP 3 — Check gate

```bash
bash scripts/gate.sh 2>&1 | tail -5
```

---

## STEP 4 — Output snapshot

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
LOOP STATUS — [timestamp]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Current task: [NOW section of STATUS.md]
Queue remaining: [N tasks]
Done this session: [N tasks]

Scout pipeline:
  Ready briefs: [N]
  Stale .tmp: [N] [⚠ if >0]

Gate: [✅ passing / ❌ failing]

Blocked: [yes/no — if yes, show blocker]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
