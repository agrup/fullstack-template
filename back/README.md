# My App — backend

FastAPI (Python 3.13, [uv](https://docs.astral.sh/uv/)) with one module per feature in clean architecture,
async SQLAlchemy + Alembic on Postgres, and Firebase Authentication (ID tokens verified with firebase-admin).

## Run locally

From the repo root, `make up` starts Postgres (:5432) and the Firebase Auth emulator (:9099). Then:

```bash
cd back
uv sync                         # installs runtime + dev deps into .venv
cp .env.example .env            # defaults point at the local services
./scripts/migrate.sh            # alembic upgrade head
uv run uvicorn src.main:app --reload --port 8000
```

- Docs: `localhost:8000/docs` · OpenAPI: `localhost:8000/openapi.json`
- Token for curl: `TOKEN=$(./scripts/get_dev_token.sh)` (signs up / in `dev@example.com` on the emulator), then
  `curl -H "Authorization: Bearer $TOKEN" localhost:8000/api/v1/me`.

## Checks and tests

```bash
uv run ruff check . && uv run ruff format --check . && uv run pyright
./scripts/test.sh               # pytest + coverage
```

`tests/unit` test use cases against an in-memory fake repository. `tests/integration` hit the API with
httpx against a real Postgres at `TEST_DATABASE_URL` (default: the `app_test` database of `make up`); each
test creates and drops the schema, so that database belongs to the suite. Auth is replaced by a fixed uid
(`as_user()` fixture) except in the 401 tests.

## Layout

```
src/
  main.py                    app factory: routers, middlewares, CORS, tracing
  core/                      config (pydantic-settings), database, security (Firebase), trace (OTel)
  api/v1/                    router.py, routers/, schemas/, dependencies/ (auth, db, use-case wiring)
  items/                     example module
    domain/                  entities.py (dataclasses), repositories.py (Protocol + errors)
    application/             use_cases.py (one class per action, depends on the Protocol only)
    infrastructure/          models.py (SQLAlchemy), sqlalchemy_repository.py
  models.py                  imports every model for Alembic autogenerate
  alembic.ini, alembic/      migrations (run from back/src)
```

## Add a module

1. `src/<module>/domain/entities.py` and `domain/repositories.py` (a `Protocol` and the domain errors).
2. `src/<module>/application/use_cases.py`: one class per action, constructor takes the repository Protocol.
3. `src/<module>/infrastructure/models.py` + `sqlalchemy_repository.py`; register the model in `src/models.py`.
4. `src/api/v1/schemas/<module>.py`, `dependencies/<module>.py` (wires session → repo → use case) and
   `routers/<module>.py`; include the router in `src/api/v1/router.py`. Map domain errors to HTTP in the router.
5. `./scripts/makemigrations.sh "add <module>"`, read the generated revision, `./scripts/migrate.sh`.
6. Unit tests with an in-memory fake repo, integration tests through the API.

Never edit a revision that already ran in stage or production: add a new one.

## Configuration

See `.env.example`. In Cloud Run, `DATABASE_URL` comes from Secret Manager (`myapp-database-url-<env>`) and
`FIREBASE_AUTH_EMULATOR_HOST` must be empty. `OTEL_EXPORTER_OTLP_ENDPOINT` (OTLP/HTTP) turns tracing on.

## Deploy

`.github/workflows/back-cd.yml`: on push to `stage`/`main` it builds the image, pushes it to Artifact Registry
(`api:<sha>`), runs `alembic upgrade head` as the Cloud Run Job `myapp-migrate-<env>` and deploys
`myapp-api-<env>`. The image sets `ALEMBIC_CONFIG`, so the job just runs `alembic upgrade head`.
