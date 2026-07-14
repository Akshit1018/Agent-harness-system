# Autoresearch Loop — Autonomous Improvement
## Load when: /autoresearch command used, or need to iteratively improve anything measurable
## Inspired by: Karpathy autoresearch (42k stars) + uditgoenka/autoresearch adaptation

---

## What This Is

Karpathy's insight: LLMs are exceptional at looping toward a goal when given:
1. A measurable metric
2. One file to change
3. Fast verification command
4. Git as memory (commit → revert on regression)

Result: 100 improvement attempts overnight, unattended.

**Works on anything with a number:**
- Test coverage (from 72% to 90%)
- Performance benchmark (faster by X%)
- Code quality score
- Bundle size reduction
- Lighthouse score improvement
- API response time

---

## The Loop

```
LOOP forever (or N times):
1. Read current state + git log + results log
2. Decide: what ONE change is most likely to improve the metric?
3. Make that one change
4. Git commit (snapshot before verification)
5. Run verification command → get score
6. Score improved? → keep commit, log success
   Score same/worse? → git revert, log failure
7. Log: what tried, what happened, what to try next
8. Repeat — never stop until interrupted or N iterations done
```

---

## Usage

```
/autoresearch
Goal: [what you want to improve]
Scope: [which files can be changed]
Metric: [what command gives you a number]
Verify: [command to run — must output a parseable score]
Max iterations: [20 by default]
```

### Examples

```
/autoresearch
Goal: Increase test coverage from 68% to 85%
Scope: src/**/*.ts (test files only)
Metric: coverage % from npm test -- --coverage
Verify: npm test -- --coverage 2>&1 | grep "All files" | awk '{print $10}'
Max iterations: 30
```

```
/autoresearch
Goal: Reduce bundle size below 200KB
Scope: src/ (source files, not package.json)
Metric: build size in KB
Verify: npm run build 2>&1 && du -sk dist/ | awk '{print $1}'
Max iterations: 20
```

```
/autoresearch
Goal: All API endpoints respond under 200ms
Scope: src/api/ routes and middleware
Metric: p95 response time in ms
Verify: npm run benchmark 2>&1 | grep "p95" | awk '{print $2}'
Max iterations: 15
```

---

## How to Execute

```
STEP 1: Establish baseline
  Run: [Verify command]
  Record: baseline score = X
  Git: ensure clean working tree

STEP 2: Start improvement loop
  Each iteration:
  
  a) Read: git log --oneline -10, .autoresearch-log.md
  b) Decide: what single change is most likely to improve [Metric]?
     Think: what hasn't been tried? what worked before?
  c) Change: edit ONE file or ONE function
  d) Commit: git add -A && git commit -m "autoresearch: [what you tried]"
  e) Verify: run [Verify command] → get new score
  f) Compare:
     - Improved: log success, keep going
     - Same/Worse: git revert HEAD --no-edit, log failure
  g) Update .autoresearch-log.md

STEP 3: Log format
  Append to .autoresearch-log.md:
  ## Iteration N — [timestamp]
  - Tried: [what change]
  - Score: [before] → [after]
  - Result: KEPT / REVERTED
  - Next hypothesis: [what might work next]

STEP 4: Stop when
  - Goal reached (score above target)
  - Max iterations hit
  - 5 consecutive failures on same approach (pivot strategy)
  - User interrupts
```

---

## Guard Rails

- **One change per iteration** — never change 2 things at once
- **Git commit before verify** — always, allows clean revert
- **Idempotent verify command** — must be reliable, same input = same output
- **Scope boundary** — never touch files outside declared scope
- **Log everything** — failed attempts are valuable data

---

## Multi-Persona Preview (before starting)

Before running the loop, run this quick analysis:

```
"Give me 5 expert perspectives on improving [Goal]:
1. Performance Engineer: what bottlenecks do you see?
2. Architect: what structural changes would help most?
3. Security Analyst: any safety concerns with automated changes?
4. Devil's Advocate: why might this approach fail?
5. Pragmatist: what's the lowest-effort highest-impact change?

Then rank: which hypothesis should we try FIRST?"
```
