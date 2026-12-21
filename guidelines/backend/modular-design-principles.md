# Modular Design Principles

- **Single Responsibility**: one reason to change per module, class or function.
- Avoid **over-engineering**: split only when it improves clarity, reuse or testability.
- One module per bounded feature (`items`, `users`, …), each with `domain/`, `application/`,
  `infrastructure/`; its HTTP surface lives in `api/v1/` (see `clean-architecture.md`).
- Cross-cutting code (settings, DB engine, token verification) lives in `back/src/core/`, not
  copied into each feature.
- Don't create separate files unless they evolve independently.

## Checklist

- Can the module be used without knowing its internals?
- Does it hide details behind a small interface?
- Would the next feature bloat it, or does it have a natural place to go?

## Examples

```
✅ items/application/use_cases.py   — one class per use case, split once the file grows
❌ items/application/item_creator_factory_builder.py — indirection with no payoff

✅ items/infrastructure/sqlalchemy_repository.py     — SQLAlchemy implementation
❌ items/infrastructure/repository_helpers_utils.py  — too fragmented
```

## Adding a Module

Copy the shape of `items`: entity + repository protocol, one use case per operation, repository
and ORM model (registered in `back/src/models.py`), router + schemas + dependencies under
`api/v1/`, an Alembic revision, unit tests for use cases, integration tests for the router.
