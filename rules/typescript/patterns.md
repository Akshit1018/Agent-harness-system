# TypeScript Rules

Load when: `tsconfig.json` or `.ts` / `.tsx` files present.

---

## Types — Never escape the type system

```typescript
// ❌ Never
const data: any = fetchUser()
// @ts-ignore
const result = riskyOperation()

// ✅ Always
const data: User = fetchUser()
type Result = { success: boolean; data?: User; error?: string }
const result: Result = riskyOperation()
```

- Use `unknown` instead of `any` when type is genuinely unknown
- Use `as` casting only as last resort — add comment explaining why
- Enable strict mode in tsconfig — never disable it to avoid fixing types

## Async / Promises

```typescript
// ❌ Unhandled promises
fetchUser().then(doSomething)

// ✅ Always handle errors
try {
  const user = await fetchUser()
  doSomething(user)
} catch (error) {
  logger.error('fetchUser failed', { error })
  throw new ServiceError('Failed to fetch user', { cause: error })
}
```

- Never fire-and-forget async operations without error handling
- Use `Promise.all` for parallel operations, `Promise.allSettled` when partial failure is OK

## Interfaces vs Types

```typescript
// Use interface for objects that might be extended
interface User { id: string; email: string }
interface AdminUser extends User { role: 'admin' }

// Use type for unions, intersections, primitives
type Status = 'active' | 'inactive' | 'pending'
type ApiResponse<T> = { data: T; timestamp: number }
```

## Enums

```typescript
// ❌ Numeric enums (confusing)
enum Status { Active, Inactive }

// ✅ String enums or const objects
const Status = { ACTIVE: 'active', INACTIVE: 'inactive' } as const
type Status = typeof Status[keyof typeof Status]
```

## Null handling

```typescript
// ❌ Implicit null — crashes at runtime
const name = user.name.toUpperCase()

// ✅ Explicit null check
const name = user.name?.toUpperCase() ?? 'Unknown'
```

## Files

- Max 400 lines per file
- One exported class/component per file
- Barrel exports (`index.ts`) only for public API surface

## Testing (TypeScript specific)

- Use Vitest or Jest with ts-jest — compile your tests
- Mock types with `jest.mocked()` not unsafe casts
- `expect(fn).toThrow()` — always test the error case
