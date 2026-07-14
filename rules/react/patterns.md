# React / Next.js Patterns — Always Active Rules
## Applied when: .jsx/.tsx files or React/Next.js detected

---

## Component Rules

- Components over 200 lines → split into smaller components
- One component per file (except tiny sub-components)
- `data-testid` attributes on all interactive elements for testing
- Never use index as key in dynamic lists — use stable unique IDs
- Prefer named exports over default exports (better refactoring support)

## Hooks Rules

- Never call hooks inside loops, conditions, or nested functions
- Custom hooks start with `use` prefix
- `useEffect` cleanup: always return cleanup function for subscriptions/timers
- Never derive state with `useEffect` + `useState` — compute inline instead
- `useCallback` only for stable callbacks passed to child components
- `useMemo` only for genuinely expensive computations (benchmark first)

## State Rules

- Local state first, then context, then global store (Zustand/Jotai)
- Server state: React Query or SWR — never `useEffect` + `fetch`
- Never mutate state directly — always create new objects/arrays
- Form state: react-hook-form + zod validation

## Next.js App Router Rules

- Server components by default — add `'use client'` only when needed
- `'use client'` triggers: useState, useEffect, browser APIs, event handlers
- Data fetching: in server components, not client-side where possible
- Environment variables: `NEXT_PUBLIC_` prefix for client-side only
- Images: always `next/image` — never `<img>` for content images
- Fonts: `next/font` — never @import in CSS

## Performance Rules

- Large lists (50+ items): virtualize with TanStack Virtual
- Heavy components: `dynamic(() => import(...), { ssr: false })`
- Never ship dev-only packages to production
- Bundle check: `ANALYZE=true npm run build` before major deploys
