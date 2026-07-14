#!/bin/bash
# PRE-TOOL-USE HOOK
# Fires before any tool use. Two jobs:
# 1. Remind about tmux for long-running installs
# 2. Open editor for git push review
# Respects HARNESS_HOOK_PROFILE

PROFILE="${HARNESS_HOOK_PROFILE:-standard}"
TOOL_NAME="${TOOL_NAME:-}"
TOOL_INPUT="${TOOL_INPUT:-}"

if [ "$PROFILE" = "minimal" ]; then
  exit 0
fi

# ── Package manager reminder ──────────────────────────────────
# Long-running installs can time out. Remind agent to use tmux or background.
case "$TOOL_INPUT" in
  *"npm install"*|*"npm ci"*|*"yarn install"*|*"pnpm install"*)
    echo "⚠ TMUX REMINDER: npm install can take 2-5 min. If running in CI, use background: npm install &" >&2
    ;;
  *"pip install"*|*"pip3 install"*)
    echo "⚠ TMUX REMINDER: pip install may take time. Consider: pip install --quiet" >&2
    ;;
  *"cargo build"*|*"cargo install"*)
    echo "⚠ TMUX REMINDER: Rust compilation is slow. Consider tmux or --quiet flag." >&2
    ;;
  *"composer install"*|*"composer update"*)
    echo "⚠ TMUX REMINDER: composer install may take time." >&2
    ;;
esac

# ── Linter config protection ──────────────────────────────────
# Prevent agents from modifying linter configs to cheat on quality checks
# (This is in settings.json PreToolUse but also enforced here as belt+suspenders)
case "$TOOL_INPUT" in
  *".eslintrc"*|*"eslint.config"*|*"ruff.toml"*|*".flake8"*|*"tsconfig.json"*|*"pyrightconfig"*)
    # Case-insensitive match for type field: "WRITE", "Write", "write" all blocked
    if echo "$TOOL_INPUT" | grep -qiE '"type"\s*:\s*"(Write|Edit)"'; then
      echo "BLOCKED: Modifying linter/tsconfig to bypass quality checks is not allowed. Fix the code instead." >&2
      exit 1
    fi
    ;;
esac

exit 0
