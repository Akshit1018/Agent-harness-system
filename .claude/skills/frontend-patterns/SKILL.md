# Frontend Patterns — React & Next.js
## Load this skill when: building React components, Next.js pages, or any frontend UI

---

## Component Architecture

**File size rule:** Components over 200 lines = split them.
**One responsibility:** Each component does one thing well.
**Co-locate:** Keep component, styles, and tests together.

```
src/
  components/
    Button/
      Button.tsx        ← component
      Button.test.tsx   ← tests
      index.ts          ← re-export
  features/
    auth/               ← feature folder, not type folder
      LoginForm.tsx
      useAuth.ts
      auth.api.ts
```

## State Management Rules

```typescript
// 1. Local state first — don't reach for global prematurely
const [count, setCount] = useState(0);

// 2. Derived state — compute from existing state, don't duplicate
const isValid = email.includes('@') && password.length >= 8; // NOT: useState(isValid)

// 3. Server state — use React Query / SWR, not useEffect+fetch
const { data, isLoading, error } = useQuery({ queryKey: ['user'], queryFn: fetchUser });

// 4. Global state — only for: auth, theme, cart, notifications
// Use Zustand (simple) or Jotai (atomic) — avoid Redux unless necessary
```

## Next.js Patterns

```typescript
// App Router: server components by default
// 'use client' only when: useState, useEffect, browser APIs, event handlers

// Good — server component (no 'use client')
async function ProductPage({ params }: { params: { id: string } }) {
  const product = await getProduct(params.id); // direct DB/API call
  return <ProductDetail product={product} />;
}

// Data fetching: fetch with cache tags
const data = await fetch('/api/products', {
  next: { revalidate: 3600, tags: ['products'] }
});

// Route handlers: src/app/api/route.ts
export async function GET(request: Request) {
  return Response.json({ data });
}
```

## Performance Patterns

```typescript
// 1. Memoize expensive computations
const filtered = useMemo(() => items.filter(i => i.active), [items]);

// 2. Stable callbacks
const handleClick = useCallback((id: string) => { /* ... */ }, []);

// 3. Lazy load heavy components
const HeavyChart = lazy(() => import('./HeavyChart'));

// 4. Image optimization — always use Next/Image
import Image from 'next/image';
<Image src="/hero.jpg" alt="Hero" width={800} height={600} priority />

// 5. Virtual lists for 100+ items — use react-window or TanStack Virtual
```

## Form Handling

```typescript
// Use react-hook-form — never manage form state manually
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';

const schema = z.object({ email: z.string().email(), password: z.string().min(8) });

const { register, handleSubmit, formState: { errors } } = useForm({
  resolver: zodResolver(schema)
});
```

## Error Boundaries

```typescript
// Every route should have an error.tsx in App Router
export default function Error({ error, reset }: { error: Error; reset: () => void }) {
  return <div><h2>Something went wrong</h2><button onClick={reset}>Try again</button></div>;
}

// Loading states: loading.tsx
export default function Loading() { return <Skeleton />; }
```

## Accessibility Rules

- Every interactive element needs: keyboard focus, ARIA label if icon-only
- Images need descriptive alt text (or alt="" for decorative)
- Color alone never conveys meaning
- Use `data-testid` for test selectors (never CSS classes)
- Form inputs need associated labels

## Anti-Patterns to Avoid

```typescript
// ❌ useEffect for derived state
useEffect(() => setFullName(`${first} ${last}`), [first, last]);
// ✅ Compute directly
const fullName = `${first} ${last}`;

// ❌ Prop drilling more than 2 levels
<A><B><C prop={value} /></B></A>
// ✅ Context or component composition

// ❌ Index as key in dynamic lists
items.map((item, i) => <Item key={i} />)
// ✅ Stable unique ID
items.map(item => <Item key={item.id} />)

// ❌ Fetching in useEffect
useEffect(() => { fetch('/api').then(r => setState(r)); }, []);
// ✅ React Query / SWR
```
