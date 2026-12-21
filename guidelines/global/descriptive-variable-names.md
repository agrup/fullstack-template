# Descriptive Variable and Parameter Names

Prefer names that describe intent or content, not single-letter abbreviations.

## Avoid

- Single-letter names for locals, parameters, and intermediate values (`x`, `r`, `d`, `n`, `o`).
- Cryptic abbreviations unless they are standard in this codebase.

## Acceptable Exceptions (sparingly)

- **Index in a tiny loop**: `i`, `j` in very short numeric loops. Prefer `row_index` when the
  index has meaning.
- **Unused bindings**: `_` or `_rest`.
- **Formulas**: symbols that match an external spec, documented nearby.

## Prefer Instead

- **Events**: `event`, not `e`.
- **Errors**: `error` or `cause`, not `e` (in `except` / `catch`).
- **Records / rows**: `row`, `record`, `payload`, `item`, not `r` or `o`.
- **Results / responses**: `result`, `response`, `parsed`, not `r` or `res`.

## Example

```python
# Avoid
def names(rows):
    return [r.name for r in rows]

# Prefer
def item_names(items: list[Item]) -> list[str]:
    return [item.name for item in items]
```

Function names should state what the function does or returns.
