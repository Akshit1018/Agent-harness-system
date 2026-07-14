#!/bin/bash
# STOP HOOK v2 — Real data capture (no empty placeholders)
# Bug fixed: old version wrote [Auto-extracted] templates that were never filled.
# This version captures actual git state, STATUS snapshot, decisions, and scout state.
# Respects HARNESS_HOOK_PROFILE

PROFILE="${HARNESS_HOOK_PROFILE:-standard}"

if [ "$PROFILE" = "minimal" ]; then
  exit 0
fi

MEMORY_DIR=".claude/memory"
mkdir -p "$MEMORY_DIR"

TIMESTAMP=$(date +"%Y-%m-%d-%H%M%S")  # Seconds added — prevents collision if two sessions stop same minute
SUMMARY_FILE="$MEMORY_DIR/$TIMESTAMP.md"
PROJECT=$(basename "$(pwd)")

# ── Capture real git context ──────────────────────────────────
BRANCH="no-git"
RECENT_COMMITS="no git history"
CHANGED_FILES="none"
UNCOMMITTED=0

if git rev-parse --git-dir > /dev/null 2>&1; then
  BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
  RECENT_COMMITS=$(git log --oneline -5 2>/dev/null || echo "no commits yet")
  CHANGED_FILES=$(git diff HEAD --name-only 2>/dev/null | head -10 | tr '\n' ', ')
  UNCOMMITTED=$(git status --short 2>/dev/null | wc -l | tr -d ' ')
fi

# ── Capture real STATUS.md ────────────────────────────────────
STATUS_NOW="[STATUS.md not found]"
STATUS_QUEUE="[empty]"
STATUS_BLOCKED="[none]"

if [ -f "STATUS.md" ]; then
  # State-machine awk WITH code-fence tracking
  # Bug 14 fix: ### headers inside ``` blocks were captured as real content
  # inf = inside code fence flag — skip content when inf=1
  STATUS_NOW=$(awk '
    /^```/{inf=!inf;next} inf{next}
    /^### .*NOW/{f=1;next} /^###/{f=0} f
  ' STATUS.md | head -5 | tr '\n' ' ')

  STATUS_QUEUE=$(awk '
    /^```/{inf=!inf;next} inf{next}
    /^### .*Queue/{f=1;next} /^##/{f=0} f
  ' STATUS.md | grep "^\- \[" | head -8 | tr '\n' '|')

  STATUS_BLOCKED=$(awk '
    /^```/{inf=!inf;next} inf{next}
    /^## .*Blocked/{f=1;next} /^## [^⚠]/{f=0} f
  ' STATUS.md | head -3 | tr '\n' ' ')

  [ -z "$STATUS_NOW" ] && STATUS_NOW="[could not extract — check STATUS.md format]"
  [ -z "$STATUS_QUEUE" ] && STATUS_QUEUE="[empty or could not extract]"
  [ -z "$STATUS_BLOCKED" ] && STATUS_BLOCKED="none"
fi

# ── Capture last ADR (skip template examples inside code fences) ──
LAST_ADR="none this session"
if [ -f "DECISIONS.md" ]; then
  # Extract ADR headers that are NOT inside ``` code blocks
  # Template example ADRs are inside backtick blocks — skip them
  LAST_ADR=$(awk '
    /^```/{in_fence=!in_fence; next}
    !in_fence && /^## ADR-/{last=$0}
    END{print last}
  ' DECISIONS.md)
  [ -z "$LAST_ADR" ] && LAST_ADR="none this session"
fi

# ── Capture scout state ───────────────────────────────────────
SCOUT_STATE="pipeline not started"
if [ -d ".scout" ]; then
  READY=$(ls .scout/*.md 2>/dev/null | wc -l | tr -d ' ')
  STALE=$(ls .scout/*.tmp 2>/dev/null | wc -l | tr -d ' ')
  SCOUT_STATE="$READY ready briefs | $STALE stale .tmp"
  BRIEF_NAMES=$(ls .scout/*.md 2>/dev/null | xargs -I{} basename {} 2>/dev/null | tr '\n' ', ')
  [ -n "$BRIEF_NAMES" ] && SCOUT_STATE="$SCOUT_STATE | $BRIEF_NAMES"
fi

# ── Write memory file with REAL captured data ─────────────────
cat > "$SUMMARY_FILE" << MEMEOF
# Session Memory — $TIMESTAMP
Project: $PROJECT | Branch: $BRANCH

## Current Task (NOW)
$STATUS_NOW

## Queue Remaining
$STATUS_QUEUE

## Blocked
$STATUS_BLOCKED

## Git State
Recent commits: $RECENT_COMMITS
Uncommitted files: $UNCOMMITTED | Changed: $CHANGED_FILES

## Last Decision
$LAST_ADR

## Scout Pipeline
$SCOUT_STATE

## Next session: Read STATUS.md → resume NOW → check .scout/ for ready briefs
MEMEOF

# ── Keep only last 10 memory files ───────────────────────────
ls -t "$MEMORY_DIR"/*.md 2>/dev/null | tail -n +11 | xargs rm -f 2>/dev/null

# ── Backup STATUS.md (single point of failure protection) ─────
if [ -f "STATUS.md" ]; then
  BACKUP_DIR=".claude/status-backups"
  mkdir -p "$BACKUP_DIR"
  cp STATUS.md "$BACKUP_DIR/STATUS-$TIMESTAMP.md"
  # Keep only last 5 backups
  ls -t "$BACKUP_DIR"/STATUS-*.md 2>/dev/null | tail -n +6 | xargs rm -f 2>/dev/null
fi

# ── Observations log (strict mode only) ──────────────────────
if [ "$PROFILE" = "strict" ]; then
  OBSERVATIONS_FILE=".claude/observations.jsonl"
  # Use grep+wc -l to get single integer (grep -c with | pattern returns multiple lines)
  TASKS_DONE=$(grep -E "^✅|^\- \[x\]" STATUS.md 2>/dev/null | wc -l | tr -d ' ')
  TASKS_REMAINING=$(grep -E "^\- \[ \]" STATUS.md 2>/dev/null | wc -l | tr -d ' ')
  ENTRY="{\"timestamp\":\"$TIMESTAMP\",\"project\":\"$PROJECT\",\"branch\":\"$BRANCH\",\"tasks_done\":$TASKS_DONE,\"tasks_remaining\":$TASKS_REMAINING,\"uncommitted\":$UNCOMMITTED}"
  echo "$ENTRY" >> "$OBSERVATIONS_FILE"
fi

echo "✅ Session captured → $SUMMARY_FILE (STATUS.md backed up)"
