# /skill-create — Generate Skills from This Codebase

Analyzes git history and existing patterns to generate project-specific skills.

---

## Usage

```
/skill-create              ← analyze current repo and generate skills
/skill-create --instincts  ← also generate instincts from patterns found
```

---

## STEP 1 — Analyze git history

```bash
echo "=== Git History Analysis ==="

# Recent changes
git log --oneline -20 2>/dev/null || echo "No git history"

# Most frequently changed files
git log --format='' --name-only 2>/dev/null | sort | uniq -c | sort -rn | head -10

# Common commit types
git log --oneline 2>/dev/null | grep -oE "^[a-f0-9]+ (feat|fix|refactor|test|chore)" | awk '{print $2}' | sort | uniq -c | sort -rn
```

---

## STEP 2 — Analyze code patterns

Read CODEBASE_MAP.md and key files to find:

- Repeated patterns (how auth is done, how API responses are structured)
- Common error handling patterns
- Testing conventions used
- Import/export patterns
- Naming conventions

---

## STEP 3 — Generate skill files

For each significant pattern found, create `.claude/skills/[pattern-name]/SKILL.md`:

```markdown
---
name: [pattern-name]
description: [When this skill activates — be specific]
auto-activate: [true/false — true if should load when relevant]
---

# [Pattern Name]

## When to use
[Specific triggers — what situation means this skill is relevant]

## Pattern
[The actual pattern — with code examples from THIS codebase]

## Examples from this project
[Reference actual files where this pattern exists]
[file:line — what the pattern looks like here]

## Anti-patterns in this codebase
[What NOT to do — what has been corrected/changed]
```

---

## STEP 4 — If --instincts: also create instinct files

Create `.claude/instincts/[name].md` for behavioral patterns observed.

---

## STEP 5 — Report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SKILL-CREATE COMPLETE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Git commits analyzed: [N]
Patterns found: [N]
Skills created: [N]

New skills:
- [skill-name]: [description]
- [skill-name]: [description]

These skills will auto-load when relevant context is detected.
Run /instinct-status to see all skills and instincts.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Notes

- Skills are project-specific — stored in `.claude/skills/`
- For team sharing: commit the `.claude/skills/` folder (already in .gitignore exclusion list — update if you want to share)
- Skills load on demand — they don't bloat boot context
