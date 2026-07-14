# Backend Patterns — REST API, Database, Queues
## Load when: building APIs, database queries, background jobs, caching

---

## REST API Design

```
URL conventions:
GET    /users          → list
POST   /users          → create
GET    /users/:id      → read one
PUT    /users/:id      → replace
PATCH  /users/:id      → partial update
DELETE /users/:id      → delete

Nested: /users/:id/orders
Query: /users?role=admin&page=2&limit=20
```

```typescript
// Standard response envelope
{ "data": {...}, "meta": { "total": 100, "page": 2 } }   // success
{ "error": { "code": "VALIDATION_ERROR", "message": "...", "fields": {...} } }  // error

// Status codes that matter:
// 200 OK, 201 Created, 204 No Content
// 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found
// 409 Conflict, 422 Unprocessable, 429 Too Many Requests, 500 Server Error
```

## Database Patterns

```typescript
// Pagination — cursor-based for large tables (better than offset)
// Cursor (recommended for feeds/lists):
SELECT * FROM posts WHERE id < :cursor ORDER BY id DESC LIMIT 20;
// Offset (ok for small datasets with page numbers):
SELECT * FROM posts ORDER BY created_at DESC LIMIT 20 OFFSET 40;

// N+1 killer — always eager load in ORMs
// ❌ N+1
const users = await User.findAll();
for (const u of users) u.orders = await u.getOrders(); // N queries!
// ✅
const users = await User.findAll({ include: [{ model: Order }] });

// Index checklist for every query:
// 1. Columns in WHERE clause
// 2. Columns in ORDER BY
// 3. Columns in JOIN conditions
// 4. Foreign keys (always)
// 5. Composite: (user_id, created_at) for "user's recent items"

// Transactions — anything touching 2+ tables
await db.transaction(async (trx) => {
  await Order.create({ userId }, { transaction: trx });
  await Inventory.decrement({ id: productId }, { transaction: trx });
});
```

## Caching Strategy

```
L1: In-memory (process cache) — hot config, rarely changing data
L2: Redis — sessions, rate limits, expensive queries, API responses
L3: CDN — static assets, public API responses
Database query cache — avoid, use Redis instead

Cache-aside pattern (most common):
1. Check Redis
2. On miss: query DB → write to Redis → return
3. Invalidate on write (by key or tag)

TTL guidelines:
- User sessions: 24h
- API responses (public): 5min
- Rate limit counters: 1min window
- Expensive queries: 15min-1h
```

## Queue / Background Jobs

```typescript
// Use queues for: emails, notifications, reports, heavy processing
// Never do heavy work in HTTP request handler

// Bull/BullMQ pattern (Node.js)
const emailQueue = new Queue('email');
await emailQueue.add('welcome', { userId, email }, {
  attempts: 3,
  backoff: { type: 'exponential', delay: 2000 }
});

// Worker
emailQueue.process('welcome', async (job) => {
  await sendWelcomeEmail(job.data);
});

// Make jobs idempotent — they will retry on failure
// Use job.id as idempotency key in your processing logic
```

## Rate Limiting

```typescript
// Per-IP: 100 req/15min for public APIs
// Per-user: 1000 req/hour for authenticated
// Per-endpoint: stricter for expensive operations

// Redis sliding window (most accurate)
const key = `rate:${userId}:${endpoint}`;
const requests = await redis.incr(key);
if (requests === 1) await redis.expire(key, windowSeconds);
if (requests > limit) throw new TooManyRequestsError();
```

## Auth Patterns

```
JWT: stateless, good for microservices, hard to revoke
Sessions: stateful, easy to revoke, good for monoliths
Refresh tokens: short-lived access (15min) + long-lived refresh (30 days)

Always:
- Hash passwords with bcrypt (cost 12) or argon2
- Store refresh tokens in DB (allows revocation)
- HTTPS only for auth cookies
- Rate limit login endpoints
- Rotate JWT secrets on breach
```

## Error Handling

```typescript
// Custom error classes
class AppError extends Error {
  constructor(public code: string, message: string, public statusCode = 500) {
    super(message);
  }
}
class NotFoundError extends AppError {
  constructor(resource: string) { super('NOT_FOUND', `${resource} not found`, 404); }
}
class ValidationError extends AppError {
  constructor(public fields: Record<string, string>) {
    super('VALIDATION_ERROR', 'Validation failed', 422);
  }
}

// Central error handler — one place, consistent format
app.use((err, req, res, next) => {
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({ error: { code: err.code, message: err.message } });
  }
  logger.error(err); // log unknown errors
  res.status(500).json({ error: { code: 'INTERNAL_ERROR', message: 'Something went wrong' } });
});
```
