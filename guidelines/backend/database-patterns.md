# Database Patterns (SQLAlchemy 2.0, async)

## Models

- Declarative models with `Mapped[...]` / `mapped_column`.
- ORM models live in `infrastructure/`, never in `domain/`. Repositories convert rows to domain
  entities before returning them.
- Every table gets a primary key, `created_at` / `updated_at` (server defaults), and explicit
  constraints (`nullable`, lengths, FKs, uniques) — the DB enforces invariants too.

## Queries

- `AsyncSession` + `select()` style; no legacy `session.query()`.
- Scope every query by owner where data is per user (`where(ItemModel.owner_uid == owner_uid)`).
- Avoid N+1: use `selectinload` / `joinedload` for relationships you read.
- Raw SQL only when the ORM cannot express it; always with bound parameters, never f-strings.

## Sessions and Transactions

- One session per request via a FastAPI dependency.
- Keep transactions short; no network calls while a transaction is open.
- Commit in one place (see `api-conventions.md`); repositories `flush()`, they don't commit.

## Schema Changes

- Only through Alembic revisions in `back/src/alembic/versions/` (see
  `migrations/immutable-migrations.md`).
- After changing models, generate a revision and **review it by hand**: autogenerate misses
  some changes (server defaults, check constraints, renames look like drop + add).

## Tests

- Integration tests run against the real `app_test` database; the schema is dropped and recreated from the models for every
  test, so never point it at a database you care about.
