# /quality-gate — Run Full Quality Gate

Comprehensive quality check. More thorough than gate.sh alone.

---

## Usage

```
/quality-gate           ← standard check
/quality-gate --strict  ← strict check (includes e2e, coverage, security)
```

---

## STEP 1 — gate.sh (base checks)

```bash
bash scripts/gate.sh
```

Gate fails → fix before continuing.

---

## STEP 2 — Additional checks

```bash
echo "=== Additional Quality Checks ==="

# Check for console.logs
CONSOLE_LOGS=$(grep -rn "console\.log\|print(" src/ --include="*.ts" --include="*.js" --include="*.py" 2>/dev/null | wc -l)
echo "Console/debug logs: $CONSOLE_LOGS"

# Check for TODO/FIXME
TODOS=$(grep -rn "TODO\|FIXME\|HACK" src/ 2>/dev/null | wc -l)
echo "TODOs/FIXMEs: $TODOS"

# Check for hardcoded secrets (quick scan)
SECRETS=$(grep -rn "api_key\s*=\s*['\"].\|password\s*=\s*['\"].\|secret\s*=\s*['\"]." src/ 2>/dev/null | grep -v "example\|test\|spec" | wc -l)
echo "Potential hardcoded secrets: $SECRETS"

# Git status
echo ""
echo "=== Git Status ==="
git status --short 2>/dev/null | head -20

# Uncommitted files count
UNCOMMITTED=$(git status --short 2>/dev/null | wc -l)
echo "Uncommitted changes: $UNCOMMITTED files"
```

---

## STEP 3 — If --strict: run coverage + e2e

```bash
# Coverage check
npm test -- --coverage 2>&1 | grep -E "All files|Branches|Functions|Lines" | head -5

# E2E (headless)
npx playwright test --reporter=list 2>&1 | tail -10
```

---

## STEP 4 — Final verdict

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
QUALITY GATE RESULT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Gate checks:    [✅ pass / ❌ fail]
Console logs:   [N found]
TODOs:          [N found]
Secrets scan:   [✅ clean / ⚠ check needed]
Coverage:       [X%] (if --strict)
E2E:            [N/N passing] (if --strict)

Overall: [✅ READY TO SHIP / ⚠ CLEAN UP FIRST / ❌ BLOCKED]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
