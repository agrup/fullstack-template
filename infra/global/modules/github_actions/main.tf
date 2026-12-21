# Service account impersonated by GitHub Actions (via WIF, no JSON keys) to build, push and deploy.
#
# Least privilege:
#   - artifactregistry.writer on the one Docker repo (push images).
#   - run.developer on the project (deploy services, update and execute Cloud Run Jobs). It cannot
#     change IAM policies, so the public invoker binding stays owned by Terraform.
#   - iam.serviceAccountUser ("act as") is granted per runtime SA in services/, not project-wide.
#   - No Secret Manager access: secrets are read at runtime by the runtime SA, never by CI.

resource "google_service_account" "deployer" {
  project      = var.gcp_project_id
  account_id   = "${var.app_name}-github-deployer"
  display_name = "GitHub Actions deployer (${var.app_name})"
}

resource "google_artifact_registry_repository_iam_member" "deployer_writer" {
  project    = var.gcp_project_id
  location   = var.artifact_registry_location
  repository = var.artifact_registry_repository_id
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.deployer.email}"
}

resource "google_project_iam_member" "deployer_run_developer" {
  project = var.gcp_project_id
  role    = "roles/run.developer"
  member  = "serviceAccount:${google_service_account.deployer.email}"
}
