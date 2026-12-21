# Clean Architecture

## Layout

```
back/src/<module>/
  domain/           # entities.py, repositories.py (Protocols + domain errors) — no framework imports
  application/      # use_cases.py — depends only on domain
  infrastructure/   # models.py (SQLAlchemy), sqlalchemy_repository.py
back/src/api/v1/
  routers/          # FastAPI routers, one file per module
  schemas/          # Pydantic request/response models
  dependencies/     # Depends() factories: db session, auth, use cases
back/src/core/      # config, database engine, security (token verification)
```

## Dependency Rule

Dependencies point **inward only**: `api → application → domain ← infrastructure`.

- `domain/` imports nothing from FastAPI, SQLAlchemy, Pydantic or Firebase.
- `application/` imports from `domain/` only.
- Routers call use cases, never repositories or the DB session directly.

## Domain

```python
# back/src/items/domain/repositories.py
class ItemNotFoundError(Exception): ...


class IItemRepository(Protocol):
    """Every method is scoped by owner_uid; there is no unscoped access."""

    async def get(self, owner_uid: str, item_id: int) -> Item: ...
    async def create(self, owner_uid: str, name: str, description: str | None) -> Item: ...
```

## Application

One class per use case, dependencies injected through `__init__`:

```python
# back/src/items/application/use_cases.py
class CreateItemUseCase:
    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(self, owner_uid: str, name: str, description: str | None = None) -> Item:
        return await self._repo.create(owner_uid, name.strip(), description)
```

## Infrastructure and API

- `SqlAlchemyItemRepository` implements `IItemRepository`; ORM models stay in this layer and are
  registered in `back/src/models.py` so Alembic sees them.
- Routers map schemas → use case arguments and entities → response schemas, and translate domain
  errors (`ItemNotFoundError` → 404). `owner_uid` comes from the token, never from the body.

## What NOT to do

- No business logic in routers or Pydantic schemas.
- No ORM models or sessions in `application/` or `domain/`.
- No `import fastapi` in `domain/` or `application/`.
