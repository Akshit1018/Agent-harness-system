# Security Rules — Always Follow

These rules apply to ALL projects, ALL stacks, ALL sessions.
No exceptions. Not even for "quick tests" or "internal tools".

---

## Secrets & Credentials

- **NEVER** hardcode API keys, passwords, tokens, connection strings in source
- Always use environment variables: `process.env.KEY`, `os.environ['KEY']`, `$_ENV['KEY']`
- Always add `.env` to `.gitignore`
- Provide `.env.example` with dummy values showing required vars
- If a secret is committed to git: rotate it immediately, then remove from history

## Authentication

- Validate JWT/session tokens on EVERY protected route — no exceptions
- Never trust client-supplied user IDs for ownership checks — always verify against authenticated user
- Implement rate limiting on auth endpoints (login, register, reset)
- Session tokens must have expiry — never create indefinite sessions
- Use bcrypt/argon2 for password hashing — never MD5/SHA1

## Input Handling

- Validate ALL user inputs server-side — client validation is UX, not security
- Use parameterized queries / ORM — never string concatenate SQL
- Sanitize user content before rendering in HTML (XSS prevention)
- Validate file uploads: check MIME type AND extension, scan for malicious content

## Dependencies

- Do not add packages with known CVEs
- Prefer packages with active maintenance (commits in last 6 months)
- Lock versions in production — avoid `*` or `latest` ranges
- Audit before adding: check npm audit / pip-audit / composer audit

## Error Handling

- Never expose stack traces in production responses
- Never log passwords, tokens, or PII
- Return generic error messages to users; log details internally
- Always handle auth errors consistently (same response for "user not found" vs "wrong password")

## Agent-specific rules (Claude Code)

- If you find a secret in the codebase: STOP, report as Critical, do not continue until rotated
- Never write secrets to files, logs, or STATUS.md
- When generating example code: use `process.env.KEY` not actual values
