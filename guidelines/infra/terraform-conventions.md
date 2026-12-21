# Terraform Conventions

## Variables and Secrets

- Inputs in `variables.tf`; values in `terraform.tfvars` (git-ignored) or `-var-file`. Commit only
  `*.tfvars.example`.
- No hardcoded project ids, regions or names inside resources; derive names from variables
  (`"${var.project_name}-api-${var.environment}"`).
- Never commit secrets, state files or keys. Sensitive inputs come from `TF_VAR_*` env vars and
  are declared `sensitive = true` (variables and outputs).
- Secret **values** (e.g. `DATABASE_URL`) are never in Terraform: create the Secret Manager secret
  in Terraform, add the version by hand (`gcloud secrets versions add`).

## Code Quality

- `terraform fmt -recursive` and `terraform validate` before committing (CI runs both).
- Pin provider versions in `required_providers`; commit `.terraform.lock.hcl`.
- Consistent naming: include project and environment in resource names.
- Prefer `for_each` over `count` for anything keyed by name.

## State

- Remote state in a GCS bucket with versioning; one state per stack/environment.
- Never edit state by hand; use `terraform state mv` / `import` blocks and note why in the PR.

## IAM and Security

- Least privilege: grant specific roles to specific service accounts; no `roles/owner` /
  `roles/editor` to automation.
- CI authenticates with Workload Identity Federation, never JSON keys.

## Before Apply

- Always `terraform plan` and read it, especially for production.
- Check the target workspace / var-file before applying.
- Export provider credentials (e.g. `GITHUB_TOKEN`, `GITHUB_OWNER` for the GitHub provider)
  explicitly so they don't fall back to some unrelated local login.

## Structure

See `infra/README.md` for the stacks. Shared resources (Artifact Registry, WIF, service accounts,
GitHub variables) live apart from per-environment resources (Cloud Run service, migrate job,
secrets).
