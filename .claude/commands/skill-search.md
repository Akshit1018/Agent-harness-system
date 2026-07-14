# /skill-search — Search & Install Skills from Marketplace
# Integrates with SkillKit (400k+ skills across all AI agents)

---

## Usage

```
/skill-search "topic"
/skill-search "react hooks"
/skill-search "postgres optimization"
/skill-search "stripe payments"
```

---

## STEP 1 — Check local skills first

```bash
ls .claude/skills/
ls ~/.claude/skills/ 2>/dev/null
```

If relevant skill exists locally → load and use it. Done.

---

## STEP 2 — Search SkillKit marketplace

```bash
# Check if skillkit is installed
npx skillkit@latest --version 2>/dev/null || echo "NOT_INSTALLED"
```

If installed:
```bash
npx skillkit@latest search "[QUERY]"
```

If not installed, show this message:
```
SkillKit not installed. To access 400k+ skills:

  npx skillkit@latest init          # setup once
  npx skillkit@latest search "[query]"  # find skills
  npx skillkit@latest install [skill]   # install

Or install globally:
  npm install -g skillkit
```

---

## STEP 3 — Install and use found skill

```bash
npx skillkit@latest install [skill-name]
```

Then read the installed skill and apply it to the current task.

---

## STEP 4 — Generate custom skill (if nothing found)

If no existing skill matches:

```bash
npx skillkit@latest generate
# Interactive wizard:
# - What domain? [describe the task]
# - What's the context? [project type]
# - Generate from: codebase patterns / documentation / marketplace
```

This creates a custom SKILL.md in `.claude/skills/` tailored to your project.

---

## Local Skill Creation (without SkillKit)

If you prefer not to use SkillKit, create skill manually:

```bash
mkdir -p .claude/skills/[skill-name]
cat > .claude/skills/[skill-name]/SKILL.md << 'EOF'
# [Skill Name]
## Load when: [trigger conditions]

[Your skill content here]
EOF
```

Skills added to `.claude/skills/` are available in this project only.
Skills added to `~/.claude/skills/` are available in ALL projects.
