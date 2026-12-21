# Guidelines

Shared coding conventions for humans and AI assistants working on this repo. Each file is short
and self-contained; read the ones that match the area you are touching.

## Global
- [agent-workflow.md](global/agent-workflow.md) — analyze → plan in `plans/` → implement.
- [tdd-workflow.md](global/tdd-workflow.md) — red-green-refactor, AAA, fakes over mocks.
- [git-conventions.md](global/git-conventions.md) — conventional commits, branches, PRs.
- [language-output.md](global/language-output.md) — English for code, comments, commits.
- [monorepo-structure.md](global/monorepo-structure.md) — `back/`, `front/`, `infra/` and the rest.
- [descriptive-variable-names.md](global/descriptive-variable-names.md) — no single-letter names.

## Backend (`back/`)
- [clean-architecture.md](backend/clean-architecture.md) — domain / application / infrastructure.
- [modular-design-principles.md](backend/modular-design-principles.md) — SRP without over-engineering.
- [api-conventions.md](backend/api-conventions.md) — FastAPI routes, errors, response models.
- [database-patterns.md](backend/database-patterns.md) — SQLAlchemy 2.0 async.
- [auth.md](backend/auth.md) — Firebase ID tokens, emulator, test overrides.
- [logging.md](backend/logging.md) — structlog, levels, bound context.
- [type-hinting.md](backend/type-hinting.md) — modern Python typing.
- [structured-import-order.md](backend/structured-import-order.md) — absolute imports, 3 groups.

## Migrations
- [immutable-migrations.md](migrations/immutable-migrations.md) — Alembic revisions are append-only.

## Frontend (`front/`)
- [typescript-standards.md](frontend/typescript-standards.md)
- [react-patterns.md](frontend/react-patterns.md)
- [component-structure.md](frontend/component-structure.md)
- [async-await-patterns.md](frontend/async-await-patterns.md)
- [api-layer.md](frontend/api-layer.md) — generated OpenAPI types, react-query hooks.
- [styling-conventions.md](frontend/styling-conventions.md) — antd theme tokens.
- [eslint-and-formatting.md](frontend/eslint-and-formatting.md)

## Infra (`infra/`)
- [terraform-conventions.md](infra/terraform-conventions.md)
- [gcp-deployment.md](infra/gcp-deployment.md) — Cloud Run, Artifact Registry, WIF, secrets.

Add a rule here only when it is not the tool's default behavior and the team actually follows it.
