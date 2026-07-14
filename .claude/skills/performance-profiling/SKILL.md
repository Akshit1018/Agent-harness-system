# Performance Profiling — Find & Fix Bottlenecks
## Load when: app is slow, memory issues, high CPU, before scaling

---

## Rule #1: Profile First, Optimize Second
Never guess. Always measure. 80% of performance problems are in 20% of the code.

---

## Node.js Profiling

```bash
# Built-in profiler
node --prof server.js
# Run load test (e.g., 1000 requests)
node --prof-process isolate-*.log > profile.txt
cat profile.txt | head -50

# clinic.js — best visual profiler
npx clinic doctor -- node server.js   # general overview
npx clinic flame -- node server.js    # CPU flame graph
npx clinic bubbleprof -- node server.js  # async profiling
```

```typescript
// Find memory leaks — heap snapshot
import v8 from 'v8';
const snapshot = v8.writeHeapSnapshot();
// Open in Chrome DevTools → Memory tab

// Quick memory check
setInterval(() => {
  const mem = process.memoryUsage();
  console.log(`Heap: ${Math.round(mem.heapUsed / 1024 / 1024)}MB`);
}, 5000);
```

---

## Database Query Analysis

```sql
-- PostgreSQL: find slow queries
SELECT query, mean_exec_time, calls, total_exec_time
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;

-- EXPLAIN ANALYZE every slow query
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE user_id = 123;
-- Look for: Seq Scan on large tables (needs index), high rows vs actual rows (bad estimates)

-- Missing index detector
SELECT
  schemaname, tablename, attname, n_distinct, correlation
FROM pg_stats
WHERE tablename = 'your_table';
```

```php
// Laravel: log all queries over 100ms
DB::listen(function ($query) {
    if ($query->time > 100) {
        Log::warning('Slow query', ['sql' => $query->sql, 'time' => $query->time]);
    }
});

// Laravel Debugbar: shows all queries per request (dev only)
composer require barryvdh/laravel-debugbar --dev
```

---

## Frontend Performance

```bash
# Lighthouse CLI
npx lighthouse https://yourapp.com --output json --quiet \
  | jq '{performance: .categories.performance.score, 
         fcp: .audits["first-contentful-paint"].displayValue,
         lcp: .audits["largest-contentful-paint"].displayValue,
         cls: .audits["cumulative-layout-shift"].displayValue}'

# Bundle analysis (Webpack/Next.js)
npx webpack-bundle-analyzer stats.json
# Next.js
ANALYZE=true npm run build
```

**Core Web Vitals targets:**
- LCP (Largest Contentful Paint): < 2.5s
- FID/INP (Interaction): < 100ms
- CLS (Layout Shift): < 0.1

---

## Common Performance Fixes

```typescript
// 1. N+1 queries → eager loading (most common fix)
// 2. Missing database indexes → add on WHERE/ORDER BY columns
// 3. No pagination → always paginate large datasets
// 4. Sync operations in async context → await properly
// 5. No caching → Redis for expensive queries
// 6. Large JSON payloads → select only needed fields
// 7. Synchronous file I/O → use async versions
// 8. No connection pooling → configure pool size

// Connection pool (pg/Node.js)
const pool = new Pool({ max: 20, idleTimeoutMillis: 30000 });

// Redis caching pattern
const cached = await redis.get(key);
if (cached) return JSON.parse(cached);
const data = await expensiveQuery();
await redis.setex(key, 300, JSON.stringify(data)); // 5min TTL
return data;
```

---

## Load Testing

```bash
# k6 — modern load testing
brew install k6
k6 run --vus 50 --duration 30s script.js

# autocannon — Node.js HTTP benchmarking
npx autocannon -c 100 -d 30 http://localhost:3000/api/endpoint

# Apache Bench — quick test
ab -n 1000 -c 50 http://localhost:3000/api/endpoint
```

---

## Performance Budget

```
API endpoints:
  p50 < 100ms   (median response)
  p95 < 500ms   (95th percentile)
  p99 < 2000ms  (tail latency)

Frontend:
  First load: < 200KB JS (gzipped)
  LCP: < 2.5s on 4G
  TTI (Time to Interactive): < 5s
```
