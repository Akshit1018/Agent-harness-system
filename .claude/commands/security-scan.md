# /security-scan — Run Security Audit

Run before any production deployment. Mandatory for auth, payment, or API changes.

---

## Usage

```
/security-scan           ← full codebase scan
/security-scan src/auth/ ← targeted scan on specific module
```

---

## STEP 1 — Invoke SECURITY-REVIEWER agent (opus — no shortcuts on security)

Use the `security-reviewer` agent (`.claude/agents/security-reviewer.md`) with this prompt:
```
Security scan: [SCOPE]

Run full OWASP Top 10 checklist:
1. Broken Access Control
2. Cryptographic Failures (weak hashing, unencrypted data)
3. Injection (SQL, NoSQL, command)
4. Insecure Design (no rate limiting, no brute-force protection)
5. Security Misconfiguration (debug mode, default creds, verbose errors)
6. Vulnerable Components
7. Auth Failures (weak sessions, missing JWT validation)
8. Software Integrity Failures
9. Logging Failures (logging PII, no audit logs)
10. SSRF

Also check: hardcoded secrets, path traversal, CSRF, mass assignment.

Write findings to .reports/security.md
End file with DONE on last line.
```

---

## STEP 2 — Quick secrets scan (parallel, fast)

```bash
# Run while SECURITY-REVIEWER works
echo "=== Quick Secrets Scan ==="
grep -rn \
  -e "api_key\s*=\s*['\"][^'\"]\+" \
  -e "password\s*=\s*['\"][^'\"]\+" \
  -e "secret\s*=\s*['\"][^'\"]\+" \
  -e "sk-ant\|sk-proj\|ghp_\|AKIA" \
  --include="*.ts" --include="*.py" --include="*.js" --include="*.env*" \
  . 2>/dev/null | grep -v "node_modules\|.git\|example\|test\|spec"
```

If secrets found → **STOP immediately**. Do not continue. Report to human.

---

## STEP 3 — Wait for SECURITY-REVIEWER

```bash
while ! tail -1 .reports/security.md 2>/dev/null | grep -q "^DONE$"; do
  sleep 10
done
```

---

## STEP 4 — Show results

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SECURITY SCAN COMPLETE
Status: [SECURE / VULNERABLE]
Critical: [N] | High: [N] | Medium: [N]
Full report: .reports/security.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

If VULNERABLE (any Critical or High) → **do not ship until fixed**.
Add Critical fixes to top of STATUS.md Queue.
