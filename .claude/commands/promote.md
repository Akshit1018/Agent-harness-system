# /promote — Promote Instinct to Global

Elevates a high-confidence project-level instinct to global `~/.claude/` level,
so it applies across ALL future projects.

---

## Usage

```
/promote                            ← show instincts eligible for promotion
/promote [instinct-name]            ← promote specific instinct
```

---

## STEP 1 — Show eligible instincts

```bash
echo "=== Instincts eligible for global promotion ==="
echo "(Confidence 0.8+ and type: workflow|preference|coding-style)"
echo ""

for f in .claude/instincts/*.md; do
  CONFIDENCE=$(grep "confidence:" "$f" 2>/dev/null | awk '{print $2}')
  TYPE=$(grep "^type:" "$f" 2>/dev/null | awk '{print $2}')
  NAME=$(basename "$f" .md)
  
  # Show if high confidence and non-project-specific
  echo "- $NAME (confidence: $CONFIDENCE, type: $TYPE)"
done
```

---

## STEP 2 — Show instinct content

Show the instinct being considered for promotion:

```bash
cat ".claude/instincts/[NAME].md"
```

---

## STEP 3 — Ask human (TYPE 2 — blocking)

Use AskUserQuestion:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PROMOTE TO GLOBAL?
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Instinct: [name]
Confidence: [X]
Observed: [N times]

This will copy to: ~/.claude/instincts/[name].md
It will then apply to ALL future Claude Code sessions.

Type 'promote' to confirm. Anything else = cancel.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## STEP 4 — Execute promotion

```bash
mkdir -p ~/.claude/instincts/
cp ".claude/instincts/[NAME].md" ~/.claude/instincts/
echo "✅ Promoted [name] to ~/.claude/instincts/"
```

---

## Rules

- Only promote instincts with confidence 0.8+
- Never auto-promote — always ask human
- Don't promote project-specific instincts (file paths, project names, domain logic)
- Do promote: coding preferences, debugging techniques, git habits, tool preferences
