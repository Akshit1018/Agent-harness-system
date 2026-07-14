# /scan — Project Scanner

Run when STATUS.md does not exist, or user says "scan" / "start fresh".

---

## STEP 1 — Detect project (exclude harness files)

```bash
find . -type f \
  -not -path '*/.git/*' \
  -not -path '*/node_modules/*' \
  -not -path '*/.scout/*' \
  -not -path '*/.reports/*' \
  -not -path '*/.claude/*' \
  -not -path '*/scripts/gate.sh' \
  -not -name 'CLAUDE.md' \
  -not -name 'DECISIONS.md' \
  -not -name 'CODEBASE_MAP.md' \
  -not -name 'README.md' \
  -not -name '.gitignore' \
  | head -100
```

Detect stack from files. Read key files to confirm. Never assume.

---

## STEP 2 — Build CODEBASE_MAP.md

```bash
find . -type f \
  -not -path '*/node_modules/*' \
  -not -path '*/.git/*' \
  -not -path '*/dist/*' \
  -not -path '*/.next/*' \
  -not -path '*/.scout/*' \
  -not -path '*/.claude/*' \
  -not -name 'CLAUDE.md' \
  -not -name 'README.md' \
  | head -100
```

Write CODEBASE_MAP.md:
```markdown
# CODEBASE MAP
Last updated: [timestamp]

## Structure
[file tree with one-line description per file]

## Key Patterns
[2-3 patterns: auth approach, API format, naming conventions]

## Environment
[runtime, framework, database, test framework]

## Entry Points
- Dev: [command]
- Build: [command]
- Test: [command]
```

---

## STEP 3 — Analyze and generate plan

Find: what exists, what's broken, what's missing, what the goal is.
Generate 5-10 tasks. Order: blockers first, then features, then polish.

---

## STEP 4 — Output dual-language plan (human + technical)

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PROJECT SCANNED: [Project Name]
Stack: [stack] | Files: [N] | Issues: [N]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

PLAN — [N] tasks (~[X] hours total)

1. [Plain language — what this fixes for the user]
   Technical: [what changes]
   Time: ~[X min/hr]

2. [Plain language]
   Technical: [details]
   Time: ~[X]

[... all tasks ...]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Full plan saved in STATUS.md

Type "ok" or "start" to begin.
Type "change [number]: [new instruction]" to modify.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## STEP 5 — Create STATUS.md fresh (no template — real content)

```markdown
# PROJECT STATUS
Last updated: [actual timestamp]

## Project
Type: [actual detected type]
Stack: [actual stack]
Entry: [actual entry command]
Goal: [one sentence — what we are building or fixing]

## Progress

### ✅ Done
[empty — nothing done yet]

### ▶ NOW
[Task 1 description]

### 📋 Queue
- [ ] [Task 2]
- [ ] [Task 3]
- [ ] [Task 4]
[... rest of tasks ...]

## Human Checkpoints
- [ ] Plan approved
- [ ] Ship approved

## ⚠ Blocked
[empty]

## Scout Briefs
- Task 2: not started yet
- Task 3: not started yet

## Last Session
[today's date] — /scan completed — Start Task 1 after approval
```

---

## STEP 5B — Detect sharp edges → suggest local CLAUDE.md files

After plan generation, scan for complex or sensitive modules:

```bash
find . -type d \( \
  -name "auth" -o -name "authentication" \
  -o -name "payment" -o -name "payments" \
  -o -name "infra" -o -name "infrastructure" \
  -o -name "database" -o -name "db" -o -name "migrations" \
  -o -name "security" -o -name "api" -o -name "admin" \
\) -not -path '*/node_modules/*' -not -path '*/.git/*'
```

If sensitive directories found → create a local CLAUDE.md inside each:

```markdown
# [Module Name] — Local Context

## What this module does
[One sentence]

## Rules — Never break these
- [e.g. "Always validate JWT before any DB query"]
- [e.g. "Never log raw payment data"]

## Key files
- [file] → [what it does]

## ADRs that apply here
- ADR-[N]: [title] — see DECISIONS.md
```

Keep these SHORT. Only what's unique and critical to that module.
Add created paths to CODEBASE_MAP.md under "Sharp Edges".

---

## STEP 6 — Wait for approval (TYPE 2 — blocking)

Use AskUserQuestion:
"Plan ready. [N] tasks, ~[X] hours. Type 'ok' to start, or 'change [number]: [instruction]' to modify anything."

Human says ok/start → proceed.
Human modifies → update STATUS.md queue, re-show changed tasks, ask again.

---

## STEP 7 — After approval: spawn scouts, start Task 1

```
Spawn SCOUT-1 (background): "Research task 2: [description]. 
  Read CODEBASE_MAP.md. Write brief to .scout/task-2-brief.md"

Spawn SCOUT-2 (background): "Research task 3: [description].
  Read CODEBASE_MAP.md. Write brief to .scout/task-3-brief.md"
```

Start Task 1 immediately. Scouts run in background while you work.

---

## STATUS.md health rules (enforce always)

**Size limit:** STATUS.md must stay under 50 lines.

After every task, if STATUS.md exceeds 50 lines:
```bash
wc -l STATUS.md
```

If over 50 → compact immediately:
- Move completed tasks from ✅ Done to a one-line summary: `✅ Completed [N] tasks — [brief summary]`
- Remove stale scout brief entries
- Keep: NOW section, Queue section, Blocked section, last 3 Done items only

**Why:** STATUS.md is loaded every session boot. Bloated STATUS = wasted context = degraded performance.

**Backup location:** `.claude/status-backups/` — written by stop hook after every session.
If STATUS.md is lost or corrupted: `ls -t .claude/status-backups/ | head -1` → restore latest.
