# Type Hinting (Python 3.12+)

- Annotate every parameter and return type (including `-> None`).
- Annotate variables when it helps the reader or the type checker.
- Avoid `Any`, `Optional`, `Union`, `List`, `Dict` from `typing` unless genuinely justified.
- Built-in generics: `list[str]`, `dict[str, int]`, `tuple[str, int]`.
- Unions with `|`: `str | None`.
- `Self` for methods returning their own class; `Protocol` for interfaces.
- The type checker runs in CI; don't silence it with `# type: ignore` without a reason comment.

## Examples

```python
# Avoid
from typing import List, Optional
def search(term: Optional[str] = None) -> List:
    ...

# Prefer
async def search_items(owner_uid: str, term: str | None = None) -> list[Item]:
    ...
```
