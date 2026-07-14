# /predict — Multi-Persona Expert Analysis
# Based on autoresearch:predict pattern
# Get 5 expert perspectives before debugging, fixing, or shipping

---

## Usage

```
/predict [code/feature/decision to analyze]
```

Examples:
```
/predict "Is this auth implementation secure?"
/predict "Why might this database query be slow?"
/predict "Should we use microservices or monolith for this?"
/predict "What could go wrong with this deployment?"
```

---

## EXECUTION

Spawn 5 expert personas simultaneously. Each analyzes independently, then they debate and reach consensus.

**Persona 1 — Security Analyst**
```
Perspective: attack vectors, data exposure, auth gaps
Focus: "What could an attacker exploit here?"
Output: 3 specific security concerns, ranked by severity
```

**Persona 2 — Performance Engineer**
```
Perspective: bottlenecks, N+1 queries, memory leaks, scaling limits
Focus: "Where will this break under load?"
Output: 3 performance risks with estimated impact
```

**Persona 3 — Architect**
```
Perspective: coupling, maintainability, technical debt, SOLID principles
Focus: "What will make this hard to change in 6 months?"
Output: 3 structural concerns with refactor suggestions
```

**Persona 4 — Reliability Engineer**
```
Perspective: failure modes, error handling, monitoring blindspots, recovery
Focus: "What happens when this fails at 3am?"
Output: 3 reliability gaps with alerting/fallback recommendations
```

**Persona 5 — Devil's Advocate**
```
Perspective: assumptions being made, what everyone is missing
Focus: "What is the team not considering?"
Output: 3 contrarian observations that challenge the others
```

---

## Output Format

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  MULTI-PERSONA ANALYSIS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔒 SECURITY: [finding 1] [finding 2] [finding 3]
⚡ PERFORMANCE: [finding 1] [finding 2] [finding 3]  
🏗 ARCHITECT: [finding 1] [finding 2] [finding 3]
🔄 RELIABILITY: [finding 1] [finding 2] [finding 3]
😈 DEVIL: [finding 1] [finding 2] [finding 3]

CONSENSUS — Top 3 risks to address:
1. [most agreed-upon risk] — recommended fix: [...]
2. [second risk]
3. [third risk]

Proceed? Or address concerns first?
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Chain with other commands:
```
/predict "this auth code" → findings → /security-scan (if concerns)
/predict "this query" → findings → /db-review (if performance risk)
```
