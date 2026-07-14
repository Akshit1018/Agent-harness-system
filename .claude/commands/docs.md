# /docs — Sync Documentation with Code

Run after implementing features, changing APIs, or when README feels stale.

---

## Usage

```
/docs          ← sync all docs
/docs README   ← just README.md
/docs api      ← just API documentation
```

---

## Spawn DOC-UPDATER (model: haiku — fast, mostly reading)

```
Spawn DOC-UPDATER agent:
"Sync documentation with code. Scope: [SCOPE or 'all']

Check and fix:
- README.md: installation steps, commands, env vars, API examples
- API docs: endpoints, request/response schemas, error codes
- Code comments/JSDoc: match current function signatures
- DECISIONS.md: any ADRs that are now deprecated/superseded?

Rules:
- Docs follow code — never change code to match docs
- Flag but don't fix: things needing human decision
- Don't touch STATUS.md or DECISIONS.md ADR entries

Write report to .reports/docs-sync.md
End with DONE"
```

---

## Results

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DOCS SYNC COMPLETE
Files updated: [N]
Discrepancies fixed: [N]
Needs human: [N]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
