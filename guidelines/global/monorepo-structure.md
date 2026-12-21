# Monorepo Structure

| Path | Contents |
|---|---|
| `back/` | FastAPI API (Python, uv). Modules under `back/src/<module>/`, HTTP in `back/src/api/v1/` |
| `back/src/alembic/versions/` | Alembic revisions (the only place schema changes live) |
| `front/` | Vite + React + TypeScript + antd SPA |
| `infra/` | Terraform for GCP (Cloud Run, Artifact Registry, WIF, secrets) |
| `.github/workflows/` | CI/CD per area: `back-*`, `front-*`, `infra-*` |
| `plans/` | Implementation plans (see `agent-workflow.md`) |
| `guidelines/` | These conventions, shared by every AI tool |
| `scripts/` | Repo-level helper scripts |

## Rules

- Each area is self-contained with its own dependencies and tooling.
- No imports across areas. The only contract between `back/` and `front/` is the OpenAPI schema
  (`/openapi.json` → generated front types).
- Root `Makefile` and `docker-compose.yml` orchestrate local development (Postgres, Firebase
  Auth emulator); keep area-specific commands inside each area.
- Document shared resources or conventions here or in the area README, not in code comments.
