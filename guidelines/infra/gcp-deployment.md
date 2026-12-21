# GCP Deployment (Cloud Run)

## Pieces

| Piece | Name |
|---|---|
| Artifact Registry (docker) | repo `myapp`, image `api`, tag = git SHA |
| Cloud Run service | `myapp-api-<env>` (`stage`, `production`) |
| Migration job | Cloud Run Job `myapp-migrate-<env>` (`alembic upgrade head`) |
| Runtime secret | Secret Manager `myapp-database-url-<env>` → `DATABASE_URL` |
| CI auth | Workload Identity Federation → deploy service account |

## Flow

1. Push to `stage` / `main` → `back-cd.yml` builds the image and pushes it.
2. The migration job runs with the new image; deploy aborts if it fails.
3. The service is deployed with the same image tag.

GitHub repo variables (`GCP_PROJECT_ID`, `GCP_REGION`, `ARTIFACT_REGISTRY_REPO`), secrets
(`GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`) and the `stage` / `production`
Environments are created by Terraform; don't create them by hand.

## Rules

- **Scale to zero**: `min-instances=0`, low `max-instances`, to keep cost near zero. Raise only
  with a measured reason.
- **Cold starts**: keep the import path light and do no network work at import time; the
  `/api/v1/health` probe must answer fast.
- **Public invocation**: the API does its own Firebase-token auth, so the service allows
  unauthenticated invocation (`allUsers` invoker). Deploying with `--no-allow-unauthenticated`
  returns 403 for every client.
- **Secrets**: only real secrets go to Secret Manager; non-sensitive config (`ENV`,
  `FIREBASE_PROJECT_ID`, `ALLOWED_ORIGINS`, `LOG_LEVEL`) is plain env vars.
- **Images**: Artifact Registry cleanup policy keeps the last few images per tag prefix.
- **Budget**: set a billing budget alert on the project from day one.
- **Rollback**: redeploy the previous image tag; never "fix forward" by editing a merged
  migration (see `migrations/immutable-migrations.md`).

## Firebase

- One Firebase project per environment, or one shared — decide up front and keep
  `FIREBASE_PROJECT_ID` consistent between front and back.
- Credentials on Cloud Run come from the service account (ADC); no key files in images or repos.
