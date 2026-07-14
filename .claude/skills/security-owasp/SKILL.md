# Security Review — OWASP Reference
## Load when: reviewing auth code, handling user data, before production deployment
## Use with: /security-scan command

---

## OWASP Top 10 — Quick Checklist

### A01 — Broken Access Control
```
□ Every endpoint checks authorization (not just authentication)
□ User can only access their own data (no IDOR)
□ Admin routes protected by role check, not just login
□ File uploads: validate path, prevent directory traversal
□ CORS: not set to wildcard (*) in production
□ Sensitive actions require re-authentication (password change, 2FA disable)
```

### A02 — Cryptographic Failures
```
□ Passwords: bcrypt/argon2 with cost ≥ 12 (never MD5/SHA1/plain)
□ Sensitive data encrypted at rest (PII, payment info, health data)
□ HTTPS enforced for all traffic (HSTS header set)
□ Secrets in env vars, never in code or git
□ JWT: verify signature, check expiry, use RS256 not HS256 for distributed
□ Tokens: crypto-random generation (not Math.random, not sequential IDs)
```

### A03 — Injection
```
□ All DB queries: parameterized / ORM (no string concatenation)
□ User input never executed as code (eval, exec, system)
□ HTML output: escaped (XSS prevention)
□ File names from users: sanitized, no ../ traversal
□ XML input: disable XXE (external entity processing)
□ LDAP queries: parameterized
```

### A04 — Insecure Design
```
□ Rate limiting on: login, password reset, registration, OTP
□ Brute force protection: lockout or CAPTCHA after N failures
□ Password reset: time-limited tokens (15min), single-use
□ Sensitive operations: audit log who did what when
□ Business logic: validate server-side (not just client)
```

### A05 — Security Misconfiguration
```
□ Debug mode OFF in production
□ Default credentials changed
□ Unnecessary features/endpoints disabled
□ Error messages: generic to user, detailed in logs (not reversed)
□ Security headers set:
    Content-Security-Policy
    X-Content-Type-Options: nosniff
    X-Frame-Options: DENY
    Referrer-Policy: no-referrer
□ Dependency versions up to date
```

### A06 — Vulnerable Components
```bash
# Check for known vulnerabilities
npm audit               # Node.js
pip-audit               # Python
composer audit          # PHP
```

### A07 — Auth & Session Failures
```
□ Session tokens: long (≥128 bits), random, invalidated on logout
□ "Remember me": separate long-lived token, stored hashed
□ Multi-factor: TOTP or hardware key for sensitive accounts
□ Account enumeration: same response for "user not found" and "wrong password"
□ Session fixation: regenerate session ID after login
□ Concurrent session limit: optional but recommended for sensitive apps
```

### A08 — Software Integrity
```
□ Dependencies: pinned versions with lockfile
□ CI/CD: signed commits, protected main branch
□ Build artifacts: checksums verified
□ Auto-updates: review before applying
```

### A09 — Logging & Monitoring
```
□ Log: login success/fail, privilege changes, data exports, errors
□ Never log: passwords, tokens, PII, credit card numbers
□ Logs: tamper-resistant (separate system, not local files only)
□ Alerts: unusual patterns (mass downloads, login spikes)
□ Incident response plan: documented
```

### A10 — SSRF (Server-Side Request Forgery)
```
□ URLs from user input: validate against allowlist, not blocklist
□ Internal network: 169.254.x.x, 10.x.x.x, 172.16-31.x.x, 192.168.x.x blocked
□ Metadata endpoints (AWS: 169.254.169.254) blocked
□ DNS rebinding: validate after DNS resolution
```

---

## Quick Wins (5 minutes)

```typescript
// Security headers middleware (Express)
app.use((req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
  next();
});

// Rate limiting (express-rate-limit)
import rateLimit from 'express-rate-limit';
app.use('/auth', rateLimit({ windowMs: 15 * 60 * 1000, max: 10 }));

// Helmet.js — sets all security headers at once
import helmet from 'helmet';
app.use(helmet());
```

---

## Secrets Scanner (manual check)

```bash
# Search for common secret patterns in your code
grep -rn "password\s*=" --include="*.ts" --include="*.js" --include="*.php" .
grep -rn "api_key\s*=" --include="*.ts" --include="*.js" --include="*.php" .
grep -rn "sk-[a-zA-Z0-9]" .
grep -rn "AKIA[0-9A-Z]" .
# Also: check .env is in .gitignore
grep -l "\.env" .gitignore || echo "WARNING: .env not in .gitignore"
```
