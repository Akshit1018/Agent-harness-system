# /refactor — Dead Code Cleanup & Refactoring

Run after feature sprints, or when codebase has grown messy.

---

## Usage

```
/refactor              ← full codebase cleanup
/refactor src/auth/    ← specific module
/refactor --dead       ← dead code only (safest)
/refactor --dupe       ← duplication only
```

---

## STEP 1 — Baseline: run tests first

```bash
npm test 2>&1 | tail -5   # save baseline pass count
```

Tests must pass BEFORE and AFTER. No exceptions.

---

## STEP 2 — Spawn REFACTOR-CLEANER

```
Spawn REFACTOR-CLEANER agent:
"Refactor scope: [SCOPE or 'full codebase']
[--dead flag: dead code removal only]
[--dupe flag: deduplication only]

Order:
1. Remove dead code (unused exports, unreachable code)
2. Remove commented-out code blocks
3. Remove console.log / debug prints
4. Extract duplicate code (>10 lines identical)
5. Split functions over 50 lines
6. Simplify complex conditionals

Rules:
- Run tests before starting (baseline)
- Make small commits after each type of change
- Run tests after EACH type — stay green
- Behavior must not change
- NEVER change logic while cleaning — separate PRs

Report findings to .reports/refactor.md"
```

---

## STEP 3 — Verify baseline maintained

```bash
npm test 2>&1 | tail -5   # must match baseline
```

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
REFACTOR COMPLETE
Lines removed: [N]
Dead code: [N items]
Duplication: [N consolidated]
Tests: [N/N — matches baseline ✅]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
