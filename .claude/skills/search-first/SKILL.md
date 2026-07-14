---
name: search-first
description: Research before implementation. Activate when starting any new feature, choosing a library, debugging an unfamiliar error, or making architectural decisions. Search first, code second.
---

# Search-First Development

## Core rule

Before writing any code for something you haven't done in this codebase before:
**search first, code second.**

## When to activate

- Choosing between 2+ library options
- Implementing a feature you haven't done before in this stack
- Debugging an error with an unfamiliar message
- Making an architectural decision
- Integrating with an external service/API

## Search process

1. **Search for existing solutions** — don't reinvent
   ```
   WebSearch: "[technology] [problem] 2025 best practice"
   WebSearch: "[exact error message] fix"
   ```

2. **Check existing codebase patterns first**
   ```
   Grep: how similar things are done in this project
   ```
   Follow the established pattern unless it's clearly wrong.

3. **Check package/library docs** — don't guess API signatures
   ```
   WebSearch: "[library name] [version] documentation [function]"
   ```

4. **Evaluate before choosing**
   - Last updated (avoid abandoned packages)
   - Weekly downloads (community health)
   - Known security issues

## Output

Before implementing: write 2-3 sentences in STATUS.md "Technical" note:
```
Researched: [what was researched]
Approach: [chosen approach and why]
Alternative: [what was rejected and why]
```

## Anti-patterns

❌ Guessing API signatures → causes runtime errors, wastes time
❌ Picking the first library found → might be abandoned/insecure
❌ Implementing from memory → often uses outdated patterns
✅ 5 minutes of research → saves 30 minutes of debugging
