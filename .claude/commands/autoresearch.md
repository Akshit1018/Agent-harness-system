# /autoresearch — Autonomous Improvement Loop
# Based on Karpathy autoresearch pattern (42k stars)

Run an autonomous improvement loop. Claude makes one change, verifies metric, keeps if better, reverts if worse. Repeats until goal met or max iterations hit.

---

## Usage

```
/autoresearch
Goal: [what you want to improve — be specific]
Scope: [files/folders Claude can change]  
Metric: [what to measure — must be a number]
Verify: [command that outputs the score]
Max: [number of iterations, default 20]
```

## Quick Examples

```
/autoresearch
Goal: Raise test coverage from 68% to 85%
Scope: tests/ directory only
Metric: coverage % 
Verify: npm test -- --coverage 2>&1 | grep "All files"
Max: 30
```

```
/autoresearch
Goal: Reduce page load time under 2s
Scope: src/components/ and src/pages/
Metric: Lighthouse performance score
Verify: npx lighthouse http://localhost:3000 --output json | jq '.categories.performance.score'
Max: 15
```

---

## EXECUTION

First, read skill:
```
Read .claude/skills/autoresearch-loop/SKILL.md
```

Then:

1. **Baseline**: Run verify command → record score = X
2. **Git check**: Ensure clean working tree (`git status`)
3. **Loop** (up to Max iterations):
   - Read `.autoresearch-log.md` to learn from previous attempts
   - Decide: ONE change most likely to improve metric
   - Make change (Scope files only)
   - `git add -A && git commit -m "autoresearch: [description]"`
   - Run verify → get new score Y
   - Y > X: log success, update X = Y, continue
   - Y <= X: `git revert HEAD --no-edit`, log failure, try different approach
   - Append to `.autoresearch-log.md`
4. **Stop**: goal reached OR max iterations OR user interrupts
5. **Report**: total iterations, improvement, top 3 successful changes

Type `/autoresearch:stop` to stop the loop at any time.
