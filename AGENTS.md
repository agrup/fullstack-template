# Agent instructions

Monorepo: `back/` (FastAPI), `front/` (Vite + React), `infra/` (Terraform on GCP).
Conventions live in `guidelines/` — read the ones for the area you touch before changing code:

- Always: `guidelines/global/*.md`
- `back/`: `guidelines/backend/*.md`, and `guidelines/migrations/*.md` for schema changes
- `front/`: `guidelines/frontend/*.md`
- `infra/`: `guidelines/infra/*.md`

## Before saying a change is done

- back: `make check-back` and `make test-back` (needs `make up`)
- front: `make check-front` and `make test-front`
- infra: `make check-infra` and `terraform validate` in the root you changed
- An API change also means `make api-types` and committing `front/src/types/api.ts`.

## Never

- Commit `.env`, real `*.tfvars`, `backend.hcl`, tfstate or service-account keys.
- Edit an Alembic revision that already ran in stage or production: add a new one.
