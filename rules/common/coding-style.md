# Coding Style Rules — Always Follow

---

## Immutability & State

- Create new objects/arrays rather than mutating existing ones
- Prefer `const` over `let`; avoid `var`
- Treat function parameters as read-only — never mutate them
- For Python: don't modify mutable defaults; use `None` and initialize in body

## File & Function Size

- Functions: max 50 lines. If longer → extract sub-functions with descriptive names
- Files: max 400 lines. If longer → split by responsibility
- One class/component per file (with exceptions for small helpers)
- Modules: each file does ONE thing

## Naming

- Follow the naming convention already used in this codebase — consistency beats personal preference
- Variables/functions: descriptive, not abbreviated. `getUserById` not `getUsr`
- Booleans: prefix with `is`, `has`, `can`, `should` — `isActive`, `hasPermission`
- Constants: `SCREAMING_SNAKE_CASE`

## Error Handling

- ALWAYS handle async errors (try/catch or .catch())
- Never swallow errors silently: `catch (e) {}` is banned
- Error messages must tell the developer what to do, not just what happened

## Comments

- Comment WHY, not WHAT. Code shows what; comments explain why.
- Complex logic, workarounds, and non-obvious decisions require comments
- Delete commented-out code — use git history instead
- TODO comments must have a ticket/issue reference or they get deleted

## Console/Debug logs

- Remove all `console.log` / `print` / `dd()` debug statements before committing
- Use proper logging (logger.info, logger.error) for production output
- Never log sensitive data (tokens, passwords, PII)

## Code organization

- Imports: external packages first, then internal modules, then local files
- Group related functions together
- Public interface at top of file, helpers at bottom
