---
name: continuous-learning
description: Instinct-based learning system. Activates when reviewing session memory, configuring learning system, or running /evolve. Automatically captures patterns from Claude Code sessions via Stop hook and evolves them into reusable instincts.
version: 2.0.0
---

# Continuous Learning v2 — Instinct-Based Architecture

## What this skill does

Every session, the Stop hook captures observations. A background Haiku agent analyzes patterns.
Over time, these become "instincts" — atomic reusable behaviors with confidence scores.

## Architecture

```
Session runs
    ↓
Stop hook fires → writes session-summary.md + appends to observations.jsonl
    ↓
Background Haiku agent reads observations → detects patterns
    ↓  
Patterns with confidence > 0.6 → become instinct files (.claude/instincts/)
    ↓
/evolve clusters related instincts → can promote to CLAUDE.md
    ↓
Next session: SessionStart hook reads memory files → injects context
```

## Hook configuration (already in settings.json)

```json
"Stop": [{"matcher": "*", "hooks": [{"command": "node scripts/hooks/stop.js"}]}]
"SessionStart": [{"matcher": "*", "hooks": [{"command": "node scripts/hooks/session-start.js"}]}]
```

## Enable strict learning mode

For maximum learning (all observations captured):
```bash
export HARNESS_HOOK_PROFILE=strict
```

Profiles:
- `minimal` — hooks disabled (no learning, fast)
- `standard` — session summaries only (default)
- `strict` — full JSONL observations + instinct extraction

## Commands

```
/instinct-status   → view all learned instincts + session memory
/evolve            → cluster sessions into instincts
```

## Patterns detected automatically

- `error_resolution` — bugs discovered and fixed
- `user_corrections` — when human corrected Claude's approach
- `workarounds` — non-obvious solutions found through trial
- `debugging_techniques` — how specific issues were diagnosed
- `project_specific` — codebase-specific patterns

## Ignored patterns

- Simple typos
- One-time fixes
- External API issues (outside this codebase)
- Single-session observations (must appear 2+ times)

## Privacy

- Raw observations stay local in `.claude/observations.jsonl`
- Instinct files (`.claude/instincts/*.md`) contain patterns only — no code, no conversation
- Nothing is sent externally
- You control what gets promoted to CLAUDE.md

## Where data lives

```
.claude/
  memory/           ← Session summaries (one per session, last 10 kept)
  observations.jsonl ← Raw event log (strict mode only)
  instincts/         ← Compiled patterns (created by /evolve)
```
