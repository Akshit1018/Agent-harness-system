# /harness-audit — Harness Health Check

Run this when the harness feels slow, broken, or when starting a long project.

---

## STEP 1 — Quick health scan

```bash
# Check all harness files exist
echo "=== Harness File Check ==="
files=(
  "CLAUDE.md"
  "DECISIONS.md"
  "scripts/gate.sh"
  ".claude/settings.json"
  ".claude/agents/scout.md"
  ".claude/commands/scan.md"
  ".claude/commands/ship.md"
  ".claude/commands/audit.md"
  "scripts/hooks/session-start.js"
  "scripts/hooks/stop.js"
  "scripts/hooks/pre-tool-use.js"
)

for f in "${files[@]}"; do
  if [ -f "$f" ]; then
    echo "  ✅ $f"
  else
    echo "  ❌ MISSING: $f"
  fi
done

# Check STATUS.md
echo ""
echo "=== STATUS.md Check ==="
if [ -f "STATUS.md" ]; then
  LINES=$(wc -l < STATUS.md)
  echo "  Lines: $LINES (target: <50)"
  if [ "$LINES" -gt 50 ]; then
    echo "  ⚠ TOO LONG — compact it now (keep NOW + Queue + last 3 Done)"
  fi
  echo "  Last updated: $(tail -5 STATUS.md | grep -i "last session\|updated" | head -1)"
else
  echo "  ❌ STATUS.md missing"
  echo "  Checking backups..."
  LATEST_BACKUP=$(ls -t .claude/status-backups/STATUS-*.md 2>/dev/null | head -1)
  if [ -n "$LATEST_BACKUP" ]; then
    echo "  ✅ Backup found: $LATEST_BACKUP"
    echo "  → Restore with: cp $LATEST_BACKUP STATUS.md"
  else
    echo "  ❌ No backups found — run /scan to initialize"
  fi
fi

# Check STATUS.md backups
echo ""
echo "=== STATUS.md Backups ==="
BACKUP_COUNT=$(ls .claude/status-backups/STATUS-*.md 2>/dev/null | wc -l)
echo "  Backups saved: $BACKUP_COUNT (target: up to 5)"
if [ "$BACKUP_COUNT" -eq 0 ]; then
  echo "  ⚠ No backups — stop.sh may not be running (check hooks)"
fi

# Check scout folder — including Quality field
echo ""
echo "=== Scout Pipeline Check ==="
if [ -d ".scout" ]; then
  TMP=$(ls .scout/*.tmp 2>/dev/null | wc -l)
  MD=$(ls .scout/*.md 2>/dev/null | wc -l)
  echo "  Ready briefs: $MD"
  echo "  Stale .tmp files: $TMP"
  if [ "$TMP" -gt 0 ]; then
    echo "  ⚠ Stale .tmp files found — scout crashed. Clean with: rm .scout/*.tmp"
  fi
  # Check brief quality
  for brief in .scout/*.md; do
    if [ -f "$brief" ]; then
      QUALITY=$(grep "^Quality:" "$brief" | awk '{print $2}')
      if [ "$QUALITY" = "LOW" ]; then
        echo "  ⚠ LOW quality brief: $brief — discard and re-research"
      elif [ -z "$QUALITY" ]; then
        echo "  ⚠ No Quality field in $brief — old format, treat as MEDIUM"
      else
        echo "  ✅ $brief (Quality: $QUALITY)"
      fi
    fi
  done
else
  echo "  .scout/ folder not created yet (normal for new project)"
fi

# Check memory files — are they real data or empty templates?
echo ""
echo "=== Session Memory Check ==="
MEMORY_COUNT=$(ls .claude/memory/*.md 2>/dev/null | wc -l)
echo "  Saved sessions: $MEMORY_COUNT"
if [ "$MEMORY_COUNT" -gt 0 ]; then
  LATEST=$(ls -t .claude/memory/*.md | head -1)
  # Check if it's real data or an empty template
  PLACEHOLDER_COUNT=$(grep -c "\[Auto-extracted\]\|\[What was worked\]" "$LATEST" 2>/dev/null || echo "0")
  if [ "$PLACEHOLDER_COUNT" -gt 0 ]; then
    echo "  ⚠ Latest memory file has empty placeholders — stop.sh is old version"
    echo "  → Update .claude/hooks/stop.sh to v2 (captures real git + STATUS data)"
  else
    echo "  ✅ Latest: $(basename $LATEST) (real data)"
  fi
fi

# Check hooks
echo ""
echo "=== Hook Scripts ==="
for hook in .claude/hooks/*.sh; do
  if [ -f "$hook" ]; then
    if [ -x "$hook" ]; then
      echo "  ✅ $hook (executable)"
    else
      echo "  ⚠ $hook (not executable — run: chmod +x $hook)"
    fi
  fi
done
```

---

## STEP 2 — Invoke HARNESS-OPTIMIZER for deep audit

Use the `harness-optimizer` agent (`.claude/agents/harness-optimizer.md`) with this prompt:
```
Run a harness audit. Check CLAUDE.md, STATUS.md size, scouts (including Quality fields),
hooks, rules, gate.sh, and memory files (are they real data or empty templates?).
Score the harness health A-F and list specific fixes needed.
```

---

## STEP 3 — Fix critical issues before continuing

Common fixes:
- Missing hooks: create .claude/hooks/ files, run `chmod +x .claude/hooks/*.sh`
- STATUS.md too long (>50 lines): compact it — keep only NOW + Queue + last 3 Done
- STATUS.md missing: check `.claude/status-backups/` for latest backup, restore it
- Stale .tmp scouts: `rm .scout/*.tmp` — scouts crashed, will re-spawn next task
- Memory files empty: stop.sh v1 bug — update to v2 (captures real git + STATUS data)
- gate.sh not running: check `bash scripts/gate.sh` manually
- Scout brief Quality:LOW — discard brief, re-research that task manually

---

## STEP 4 — Output health report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
HARNESS AUDIT COMPLETE
Health: [A/B/C/D/F]
Files: [N]/[total] present
Issues: [N critical, N warnings]
Memory: [N sessions saved]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
