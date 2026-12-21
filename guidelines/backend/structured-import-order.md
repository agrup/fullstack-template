# Import Order (Python)

## Absolute Imports Only

Import from the package root used by `back/` (see `back/pyproject.toml`). No relative imports.

```python
# Prefer
from src.items.domain.entities import Item

# Avoid
from .item import Item
from ..domain import Item
```

## Three Groups, Separated by Blank Lines

1. **Standard library**: `import os`, `from datetime import datetime`
2. **Third-party**: `from fastapi import APIRouter`, `from sqlalchemy import select`
3. **Local**: `from src.items.domain.entities import Item`

Within each group: `import x` lines first, then `from x import y`, alphabetical.
The linter (ruff `I` rules) enforces this; run the formatter instead of ordering by hand.

## Example

```python
import os
from datetime import datetime

from fastapi import APIRouter, Depends
from pydantic import BaseModel

from src.items.application.use_cases import CreateItemUseCase
from src.items.domain.entities import Item
```
