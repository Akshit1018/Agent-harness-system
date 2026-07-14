# /fix-build — Systematic Build Error Resolution

Run when compilation fails, tests won't run, or CI is red.

---

## Usage

```
/fix-build                   ← fix whatever is currently failing
/fix-build "TS2345 error"    ← fix specific error type
```

---

## STEP 1 — Capture the full error

```bash
# Run the failing command and capture complete output
npm run build 2>&1 | head -50
# or: npx tsc --noEmit 2>&1 | head -50
# or: cargo build 2>&1 | head -50
# or: python -m pytest 2>&1 | head -50
```

---

## STEP 2 — Spawn BUILD-ERROR-RESOLVER

```
Spawn BUILD-ERROR-RESOLVER agent:
"Fix this build error: [PASTE FULL ERROR OUTPUT]

Rules:
- Read the full error before touching anything
- Fix root cause, not symptoms
- NEVER use // @ts-ignore or any casts to suppress
- NEVER modify linter/tsconfig to lower strictness
- Max 3 attempts then report to main agent
- Verify fix by running the build command again"
```

---

## STEP 3 — Verify and report

After fix:
```bash
bash scripts/gate.sh
```

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
BUILD FIX RESULT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Error: [original]
Root cause: [what was actually wrong]
Fix: [what changed]
Gate: [✅ passing / ❌ still failing]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

If still failing after 3 attempts → add to STATUS.md Blocked section, escalate.
