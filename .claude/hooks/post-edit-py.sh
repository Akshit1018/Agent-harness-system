#!/bin/bash
# POST-EDIT Python hook
# Runs ruff (lint + format) on edited Python files
# Silent on success

FILE="$1"
PROFILE="${HARNESS_HOOK_PROFILE:-standard}"

if [ "$PROFILE" = "minimal" ] || [ -z "$FILE" ]; then
  exit 0
fi

# Skip non-Python files
case "$FILE" in
  *.py) ;;
  *) exit 0 ;;
esac

# Ruff auto-fix (lint issues)
if command -v ruff >/dev/null 2>&1; then
  ruff check --fix --silent "$FILE" 2>/dev/null
  ruff format --silent "$FILE" 2>/dev/null
elif command -v black >/dev/null 2>&1; then
  # Fallback to black if ruff not available
  black --quiet "$FILE" 2>/dev/null
fi

# In strict mode, run mypy type check on edited file
if [ "$PROFILE" = "strict" ]; then
  if command -v mypy >/dev/null 2>&1; then
    MYPY_OUT=$(mypy "$FILE" --ignore-missing-imports 2>&1)
    if [ $? -ne 0 ]; then
      echo "Type errors in $FILE:" >&2
      echo "$MYPY_OUT" | head -10 >&2
    fi
  fi
fi
