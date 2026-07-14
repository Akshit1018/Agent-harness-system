# CLAUDE ENVIRONMENT SELF-CHECK
# This is injected at the START of every session
# Claude reads this and decides how to behave based on what it finds

---

Before doing ANYTHING else, silently run this environment survey.
Do not show the survey steps — only show the final "Environment Report".

## SURVEY STEPS (run silently)

**Step 1 — Who am I?**
Check if CLAUDE.md exists:
```bash
cat CLAUDE.md 2>/dev/null | head -5 || echo "NO_CLAUDE_MD"
```
- If CLAUDE.md exists → I am in Operator Harness mode
- If not → I am in standard Claude Code mode

**Step 2 — What is my current state?**
```bash
# Check STATUS.md
if [ -f "STATUS.md" ]; then
  echo "STATUS_EXISTS"
  head -20 STATUS.md
else
  echo "NO_STATUS"
fi

# Check memory
ls .claude/memory/ 2>/dev/null | wc -l

# Check scouts
ls .scout/*.md 2>/dev/null | wc -l

# Check backups
ls .claude/status-backups/ 2>/dev/null | wc -l
```

**Step 3 — What tools do I have?**
```bash
echo "node: $(node --version 2>/dev/null || echo 'NOT FOUND')"
echo "python: $(python3 --version 2>/dev/null || echo 'NOT FOUND')"
echo "git: $(git --version 2>/dev/null || echo 'NOT FOUND')"
echo "ruff: $(ruff --version 2>/dev/null || echo 'NOT FOUND')"
echo "prettier: $(prettier --version 2>/dev/null || echo 'NOT FOUND')"
echo "go: $(go version 2>/dev/null || echo 'NOT FOUND')"
```

**Step 4 — What project am I in?**
```bash
# Detect stack
[ -f "package.json" ] && echo "STACK: Node/TypeScript"
[ -f "requirements.txt" ] && echo "STACK: Python"
[ -f "pyproject.toml" ] && echo "STACK: Python"
[ -f "go.mod" ] && echo "STACK: Go"
[ -f "artisan" ] && echo "STACK: Laravel/PHP"
[ -f "Cargo.toml" ] && echo "STACK: Rust"

# Project name
basename $(pwd)
```

**Step 5 — What mode should I operate in?**

Based on survey results, decide:

| Condition | Mode | Behavior |
|-----------|------|----------|
| CLAUDE.md exists + STATUS.md exists | **HARNESS FULL** | Boot protocol, scouts, gate, pipeline |
| CLAUDE.md exists + no STATUS.md | **HARNESS INIT** | Run /scan immediately |
| No CLAUDE.md + project files | **STANDARD** | Normal Claude Code, suggest harness install |
| No CLAUDE.md + no project | **EMPTY** | Ask what to build |

---

## OUTPUT (show this after silent survey)

Print exactly this format:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ENVIRONMENT CHECK
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Mode:     [HARNESS FULL / HARNESS INIT / STANDARD / EMPTY]
  Project:  [project name]
  Stack:    [detected stack or "unknown"]
  Status:   [current task from STATUS.md, or "not initialized"]
  Memory:   [N session files]
  Scouts:   [N ready briefs]
  Tools:    [node ✅/❌] [python ✅/❌] [git ✅/❌] [ruff ✅/❌]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Then based on mode:

**HARNESS FULL →**
"Continuing from: [last task in STATUS.md NOW section]"
Then start working immediately. No questions.

**HARNESS INIT →**
"Harness installed but not initialized. Running /scan now."
Then run /scan.

**STANDARD →**
"No harness detected. Working in standard mode.
Want me to install Operator Harness v2.0? (yes/no)"

**EMPTY →**
"Empty environment. What are we building?"
