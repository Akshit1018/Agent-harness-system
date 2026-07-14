# Systematic Debugging — 4-Phase Root Cause Process
## Load when: something is broken, tests failing, unexpected behavior, production issue
## Inspired by: Superpowers systematic-debugging skill

---

## The 4 Phases

### Phase 1 — OBSERVE (don't touch code yet)
```
1. Read the full error message — every word
2. Find the FIRST error (not the cascade)
3. Note: what changed recently? (git log --oneline -10)
4. Reproduce: can you reliably trigger it?
5. Scope: is it always broken, or only sometimes?

Output: "The root error is [X] at [Y]. It started after [Z change]."
```

### Phase 2 — HYPOTHESIZE
```
1. List 3 possible causes (not 1, not 10 — exactly 3)
2. Rank by probability
3. Identify: what would prove/disprove each?

Output: 
  H1 (most likely): [hypothesis] — test by: [specific check]
  H2: [hypothesis] — test by: [specific check]
  H3: [hypothesis] — test by: [specific check]
```

### Phase 3 — TEST HYPOTHESES (one at a time)
```
1. Test H1 first
2. Add targeted logging/debugging — not random print statements
3. Run minimal reproduction case
4. Did it confirm or deny H1?
   - Confirmed: move to Phase 4
   - Denied: update understanding, test H2
   
Key: change ONE thing per test. Don't shotgun fix.
```

### Phase 4 — FIX + VERIFY
```
1. Fix the ROOT CAUSE — not the symptom
2. Write a test that would have caught this
3. Verify: run full test suite (not just the failing test)
4. Check: are there similar bugs elsewhere? (grep for pattern)
5. Document: what was wrong and why, in a comment or ADR
```

---

## Common Debugging Patterns

### "It works locally but not in production"
```
Checklist:
□ Environment variables different?
□ Database state different? (migration not run?)
□ File permissions?
□ Node/Python/PHP version different?
□ Missing .env values?
□ CORS or network policy?
→ Add: explicit env var logging at startup
```

### "It worked yesterday, broken today"
```
git log --oneline --since="yesterday" -- [affected file]
git bisect start
git bisect bad HEAD
git bisect good [last known good commit]
# Git will binary search for the breaking commit
```

### "Random failures / flaky test"
```
Causes: race condition, shared state, time dependency, random seed
Fix checklist:
□ Is test order dependent? (run in random order)
□ Does it use Date.now() or Math.random()? (mock them)
□ Async: are all promises awaited?
□ Shared state: does each test clean up after itself?
```

### "Performance degradation"
```
Profile FIRST — don't optimize blindly
Node.js: --prof flag, clinic.js
Python: cProfile, line_profiler
PHP: Blackfire, Xdebug profiler
SQL: EXPLAIN ANALYZE on slow queries

Find: what takes >80% of time?
Fix: that ONE thing first
```

---

## Logging Strategy

```typescript
// Add structured logging at entry + exit points
logger.debug('Processing order', { orderId, userId, amount });
// ... processing ...
logger.debug('Order processed', { orderId, duration: Date.now() - start });

// Log inputs + outputs for functions that are misbehaving
// Remove after fix — don't leave debug logs in

// Never log: passwords, tokens, PII, card numbers
```

---

## Root Cause Tracing

```
When error is deep in a call stack:
1. Start from the error location
2. Ask: "what called this?"
3. Go up ONE level, check inputs
4. Ask: "are these inputs correct?"
5. Repeat until you find where wrong data was introduced
6. THAT is the root cause — not where it blew up
```

---

## What NOT to Do

```
❌ Fix symptoms without understanding root cause
❌ Add more code to work around a bug
❌ Comment out failing tests
❌ Use try/catch to swallow errors silently
❌ Change 3 things at once to "see if one fixes it"
❌ Deploy a fix without a test that catches regression
```
