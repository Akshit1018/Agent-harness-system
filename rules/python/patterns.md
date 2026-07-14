# Python Rules

Load when: `requirements.txt`, `pyproject.toml`, `setup.py`, or `manage.py` present.

---

## Type hints — Always

```python
# ❌ No types
def get_user(user_id):
    return db.query(user_id)

# ✅ Always type
def get_user(user_id: str) -> Optional[User]:
    return db.query(User).filter(User.id == user_id).first()
```

- Use `from __future__ import annotations` for forward references
- Use `Optional[X]` or `X | None` (3.10+) — never just `X` for nullable
- Return types on ALL functions, including `-> None`
- Use `TypedDict` for dict structures, `dataclass` or Pydantic for complex objects

## Exception handling

```python
# ❌ Bare except
try:
    result = risky()
except:
    pass

# ❌ Catch-all silently
except Exception:
    pass

# ✅ Specific exceptions, always log
try:
    result = risky()
except ValueError as e:
    logger.error("Invalid value in risky()", exc_info=True)
    raise ServiceError("Processing failed") from e
except requests.Timeout:
    logger.warning("Timeout calling external service")
    raise
```

- Never use bare `except:`
- Never silently swallow exceptions
- Use `raise ... from e` to preserve original traceback

## Imports

```python
# Order: stdlib → third party → local
import os
import sys

import requests
from sqlalchemy import Column

from app.models import User
from app.utils import validate
```

- No wildcard imports (`from module import *`)
- No circular imports — restructure if needed
- Group with blank lines between sections

## F-strings only

```python
# ❌ Old style
"Hello %s" % name
"Hello {}".format(name)

# ✅ Always f-strings
f"Hello {name}"
```

## Mutable defaults — Never

```python
# ❌ Shared mutable default — classic Python bug
def process(items=[]):
    items.append(1)

# ✅ None sentinel
def process(items: Optional[list] = None) -> list:
    if items is None:
        items = []
    items.append(1)
    return items
```

## Async (FastAPI / async code)

```python
# ❌ Blocking call inside async function
async def get_data():
    result = requests.get(url)  # blocks event loop!

# ✅ Use async client
async def get_data():
    async with httpx.AsyncClient() as client:
        result = await client.get(url)
```

- Never call blocking I/O inside `async def`
- Use `asyncio.gather()` for parallel coroutines
- Use `asyncio.run()` only at top-level entry point

## Testing

```python
# Use pytest, not unittest
# Fixtures over setUp/tearDown
# Parametrize over copy-paste

@pytest.mark.parametrize("email,valid", [
    ("user@example.com", True),
    ("notanemail", False),
    ("", False),
])
def test_email_validation(email: str, valid: bool):
    assert validate_email(email) == valid
```

## Linting standards

- `ruff` for linting (replaces flake8 + isort + many others)
- `mypy` or `pyright` for type checking — must pass in CI
- Line length: 120 chars (not 79 — that's 1979 calling)
