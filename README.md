# My App — fullstack template

A monorepo template to start a product with:

| | Stack |
|---|---|
| `back/` | FastAPI · Python 3.13 · uv · SQLAlchemy 2 (async) · Alembic · Postgres · Firebase Auth · structlog · OpenTelemetry (optional) |
| `front/` | Vite · React 18 · TypeScript · antd 5 · TanStack Query · axios · Firebase Auth · Vitest |
| `infra/` | Terraform · GCP (Cloud Run, Artifact Registry, Secret Manager, Workload Identity Federation) · GitHub Environments |
| CI/CD | GitHub Actions: lint + typecheck + tests per area; back CD builds the image, runs migrations as a Cloud Run Job, deploys |

It ships one example module, **items**, wired end to end: a clean-architecture back module (domain → application →
infrastructure → API), an Alembic migration, unit + integration tests, and a front screen with login, list, create,
edit and delete. Copy it to add your own modules.

## Start a project from this template

```bash
git clone <this repo> acme && cd acme      # or "Use this template" on GitHub
scripts/rename-project.sh acme "Acme"      # replaces myapp / My App everywhere
make install                               # uv sync + npm install + .env files from the examples
```

## Run locally

Requires Docker, [uv](https://docs.astral.sh/uv/) and Node 22.

```bash
make up          # Postgres :5432 (+ app_test db) and Firebase Auth emulator :9099 (UI :4000)
make migrate     # create the schema
make run         # API on :8000  — docs at /docs
make front       # app on :5173  — "Create account" works against the emulator
```

If port 5432 is taken: `POSTGRES_PORT=5433 make up` and change the port in `back/.env`.

`make token` prints an emulator ID token to call the API by hand:

```bash
curl -H "Authorization: Bearer $(make -s token)" localhost:8000/api/v1/items
```

## Checks

```bash
make check       # ruff + pyright, eslint + tsc, terraform fmt
make test        # back unit + integration (needs `make up`), front vitest
make api-types   # regenerate front/src/types/api.ts after changing the API
make help        # everything else
```

## Deploy

1. Follow `infra/README.md`: bootstrap the state bucket, apply `global/` (Artifact Registry, WIF, GitHub secrets and
   environments), then `services/` per workspace (`stage`, `production`), and load the `DATABASE_URL` secret by hand.
   The database itself is your choice (Cloud SQL, Neon, Supabase, …).
2. Push to `stage` → deploys stage; push to `main` → deploys production (`.github/workflows/back-cd.yml`).
3. The front builds to static files (`front/` → `npm run build`); deploy `dist/` to Vercel, Netlify, Firebase Hosting
   or the included nginx `Dockerfile`, setting `VITE_API_URL` and the `VITE_FIREBASE_*` values of your Firebase project.

## Layout

```
back/         API — see back/README.md (how to add a module)
front/        web app — see front/README.md
infra/        Terraform — see infra/README.md
guidelines/   coding conventions for humans and AI agents (indexed in guidelines/README.md)
docker/       local Postgres init + Firebase emulator image
scripts/      rename-project.sh
AGENTS.md     instructions for coding agents (CLAUDE.md points here)
```
