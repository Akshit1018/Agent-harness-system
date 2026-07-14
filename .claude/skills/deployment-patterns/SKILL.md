# Deployment Patterns — Docker, CI/CD, Environment Config
## Load when: setting up deployment, Docker, CI pipelines, environment management

---

## Docker Best Practices

```dockerfile
# Multi-stage build — production image stays small
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production   # ci not install — reproducible
COPY . .
RUN npm run build

FROM node:20-alpine AS production
WORKDIR /app
# Non-root user — security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
COPY --from=builder --chown=appuser:appgroup /app/dist ./dist
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
USER appuser
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s \
  CMD wget -qO- http://localhost:3000/health || exit 1
CMD ["node", "dist/index.js"]
```

```yaml
# docker-compose.yml — local development
services:
  app:
    build: { context: ., target: builder }
    volumes: ["./src:/app/src"]  # hot reload
    environment: { NODE_ENV: development }
    depends_on: [db, redis]
  
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: myapp_dev
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: dev_password
    volumes: ["postgres_data:/var/lib/postgresql/data"]
    ports: ["5432:5432"]
  
  redis:
    image: redis:7-alpine
    ports: ["6379:6379"]

volumes:
  postgres_data:
```

---

## Environment Configuration

```
Never hardcode env vars. Always:
1. .env.example → committed (template with no values)
2. .env → gitignored (actual values)
3. Production: use secrets manager (not .env files)

Required vars validation at startup:
```

```typescript
// Fail fast — crash on missing required env vars
const required = ['DATABASE_URL', 'JWT_SECRET', 'REDIS_URL'];
for (const key of required) {
  if (!process.env[key]) throw new Error(`Missing required env var: ${key}`);
}

// Typed config object
const config = {
  port: parseInt(process.env.PORT || '3000'),
  db: { url: process.env.DATABASE_URL! },
  jwt: { secret: process.env.JWT_SECRET!, expiresIn: '15m' },
  redis: { url: process.env.REDIS_URL! },
  env: (process.env.NODE_ENV || 'development') as 'development' | 'production' | 'test',
};
```

---

## CI/CD Pipeline

```yaml
# GitHub Actions — Node.js example
name: CI/CD

on:
  push: { branches: [main] }
  pull_request: { branches: [main] }

jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env: { POSTGRES_PASSWORD: test }
        options: --health-cmd pg_isready
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: '20', cache: 'npm' }
      - run: npm ci
      - run: npm run lint
      - run: npm run typecheck
      - run: npm test -- --coverage
      - run: npm run build

  deploy:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to production
        run: |
          # Your deployment command here
          # e.g.: docker build + push + rollout
```

---

## Health Checks

```typescript
// Every service needs a health endpoint
app.get('/health', async (req, res) => {
  const checks = {
    db: await checkDB(),
    redis: await checkRedis(),
    uptime: process.uptime(),
    memory: process.memoryUsage().heapUsed / 1024 / 1024
  };
  
  const healthy = Object.values(checks).every(v => v !== false);
  res.status(healthy ? 200 : 503).json({ status: healthy ? 'ok' : 'degraded', checks });
});

// Readiness vs Liveness:
// /health/live → is process running? (liveness probe)
// /health/ready → can it serve traffic? (readiness probe — check DB, etc.)
```

---

## Zero-Downtime Deployment

```
Rolling update checklist:
□ New code must handle old DB schema (before migration runs)
□ Old code must handle new DB schema (during rollout)
□ Never: rename columns in single deploy (add new → migrate data → remove old)
□ Never: change API response shape without versioning
□ Feature flags: deploy code → enable flag → rollback flag if issues

Blue-green deployment:
□ Two identical environments: blue (live) + green (staging)
□ Deploy to green → test → switch DNS → green is now live
□ Blue stays warm for instant rollback
```

---

## Logging in Production

```typescript
// Structured JSON logs — parseable by log aggregators
import pino from 'pino';
const logger = pino({ level: process.env.LOG_LEVEL || 'info' });

// Always include: requestId, userId, duration, statusCode
logger.info({ requestId, userId, duration, statusCode }, 'Request completed');
logger.error({ requestId, error: err.message, stack: err.stack }, 'Request failed');

// Log levels:
// error: something broke, needs attention
// warn: unexpected but handled, worth investigating
// info: normal operations (startup, key business events)
// debug: detailed diagnostics (production: off)
// trace: everything (never in production)
```
