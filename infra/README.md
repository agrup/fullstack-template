# Infrastructure (Terraform on GCP)

Two Terraform roots, both with remote state in one GCS bucket:

| Root | State | What it creates |
|---|---|---|
| `global/` | `global/default.tfstate` (single state) | Project APIs, state bucket, Artifact Registry repo `myapp`, GitHub Actions deployer SA + Workload Identity Federation (restricted to your repo), GitHub repo variables/secrets, GitHub Environments `stage` and `production`, optional billing budget |
| `services/` | `services/<workspace>.tfstate` (workspace = env) | Per env: runtime SA, Secret Manager secret `myapp-database-url-<env>` (container only), Cloud Run service `myapp-api-<env>`, Cloud Run Job `myapp-migrate-<env>` (`alembic upgrade head`), public invoker |

```
infra/
├── global/
│   ├── modules/{storage,artifact_registry,github_actions}/
│   ├── backend.hcl.example  terraform.tfvars.example
├── services/
│   ├── modules/backend/
│   ├── backend.hcl.example
│   ├── stage/terraform.tfvars.example
│   └── production/terraform.tfvars.example
└── scripts/tf.sh            # init + workspace + -var-file wrapper
```

There is no per-environment GitHub secrets root: CI only needs the repo-level values below, the
environment name gives the Cloud Run names, and `DATABASE_URL` lives in Secret Manager, not GitHub.

## Prerequisites

- Terraform >= 1.5, `gcloud`, a GCP project with billing enabled and you as Owner.
- `gcloud auth application-default login` (Terraform uses ADC).
- `export GITHUB_TOKEN=...` — a **classic** PAT with `repo` scope from an admin of the repo
  (fine-grained PATs tend to 404 with the GitHub provider). Never put it in a tfvars file.
- Copy every `*.example` you need to its real name (`backend.hcl`, `terraform.tfvars`); those are
  gitignored.

## 1. Bootstrap the state bucket (once)

The bucket that stores state is itself managed by `global/`, so the first apply uses local state
and then migrates it into the bucket:

```bash
cp global/backend.hcl.example global/backend.hcl          # set bucket
cp global/terraform.tfvars.example global/terraform.tfvars  # same bucket name
scripts/tf.sh global bootstrap
```

`bootstrap` writes a temporary `*_override.tf` with a local backend, applies only `module.storage`,
removes the override and runs `terraform init -migrate-state -backend-config=backend.hcl`.
(Alternative: create the bucket with `gcloud storage buckets create` and `terraform import` it.)

## 2. Apply global

```bash
scripts/tf.sh global apply
scripts/tf.sh global output   # deployer_service_account_email, workload_identity_provider, ...
```

It creates in GitHub:

- repo variables `GCP_PROJECT_ID`, `GCP_REGION`, `ARTIFACT_REGISTRY_REPO`
- repo secrets `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`
- Environments `stage` and `production`. Protection rules (branch policy `stage`/`main`, reviewers,
  wait timer) are behind `enable_environment_protection`: GitHub rejects them (422) on private
  repos of the Free plan.

The deployer SA gets only: `artifactregistry.writer` on the repo, `run.developer` on the project
and (from `services/`) `iam.serviceAccountUser` on each runtime SA. It has no Secret Manager access.

## 3. Apply services, per environment

```bash
cp services/backend.hcl.example services/backend.hcl
cp services/stage/terraform.tfvars.example services/stage/terraform.tfvars   # deployer SA from step 2
```

Cloud Run reads the secret's `latest` version when it creates a revision, so the secret needs a
value **before** the service exists. First apply only the secret, add the value by hand, then
apply everything:

```bash
scripts/tf.sh services stage apply -target=module.backend.google_secret_manager_secret.database_url

printf '%s' 'postgresql+asyncpg://USER:PASSWORD@HOST:5432/DB' \
  | gcloud secrets versions add myapp-database-url-stage --data-file=-

scripts/tf.sh services stage apply
```

Repeat with `production`. The value never goes through Terraform, so it is not in tfstate.
Rotate it the same way (`gcloud secrets versions add`) and redeploy: running instances keep the
old value until they restart.

Which database is up to you (Cloud SQL, Supabase, Neon, ...). Use an `asyncpg` URL; for poolers
in transaction mode run migrations against a session-mode URL.

The service starts with Google's public `hello` image (it answers 200 on any path, so the
`/api/v1/health` probes pass); the first CD run replaces it. The container must listen on `$PORT`
(8080 on Cloud Run).

## What CD expects

On push to `stage` (env `stage`) or `main` (env `production`), with `id-token: write`:

1. Authenticate with `google-github-actions/auth` using `secrets.GCP_WORKLOAD_IDENTITY_PROVIDER`
   and `secrets.GCP_SERVICE_ACCOUNT`.
2. Build and push `${GCP_REGION}-docker.pkg.dev/${GCP_PROJECT_ID}/${ARTIFACT_REGISTRY_REPO}/api:${GITHUB_SHA}`.
3. `gcloud run jobs update myapp-migrate-<env> --image ...` then
   `gcloud run jobs execute myapp-migrate-<env> --wait`.
4. `gcloud run deploy myapp-api-<env> --image ... --region ${GCP_REGION}` with neither
   `--allow-unauthenticated` nor `--no-allow-unauthenticated`: the public invoker is owned by
   Terraform, and the deployer (`run.developer`) cannot change IAM policies.

Terraform ignores the image of the service and the job (`lifecycle.ignore_changes`), so applies
never roll back what CD deployed. Env vars are owned by Terraform: change them in tfvars, not in CD.

## Day-to-day

```bash
scripts/tf.sh services production plan
terraform fmt -recursive infra                     # CI runs fmt -check
(cd infra/services && terraform init -backend=false && terraform validate)
```

Lock files (`.terraform.lock.hcl`) are committed with hashes for linux, macOS and Windows.
