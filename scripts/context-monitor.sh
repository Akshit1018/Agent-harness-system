#!/bin/bash
# CONTEXT MONITOR
# Adds context utilization % to bash prompt in Claude Code sessions
# From ECC's context management approach
#
# USAGE:
# Add to your shell rc:  source .claude/hooks/context-monitor.sh
# Or run once:           bash .claude/hooks/context-monitor.sh --install
#
# This script sets CLAUDE_CONTEXT_ALERT threshold and updates PS1

ALERT_THRESHOLD="${CLAUDE_CONTEXT_ALERT_PCT:-70}"

# ── Install mode ──────────────────────────────────────────────
if [ "$1" = "--install" ]; then
  # Windows Git Bash / MINGW: profile file varies by terminal — may need manual setup
  if [[ "$OS" == "Windows_NT" ]] || [[ "$(uname -s)" == MINGW* ]] || [[ "$(uname -s)" == CYGWIN* ]]; then
    echo "⚠ Windows detected."
    echo "  Auto-install may not work in all terminal emulators (Git Bash, MINGW, PowerShell)."
    echo "  Manual setup: add this line to your profile file manually:"
    echo "    source $(pwd)/.claude/hooks/context-monitor.sh"
    echo "  Profile files to try: ~/.bashrc, ~/.bash_profile, ~/.profile"
    exit 0
  fi
  RC_FILE="$HOME/.bashrc"
  [ -n "$ZSH_VERSION" ] && RC_FILE="$HOME/.zshrc"
  
  INSTALL_LINE="source $(pwd)/.claude/hooks/context-monitor.sh"
  
  if grep -q "context-monitor" "$RC_FILE" 2>/dev/null; then
    echo "Already installed in $RC_FILE"
  else
    echo "" >> "$RC_FILE"
    echo "# Harness context monitor" >> "$RC_FILE"
    echo "$INSTALL_LINE" >> "$RC_FILE"
    echo "✅ Installed to $RC_FILE — restart shell or run: source $RC_FILE"
  fi
  exit 0
fi

# ── Context check function ────────────────────────────────────
# Called by PROMPT_COMMAND to show context % in PS1
# CLAUDE_CONTEXT_PCT is set by Claude Code internals when available
check_context() {
  local PCT="${CLAUDE_CONTEXT_PCT:-0}"
  
  if [ "$PCT" -ge 90 ]; then
    echo "🔴 CTX:${PCT}%"
  elif [ "$PCT" -ge "$ALERT_THRESHOLD" ]; then
    echo "🟡 CTX:${PCT}%"
  elif [ "$PCT" -gt 0 ]; then
    echo "🟢 CTX:${PCT}%"
  fi
}

# ── Alert function ────────────────────────────────────────────
# Call this manually or from hooks to check and warn
context_alert() {
  local PCT="${CLAUDE_CONTEXT_PCT:-0}"
  
  if [ "$PCT" -ge 90 ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >&2
    echo "🔴 CONTEXT CRITICAL: ${PCT}% used" >&2
    echo "Run /compact NOW before continuing." >&2
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >&2
  elif [ "$PCT" -ge "$ALERT_THRESHOLD" ]; then
    echo "🟡 Context at ${PCT}% — consider /compact soon" >&2
  fi
}

# ── Prompt integration ────────────────────────────────────────
if [ -n "$PS1" ]; then
  # Add context indicator to prompt if in interactive shell
  CONTEXT_INDICATOR='$(check_context)'
  
  # Only modify if not already added
  if [[ "$PS1" != *"check_context"* ]]; then
    export PS1="[$CONTEXT_INDICATOR] $PS1"
  fi
fi

# Export functions for use in hooks
export -f check_context 2>/dev/null
export -f context_alert 2>/dev/null

# ── Settings reference ────────────────────────────────────────
# In .claude/settings.json, these env vars control compaction:
# "CLAUDE_AUTOCOMPACT_PCT_OVERRIDE": "50"  → compact at 50%
# "MAX_THINKING_TOKENS": "10000"           → limit thinking budget
#
# Manual compact trigger: run /compact in Claude Code
