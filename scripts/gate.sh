#!/bin/bash
# GATE.SH v2.0 — Quality Gate
# Auto-detects stack, runs appropriate checks
# Exit 0 = all checks passed
# Exit 1 = one or more checks failed
# Exit 2 = no checks ran (unknown stack — treat as warning)
#
# Fixes from v1.1:
# - Counter double-increment: run_check() no longer calls pass()/fail()
#   to avoid CHECKS_RAN being counted twice
# - /tmp/gate_output race condition: use mktemp (safe for concurrent sessions)
# - pytest no-test-files: no longer fails on empty test suite

PASS=0
FAIL=0
CHECKS_RAN=0

# mktemp — safe for concurrent gate.sh invocations (no shared /tmp/gate_output)
GATE_TMP=$(mktemp /tmp/gate_output.XXXXXX)
trap "rm -f $GATE_TMP" EXIT

# pass/fail are display-only — do NOT increment CHECKS_RAN (run_check owns that)
pass() {
  echo "  ✅ $1"
  PASS=$((PASS + 1))
}

fail() {
  echo "  ❌ $1"
  echo "     → $2"
  FAIL=$((FAIL + 1))
}

run_check() {
  local name="$1"
  local cmd="$2"
  local hint="$3"
  CHECKS_RAN=$((CHECKS_RAN + 1))
  if eval "$cmd" > "$GATE_TMP" 2>&1; then
    pass "$name"
  else
    echo "  ❌ $name"
    echo "     → $hint"
    # Show last 3 lines of output for context
    tail -3 "$GATE_TMP" | sed 's/^/     /'
    FAIL=$((FAIL + 1))
  fi
}

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  QUALITY GATE v3.0"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Package manager detection ────────────────────────────────
PKG_MGR="npm"
PKG_RUN="npm run"
if [ -n "$CLAUDE_PACKAGE_MANAGER" ]; then
  PKG_MGR="$CLAUDE_PACKAGE_MANAGER"
  PKG_RUN="$PKG_MGR run"
elif [ -f "bun.lockb" ] || [ -f "bunfig.toml" ]; then
  PKG_MGR="bun"; PKG_RUN="bun run"
elif [ -f "pnpm-lock.yaml" ]; then
  PKG_MGR="pnpm"; PKG_RUN="pnpm run"
elif [ -f "yarn.lock" ]; then
  PKG_MGR="yarn"; PKG_RUN="yarn"
fi

# ── Node / TypeScript ────────────────────────────────────────
if [ -f "package.json" ]; then
  echo ""
  echo "  Stack: Node.js ($PKG_MGR)"

  if [ -f "tsconfig.json" ]; then
    run_check "TypeScript" "npx tsc --noEmit 2>&1" "Fix type errors shown above"
  fi

  if node -e "const p=require('./package.json'); process.exit(p.scripts&&p.scripts.lint?0:1)" 2>/dev/null; then
    run_check "Lint" "$PKG_RUN lint 2>&1" "Run '$PKG_MGR run lint' to see details"
  fi

  if node -e "const p=require('./package.json'); process.exit(p.scripts&&p.scripts.test?0:1)" 2>/dev/null; then
    run_check "Tests" "$PKG_MGR test -- --passWithNoTests 2>&1" "Run '$PKG_MGR test' to see failures"
  fi

  if node -e "const p=require('./package.json'); process.exit(p.scripts&&p.scripts.build?0:1)" 2>/dev/null; then
    run_check "Build" "$PKG_RUN build 2>&1" "Run '$PKG_MGR run build' to see errors"
  fi
fi

# ── Python ───────────────────────────────────────────────────
if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
  echo ""
  echo "  Stack: Python"

  if command -v ruff > /dev/null 2>&1; then
    run_check "Ruff lint" "ruff check . 2>&1" "Run 'ruff check .' to see issues"
  elif command -v flake8 > /dev/null 2>&1; then
    run_check "Flake8" "flake8 . --max-line-length=120 2>&1" "Run 'flake8 .' to see issues"
  fi

  if command -v pytest > /dev/null 2>&1; then
    # --no-header -q suppresses noise; exit 5 = "no tests collected" — treat as pass
    run_check "Pytest" "pytest --tb=short -q 2>&1; RC=\$?; [ \$RC -eq 0 ] || [ \$RC -eq 5 ]" "Run 'pytest' to see failures"
  fi
fi

# ── Django ───────────────────────────────────────────────────
if [ -f "manage.py" ]; then
  echo ""
  echo "  Stack: Django"
  run_check "Django check" "python manage.py check --deploy 2>&1 || python manage.py check 2>&1" "Run 'python manage.py check' to see issues"
fi

# ── PHP / Laravel ────────────────────────────────────────────
if [ -f "artisan" ]; then
  echo ""
  echo "  Stack: Laravel"

  # Read-only check — no config:clear (destructive side effect removed)
  run_check "Laravel routes" "php artisan route:list > /dev/null 2>&1" "Run 'php artisan route:list' to see issues"

  if [ -f "vendor/bin/phpunit" ]; then
    run_check "PHPUnit" "php artisan test --stop-on-failure 2>&1" "Run 'php artisan test' to see failures"
  fi

  if [ -f "vendor/bin/pint" ]; then
    run_check "Pint" "./vendor/bin/pint --test 2>&1" "Run './vendor/bin/pint' to auto-fix"
  fi
fi

# ── Go ───────────────────────────────────────────────────────
if [ -f "go.mod" ]; then
  echo ""
  echo "  Stack: Go"
  run_check "Go build" "go build ./... 2>&1" "Run 'go build ./...' to see errors"
  run_check "Go vet" "go vet ./... 2>&1" "Run 'go vet ./...' to see issues"
  run_check "Go test" "go test ./... 2>&1" "Run 'go test ./...' to see failures"
fi

# ── Rust ─────────────────────────────────────────────────────
if [ -f "Cargo.toml" ]; then
  echo ""
  echo "  Stack: Rust"
  run_check "Cargo check" "cargo check 2>&1" "Run 'cargo check' to see errors"
  run_check "Cargo test" "cargo test 2>&1" "Run 'cargo test' to see failures"
  run_check "Clippy" "cargo clippy -- -D warnings 2>&1" "Run 'cargo clippy' to see warnings"
fi

# ── Result ───────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ "$CHECKS_RAN" -eq 0 ]; then
  echo "  ⚠ WARNING: No checks ran."
  echo "  Unknown stack or no supported files found."
  echo "  Add your stack checks manually or verify project structure."
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  exit 2
fi

if [ "$FAIL" -eq 0 ]; then
  echo "  ✅ GATE PASSED ($PASS/$CHECKS_RAN checks)"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  exit 0
else
  echo "  ❌ GATE FAILED ($FAIL failed, $PASS passed)"
  echo "  Fix the issues above before shipping."
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  exit 1
fi
