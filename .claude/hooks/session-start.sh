#!/bin/bash
# SESSION START HOOK v2.1
# Runs when Claude Code starts a new session
# Injects: git state + memory + STATUS check + /activate reminder
# Respects HARNESS_HOOK_PROFILE

PROFILE="${HARNESS_HOOK_PROFILE:-standard}"

if [ "$PROFILE" = "minimal" ]; then
  exit 0
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  OPERATOR HARNESS v2.0 — SESSION START"
echo "  Profile: $PROFILE | Dir: $(basename $(pwd))"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Git state ────────────────────────────────────────────────
if git rev-parse --git-dir > /dev/null 2>&1; then
  BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
  DIRTY=$(git status --short 2>/dev/null | wc -l | tr -d ' ')
  echo "  Git: $BRANCH [$DIRTY uncommitted]"
fi

# ── STATUS.md check + auto-restore from backup ───────────────
if [ -f "STATUS.md" ]; then
  STATUS_LINES=$(wc -l < STATUS.md)
  NOW=$(awk '/^### .*NOW/{f=1;next} /^###/{f=0} f' STATUS.md | head -1)
  echo "  Status: $STATUS_LINES lines | Now: ${NOW:-see STATUS.md}"
  [ "$STATUS_LINES" -gt 50 ] && echo "  ⚠ STATUS.md bloated ($STATUS_LINES lines) — compact after this task"
else
  BACKUP=$(ls -t .claude/status-backups/STATUS-*.md 2>/dev/null | head -1)
  if [ -n "$BACKUP" ]; then
    cp "$BACKUP" STATUS.md
    echo "  ✅ STATUS.md restored from backup: $(basename $BACKUP)"
  else
    echo "  ⚠ No STATUS.md — run /scan"
  fi
fi

# ── Scout check ──────────────────────────────────────────────
READY=$(ls .scout/*.md 2>/dev/null | wc -l | tr -d ' ')
STALE=$(ls .scout/*.tmp 2>/dev/null | wc -l | tr -d ' ')
[ "$READY" -gt 0 ] && echo "  Scouts: $READY brief(s) ready for upcoming tasks"
[ "$STALE" -gt 0 ] && echo "  ⚠ $STALE stale .tmp scout(s) — run: rm .scout/*.tmp"

# ── Inject last 3 memory files ───────────────────────────────
MEMORY_DIR=".claude/memory"
if [ -d "$MEMORY_DIR" ]; then
  RECENT=$(ls -t "$MEMORY_DIR"/*.md 2>/dev/null | head -3)
  if [ -n "$RECENT" ]; then
    echo ""
    echo "  📋 Session memory (last 3):"
    for f in $RECENT; do
      echo "  ── $(basename $f) ──"
      cat "$f"
      echo ""
    done
  fi
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  /activate → re-inject harness anytime"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
