# /audit — End of Project Audit Pipeline

Run when all Queue tasks are complete.

---

## STEP 1 — Verify completion

Check STATUS.md Queue — all ✅?
If not → finish remaining tasks first. Do not run audit early.

---

## STEP 2 — Final gate

```bash
bash scripts/gate.sh
```

Fix failures before audit.

---

## STEP 3 — Create .reports/ folder

```bash
mkdir -p .reports
```

---

## STEP 4 — Spawn 4 audit agents in PARALLEL (background)

Each writes to its own file. No conflicts. No coordination needed.

**AUDITOR** — Code quality
```
Prompt: "You are AUDITOR. Read codebase via CODEBASE_MAP.md and key source files.
Find: dead code, high complexity, duplication, missing error handling, maintainability issues.
Write findings to .reports/code-quality.md
Format: ## Critical / ## Important / ## Minor
Each finding: [file:line] — [issue] — [fix suggestion]
When done, write DONE to last line of file."
```

**SENTINEL** — Security
```
Prompt: "You are SENTINEL. Scan for security issues.
Find: exposed secrets/keys, SQL injection risks, unvalidated inputs, OWASP Top 10, auth gaps.
Write findings to .reports/security.md
Format: ## Critical / ## Important / ## Minor
Each finding: [file:line] — [vulnerability] — [fix]
When done, write DONE to last line of file."
```

**STRATEGIST** — GTM readiness
```
Prompt: "You are STRATEGIST. Review from a launch perspective.
Find: missing features for launch, UX gaps, onboarding friction, SEO gaps, missing docs.
Write findings to .reports/marketing.md
Format: ## Launch Blockers / ## Recommendations / ## Nice-to-have
When done, write DONE to last line of file."
```

**ACCOUNTANT** — Costs
```
Prompt: "You are ACCOUNTANT. Estimate running costs.
Find: API costs, infra costs, per-user costs, scaling breakpoints.
Write findings to .reports/finance.md
Format: ## Cost at 100 users / ## Cost at 1k users / ## Cost at 10k users / ## Recommendations
When done, write DONE to last line of file."
```

---

## STEP 5 — Wait for all 4 (check file completion signal)

Poll until all 4 report files end with "DONE":
```bash
tail -1 .reports/code-quality.md
tail -1 .reports/security.md
tail -1 .reports/marketing.md
tail -1 .reports/finance.md
```

Check every 30 seconds. Timeout after 10 minutes — note which agents finished.

---

## STEP 6 — Spawn COMPILER

```
Prompt: "You are COMPILER. Read these 4 files:
.reports/code-quality.md
.reports/security.md
.reports/marketing.md
.reports/finance.md

Synthesize into .reports/FINAL-REPORT.md:

# FINAL AUDIT REPORT — [Project Name]
Date: [timestamp]

## 🚨 Critical Issues ([N]) — Fix before launch
[list with file references]

## ⚠ Important ([N]) — Fix soon
[list]

## 💡 Nice to Have ([N])
[list]

## 💰 Cost Estimate
[from finance report]

## 🚀 Launch Readiness: [READY / NOT READY]
Reason: [one line]

## 📋 Recommended Next Steps
[ordered action list]"
```

---

## STEP 7 — Notify human (TYPE 1 — non-blocking)

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🏁 PROJECT COMPLETE

Audit report: .reports/FINAL-REPORT.md
Critical issues: [N]
Launch status: [READY / NOT READY]

Type "fix [issue]" to address anything.
Proceeding to archive unless you say otherwise.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Human says "fix X" → add to STATUS.md Queue, continue pipeline.
Human silent or "done" → mark project complete in STATUS.md.
