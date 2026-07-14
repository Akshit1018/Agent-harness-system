---
name: cost-aware-llm-pipeline
description: Cost-aware AI/LLM pipeline design. Activate when building features that use Claude API, OpenAI, or any LLM. Covers model selection, caching, token budgeting, and cost monitoring.
---

# Cost-Aware LLM Pipeline Design

## Model selection — Cost vs capability matrix

| Task | Model | Approx cost | Use when |
|------|-------|-------------|----------|
| Classification, tagging | haiku / gpt-4o-mini | ~$0.001/1k | Simple binary decisions |
| Summarization | haiku | ~$0.002/1k | Reduce long text |
| Chat, Q&A | sonnet / gpt-4o | ~$0.01/1k | Standard user-facing |
| Complex reasoning | opus / o1 | ~$0.05-0.15/1k | Hard problems, once |
| Embeddings | text-embedding-3-small | ~$0.00002/1k | Search, similarity |

Rule: use the cheapest model that gets the job done. 
Escalate on failure, not on first attempt.

## Token budgeting

```typescript
// Always set max_tokens — never let it run unconstrained
const response = await anthropic.messages.create({
  model: 'claude-haiku-4-5-20251001',
  max_tokens: 500,          // ← always set, appropriate for task
  messages: [{ role: 'user', content: prompt }]
})

// Estimate tokens before calling (1 token ≈ 4 chars)
function estimateTokens(text: string): number {
  return Math.ceil(text.length / 4)
}

// Log usage for cost tracking
console.log({
  model: response.model,
  inputTokens: response.usage.input_tokens,
  outputTokens: response.usage.output_tokens,
  estimatedCost: (response.usage.input_tokens * 0.000003) + (response.usage.output_tokens * 0.000015)
})
```

## Prompt optimization — Fewer tokens = lower cost

```typescript
// ❌ Verbose system prompt (burns input tokens)
const systemPrompt = `
You are a helpful assistant that helps users with their tasks. 
Please be polite and professional in all your responses.
Make sure to answer the user's question thoroughly and completely.
If you don't know something, say so.
`

// ✅ Minimal but precise
const systemPrompt = `Answer concisely. Say "I don't know" if unsure.`

// ❌ Repeat context every call
// ✅ Use conversation history instead of re-summarizing
```

## Caching — The #1 cost reducer

```typescript
import { createHash } from 'crypto'

// Cache by deterministic hash of (model + prompt)
function cacheKey(model: string, messages: Message[]): string {
  const content = JSON.stringify({ model, messages })
  return createHash('sha256').update(content).digest('hex')
}

// Redis cache with TTL
async function callWithCache(
  model: string,
  messages: Message[],
  ttlSeconds = 3600
): Promise<string> {
  const key = cacheKey(model, messages)
  const cached = await redis.get(key)
  if (cached) return cached
  
  const response = await callLLM(model, messages)
  await redis.setex(key, ttlSeconds, response)
  return response
}
```

Anthropic also offers prompt caching (up to 90% cost reduction for repeated context):
```typescript
{
  "cache_control": {"type": "ephemeral"}  // add to system prompt messages
}
```

## Rate limiting — Don't get throttled

```typescript
// Simple rate limiter
class RateLimiter {
  private requests: number[] = []
  private readonly maxRPM: number
  
  constructor(maxRPM = 50) { this.maxRPM = maxRPM }
  
  async wait(): Promise<void> {
    const now = Date.now()
    this.requests = this.requests.filter(t => now - t < 60000)
    
    if (this.requests.length >= this.maxRPM) {
      const oldest = this.requests[0]
      const wait = 60000 - (now - oldest)
      await new Promise(r => setTimeout(r, wait))
    }
    
    this.requests.push(Date.now())
  }
}

const limiter = new RateLimiter(40) // Leave buffer below limit
await limiter.wait()
const response = await callLLM(...)
```

## Streaming — Better UX, same cost

```typescript
// Use streaming for user-facing responses
const stream = await anthropic.messages.create({
  model: 'claude-sonnet-4-6',
  max_tokens: 1024,
  stream: true,
  messages: [{ role: 'user', content: prompt }]
})

for await (const event of stream) {
  if (event.type === 'content_block_delta') {
    process.stdout.write(event.delta.text)  // or res.write() for HTTP
  }
}
```

## Batch processing — 50% cost reduction

For non-real-time tasks (reports, analysis, bulk processing):

```typescript
// Anthropic Batch API — async, cheaper
const batch = await anthropic.messages.batches.create({
  requests: items.map((item, i) => ({
    custom_id: `item-${i}`,
    params: {
      model: 'claude-haiku-4-5-20251001',
      max_tokens: 200,
      messages: [{ role: 'user', content: buildPrompt(item) }]
    }
  }))
})

// Poll for completion
while (batch.processing_status !== 'ended') {
  await sleep(30000)
  batch = await anthropic.messages.batches.retrieve(batch.id)
}
```

## Cost monitoring

```typescript
// Track spend per feature/user
interface LLMCallRecord {
  timestamp: Date
  model: string
  feature: string   // "chat", "summarize", "classify"
  userId?: string
  inputTokens: number
  outputTokens: number
  costUSD: number
  cached: boolean
}

// Alert thresholds
const DAILY_BUDGET_USD = 10
const PER_USER_DAILY_USD = 0.50

// Check before call
async function enforceUserBudget(userId: string): Promise<void> {
  const todaySpend = await getUserDailySpend(userId)
  if (todaySpend > PER_USER_DAILY_USD) {
    throw new QuotaExceededError(`Daily AI budget reached for user ${userId}`)
  }
}
```

## Production checklist

- [ ] `max_tokens` set on every call
- [ ] Cheapest adequate model selected
- [ ] Caching implemented for repeated/deterministic prompts
- [ ] Usage logged per feature and user
- [ ] Rate limiter in place
- [ ] Budget alerts configured
- [ ] Fallback for API errors (retry with exponential backoff)
- [ ] Streaming for user-facing generation
- [ ] Batch API for bulk/non-realtime tasks
