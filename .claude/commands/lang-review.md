# /lang-review — Language-Specific Code Review

Runs the appropriate language-specific reviewer for your stack.

---

## Usage

```
/lang-review           ← auto-detect stack and run appropriate reviewer
/lang-review python    ← force Python review
/lang-review go        ← force Go review
```

---

## STEP 1 — Detect stack (if not forced)

```bash
if [ -f "go.mod" ]; then LANG="go"
elif [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then LANG="python"
else echo "No Python or Go detected — use /code-review for TypeScript/JS"; exit 0
fi
```

---

## STEP 2 — Spawn language-specific reviewer

**For Python:**
```
Spawn PYTHON-REVIEWER agent:
"Python code review.

Check:
- Type hints on all functions/parameters
- No bare except: or except Exception: pass
- No mutable defaults (def fn(x=[]))
- Async correctness (no blocking I/O inside async def)
- No eval()/exec() with user input
- SQL queries parameterized
- Django: select_related() / prefetch_related() on related fields
- FastAPI: response_model defined, Depends() for shared logic

Write to .reports/python-review.md | End with DONE"
```

**For Go:**
```
Spawn GO-REVIEWER agent:
"Go code review.

Check:
- Every _, err := is handled — run go vet ./...
- defer Close() errors not silently dropped
- Errors wrapped with %w not %v
- Every goroutine has an exit path (ctx.Done(), channel)
- context.Context as first param on all I/O functions
- html/template not text/template for HTML
- crypto/rand not math/rand for tokens
- Table-driven tests

Run: go vet ./... and report output
Write to .reports/go-review.md | End with DONE"
```

---

## STEP 3 — Results

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[PYTHON/GO] REVIEW COMPLETE
Critical: [N] | Important: [N] | Minor: [N]
Report: .reports/[python|go]-review.md
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
