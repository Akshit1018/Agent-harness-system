---
name: api-design
description: REST API design guide. Activate when designing new endpoints, reviewing API structure, or building API clients. Covers naming, versioning, error formats, authentication, and rate limiting.
---

# API Design Guide

## URL structure — Resources, not actions

```
# ❌ RPC-style (actions as verbs)
POST /createUser
GET  /getUserById?id=123
POST /deleteUserAccount

# ✅ REST (nouns + HTTP verbs)
POST   /users              → create user
GET    /users/123          → get user
PUT    /users/123          → replace user
PATCH  /users/123          → partial update
DELETE /users/123          → delete user
GET    /users              → list users
GET    /users/123/posts    → user's posts (nested resource)
```

## HTTP status codes — Use correctly

```
200 OK            → GET success, PATCH/PUT success
201 Created       → POST success (include Location header)
204 No Content    → DELETE success, action with no response body
400 Bad Request   → Invalid input, validation failure
401 Unauthorized  → Not authenticated (missing/invalid token)
403 Forbidden     → Authenticated but not authorized
404 Not Found     → Resource doesn't exist
409 Conflict      → Duplicate resource, optimistic lock failure
422 Unprocessable → Validation error (use over 400 for field-level errors)
429 Too Many      → Rate limit exceeded
500 Server Error  → Unexpected server error (never expose stack trace)
```

## Error response format — Consistent always

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data",
    "details": [
      {
        "field": "email",
        "message": "Must be a valid email address"
      },
      {
        "field": "password", 
        "message": "Must be at least 8 characters"
      }
    ],
    "requestId": "req_abc123"
  }
}
```

- `code` — machine-readable, SCREAMING_SNAKE_CASE
- `message` — human-readable, safe to show to users
- `details` — field-level errors (for 422 validation)
- `requestId` — for support/debugging

## Versioning

```
# URL versioning (recommended — explicit and cacheable)
/v1/users
/v2/users

# Header versioning (cleaner URLs but harder to test in browser)
Accept: application/vnd.api+json;version=2
```

Rules:
- Never break existing clients (v1 stays working when v2 launches)
- Breaking changes = new version
- Add deprecation header before removing old version: `Deprecation: Sat, 01 Jan 2026 00:00:00 GMT`

## Authentication

```http
# Bearer token (JWT or opaque) — standard
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...

# API key for service-to-service
X-API-Key: key_live_abc123
```

- Never in query params (`?token=...`) — shows in logs
- Token expiry: access 15min, refresh 7 days
- Refresh token rotation on use

## Pagination

```json
// Cursor-based (preferred — consistent with real-time data)
GET /posts?cursor=eyJpZCI6MTAwfQ&limit=20

{
  "data": [...],
  "pagination": {
    "nextCursor": "eyJpZCI6MTIwfQ",
    "hasMore": true,
    "limit": 20
  }
}

// Offset-based (simpler but inconsistent with inserts)
GET /posts?page=2&perPage=20

{
  "data": [...],
  "pagination": {
    "page": 2,
    "perPage": 20,
    "total": 458,
    "totalPages": 23
  }
}
```

Always paginate — never return unlimited results.

## Request/Response conventions

```json
// Dates: ISO 8601 always
"createdAt": "2026-03-10T14:30:00.000Z"

// IDs: strings (UUIDs or prefixed IDs, not numeric)
"id": "usr_01HZQK3X4Y5Z6W7V8U"

// Booleans: explicit true/false (not 0/1)
"isActive": true

// Nulls: only for truly optional missing data
"deletedAt": null

// Enums: lowercase strings
"status": "active"
```

## Rate limiting response

```http
HTTP/1.1 429 Too Many Requests
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 0
X-RateLimit-Reset: 1710082800
Retry-After: 60

{"error": {"code": "RATE_LIMIT_EXCEEDED", "message": "Too many requests. Try again in 60 seconds."}}
```

## Request validation (always server-side)

```typescript
// Zod (TypeScript)
const CreateUserSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8).max(128),
  name: z.string().min(1).max(100).trim()
})

// Pydantic (Python)
class CreateUserRequest(BaseModel):
  email: EmailStr
  password: str = Field(min_length=8, max_length=128)
  name: str = Field(min_length=1, max_length=100)
```

Validate at the boundary. Don't pass raw request data deep into business logic.
