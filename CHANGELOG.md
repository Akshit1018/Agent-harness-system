# Changelog

All notable changes to WovLab Operator Harness are documented here.

---

## v3.0.0 — April 2026

### Added
- **Node.js hooks** — cross-platform replacement for bash hooks (Windows/Mac/Linux)
- **Pre-compact hook** — saves STATUS.md + scout briefs before context compression
- **Pre-commit secret scanner** — blocks git commits containing API keys, tokens, passwords
- **Governance capture hook** — audit log of every file Claude touches (`.claude/governance.jsonl`)
- **10 new skills**: frontend-patterns, backend-patterns, laravel-patterns, security-owasp, debugging-systematic, deployment-patterns, karpathy-principles, autoresearch-loop, performance-profiling, code-review-checklist
- **`/autoresearch` command** — Karpathy autonomous improvement loop (metric → iterate → keep/revert)
- **`/predict` command** — 5-expert multi-persona analysis before major decisions
- **`/skill-search` command** — SkillKit marketplace integration (400k+ skills)
- **`/mcp-setup` command** — guided MCP server installation
- **10 MCP server configs** — GitHub, Postgres, Brave Search, Slack, Puppeteer, Memory, Context7, and more
- **PHP rules** (`rules/php/patterns.md`) — strict types, security, PSR-4
- **React/Next.js rules** (`rules/react/patterns.md`) — App Router, hooks, performance
- **Package manager auto-detection** in gate.sh (npm/yarn/pnpm/bun)
- **Auto skill activation** in CLAUDE.md — skills load based on detected project context
- **CONTRIBUTING.md, LICENSE, CHANGELOG.md** for open source release

### Fixed
- `stop.sh` awk extraction: range-pattern overlap → state-machine awk (fence-aware)
- `stop.sh` timestamp collision: minute precision → second precision
- `observations.jsonl` invalid JSON: `grep -c` multiline → `grep | wc -l`
- `gate.sh` counter double-increment: removed from `pass()`/`fail()`
- `gate.sh` shared `/tmp/gate_output` race condition: → `mktemp`
- `gate.sh` pytest exit 5 (no tests collected) treated as failure: → handled as pass
- `pre-tool-use.sh` case-sensitive grep: → `-qiE` flag
- `settings.json` invalid fork bomb rule `Bash(:(){*})`: removed (parser incompatible)
- `DECISIONS.md` template ADR leak in memory files: → code-fence-aware awk
- Orphan agents with no commands: added `/architect`, `/fix-build`, `/cos`, `/db-review`, `/docs`, `/refactor`, `/lang-review`
- `Task(agent_type=...)` phantom API in commands: → real Claude Code agent invocation
- Duplicate Step 2 in `harness-audit.md`: removed
- Ghost brace-expansion directories from packaging: cleaned

### Changed
- `session-start.sh` → `scripts/hooks/session-start.js`
- `stop.sh` → `scripts/hooks/stop.js`
- `pre-tool-use.sh` → `scripts/hooks/pre-tool-use.js`
- Hook paths updated throughout all referencing files
- `${HARNESS_ROOT}` → `${PWD}` in settings.json

---

## v2.0.0 — March 2026

### Added
- 16 specialized agents (10 new over v1): architect, chief-of-staff, database-reviewer, python-reviewer, go-reviewer, refactor-cleaner, build-error-resolver, tdd-guide, e2e-runner, doc-updater
- 28 slash commands (12 new): /plan, /tdd, /code-review, /security-scan, /quality-gate, /e2e, /loop-start, /loop-status, /sessions, /skill-create, /test-coverage, /promote
- 6 skills: api-design, cost-aware-llm-pipeline, tdd-workflow, autonomous-loops, search-first, continuous-learning
- Language-specific rules: TypeScript, Python, Go
- Hook system: session-start, stop, post-edit-ts, post-edit-py, pre-tool-use
- VS Code tasks.json (8 sidebar tasks)
- UNIVERSAL_PROMPT.md (works in any Claude interface)
- STATUS.md backup/restore system
- /activate command (mid-session harness re-injection)
- /env-check command (environment self-survey)
- context-monitor.sh (bash prompt context % indicator)

### Fixed
- stop.sh empty template bug: → real git + STATUS data capture
- Scout brief Quality field validation
- STATUS.md as single point of failure: → backup system

---

## v1.3.0 — March 2026

### Added
- Rolling scout pipeline (SCOUT-1 for N+1, SCOUT-2 for N+2)
- Atomic .tmp → .md brief rename pattern
- 3-tier human checkpoint system (non-blocking / blocking / wait-forever)
- End-of-project 4-agent audit pipeline (AUDITOR + SENTINEL + STRATEGIST + ACCOUNTANT + COMPILER)
- CODEBASE_MAP.md generation
- Sharp Edges detection (auth/, payment/, security/ folders)
- gate.sh multi-stack quality gate (Node/Python/PHP/Go/Rust)

---

## v1.0.0 — March 2026

Initial release. Basic pipeline with STATUS.md state machine, /scan, /ship, /audit commands.
