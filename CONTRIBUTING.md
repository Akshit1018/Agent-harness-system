# Contributing to WovLab Operator Harness

Thank you for your interest in contributing. This project is built by developers, for developers — every improvement makes autonomous Claude Code sessions better for everyone.

---

## What We Welcome

- **New skills** — domain knowledge files (SKILL.md) for frameworks, languages, workflows
- **New agents** — specialized subagents for tasks not yet covered
- **Bug fixes** — especially cross-platform issues (Windows/Mac/Linux)
- **Hook improvements** — better session persistence, security, quality checks
- **New commands** — slash commands for common development workflows
- **Documentation** — clearer guides, examples, translations

---

## Quick Contribution (Skills & Agents)

The easiest way to contribute is adding a new skill or agent.

### Add a Skill

```bash
# Fork and clone the repo
git clone https://github.com/WovLab/operator-harness.git
cd operator-harness

# Create skill folder
mkdir -p .claude/skills/your-skill-name

# Write the skill
cat > .claude/skills/your-skill-name/SKILL.md << 'EOF'
# Your Skill Name
## Load when: [trigger conditions — be specific]

[Your skill content — patterns, examples, checklists]
EOF
```

**Skill format rules:**
- Start with `# Skill Name` and `## Load when:` trigger
- Include real code examples, not pseudocode
- Cover: patterns to follow, anti-patterns to avoid, checklist items
- Under 500 lines — focused beats comprehensive

### Add an Agent

```markdown
---
name: your-agent-name
description: What it does and when to use it
tools: Read, Grep, Glob, Bash
model: sonnet
---

You are [AGENT NAME]. Your one job: [clear single responsibility].

## Steps
[numbered steps]

## Hard rules
[non-negotiable constraints]
```

---

## Development Setup

```bash
git clone https://github.com/WovLab/operator-harness.git
cd operator-harness

# Install harness into a test project
mkdir -p ~/test-project
cp -r . ~/test-project/
chmod +x ~/test-project/scripts/gate.sh

# Test gate.sh
cd ~/test-project
bash scripts/gate.sh

# Test Node.js hooks syntax
node --check scripts/hooks/session-start.js
node --check scripts/hooks/stop.js
node --check scripts/hooks/pre-tool-use.js
node --check scripts/hooks/pre-compact.js
node --check scripts/hooks/pre-commit-secrets.js
node --check scripts/hooks/governance-capture.js
```

---

## Pull Request Guidelines

1. **One thing per PR** — skill, agent, bug fix, or feature — not all at once
2. **Test it** — run the harness on a real project with your change
3. **Follow existing patterns** — look at similar existing files first
4. **Include description** — what does this add and why is it useful?
5. **No breaking changes** without discussion in an issue first

### PR Title Format
```
feat: add [skill/agent/command name]
fix: [what was broken and how it's fixed]
docs: [what was updated]
refactor: [what changed and why]
```

---

## Filing Issues

**Bug report:** Include OS, Claude Code version, what you did, what happened, what you expected.

**Feature request:** Describe the workflow gap — what task is currently hard or impossible?

**Question:** Check existing issues and README first — if still stuck, open a discussion.

---

## Code of Conduct

Be respectful. Be constructive. Assume good intent.
Focus on the code, not the person.
Everyone was a beginner once.

---

## Credits

Contributors are listed in [CHANGELOG.md](CHANGELOG.md).
