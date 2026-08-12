# CODEBASE MAP
Last updated: 2026-08-12

## Structure
- `CLAUDE.md` — operator harness boot + after-task protocol
- `UNIVERSAL_PROMPT.md` — base prompt contract for agents
- `DECISIONS.md` — ADR log (template + example only)
- `INTEGRATION_TEST.md` — live behavioral test script (still v2-flavored)
- `rules/` — stack rules (common, TS, Python, Go, PHP, React)
- `scripts/gate.sh` — quality gate (exit 2 = no stack checks)
- `scripts/context-monitor.sh` — context usage helper
- `scripts/hooks/*.js` — v3 Node hooks (session-start, stop, pre-tool-use, pre-compact, secrets, governance)
- `.claude/settings.json` — Claude Code hooks + permissions
- `.claude/agents/` — 16 agent definitions
- `.claude/commands/` — 32 slash commands
- `.claude/skills/` — 16 skills
- `.claude/hooks/*.sh` — legacy bash hooks (superseded by Node)

## Key Patterns
- Orchestrator-style agent prompts + commands, not an app runtime
- Hooks in Node (CommonJS) under `scripts/hooks/`; settings point at `${PWD}/scripts/hooks/*.js`
- Gate auto-detects app stacks; this repo alone triggers "no checks ran"

## Environment
- Runtime: Node.js (hooks), bash (gate/monitor)
- Framework: Claude Code harness (docs + config)
- Database: none
- Tests: `INTEGRATION_TEST.md` (manual); no automated hook tests

## Entry Points
- Dev: open in Claude Code; boot reads `STATUS.md`
- Build: n/a (config/docs package)
- Test: follow `INTEGRATION_TEST.md`; `bash scripts/gate.sh`

## Sharp Edges
- None (no auth/payment/api app modules)
