# TDD: Red-Green-Refactor

## Cycle

1. **Red** — write a failing test that describes the behavior. Run it and confirm it fails for
   the right reason (not an import or syntax error).
2. **Green** — write the **minimal** code to make it pass.
3. **Refactor** — clean up while keeping tests green; rerun after each change.

## Rules

- No production code without a failing test first.
- Never commit with failing tests.
- Test **behavior**, not implementation (no private methods or internal state).
- Test names describe behavior: `test_create_item_strips_surrounding_whitespace`.

## Structure (AAA)

```python
async def test_create_item_assigns_owner_from_caller() -> None:
    # Arrange
    repository = InMemoryItemRepository()
    use_case = CreateItemUseCase(repository)

    # Act
    item = await use_case.execute(owner_uid="uid-1", name="First", description=None)

    # Assert
    assert (await repository.get("uid-1", item.id)) == item
```

## Test Types (back)

| Type | Location | I/O |
|---|---|---|
| Unit | `back/tests/unit/` | none — in-memory fakes |
| Integration | `back/tests/integration/` | real Postgres test DB (`app_test`), HTTP via test client |

- `domain/` and `application/` → unit tests with fakes.
- `infrastructure/` (repositories, routers) → integration tests against the real test DB.
  Never mock the database in integration tests.
- Auth is overridden in tests (see `backend/auth.md`), not mocked per call.

## Fakes vs Mocks

Prefer **fakes** (small in-memory implementations of domain interfaces) over mocks. Mocks are
acceptable only to assert interactions with an external side effect (e.g. an email was sent).

## Frontend

Vitest + Testing Library: test what the user sees and does (`getByRole`, user events), not
component internals. Mock the network at the API layer, not inside components.
