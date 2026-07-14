#!/bin/bash
# POST-EDIT TypeScript hook
# Runs prettier + tsc check on edited TS files
# Silent on success (don't slow down main agent)

FILE="$1"
PROFILE="${HARNESS_HOOK_PROFILE:-standard}"

if [ "$PROFILE" = "minimal" ] || [ -z "$FILE" ]; then
  exit 0
fi

# Prettier (silent)
command -v prettier >/dev/null 2>&1 && prettier --write "$FILE" 2>/dev/null

# TypeScript check (only in strict mode — tsc on every edit is slow)
if [ "$PROFILE" = "strict" ]; then
  if [ -f "tsconfig.json" ]; then
    TSC_OUT=$(npx tsc --noEmit 2>&1)
    if [ $? -ne 0 ]; then
      echo "TypeScript errors detected after edit:" >&2
      echo "$TSC_OUT" | head -10 >&2
    fi
  fi
fi
