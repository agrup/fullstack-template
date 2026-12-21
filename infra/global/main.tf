# Resources shared by every environment. Applied once, single state (prefix "global").

locals {
  github_owner     = split("/", var.github_repository)[0]
  github_repo_name = split("/", var.github_repository)[1]

  required_apis = [
    "artifactregistry.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "sts.googleapis.com",
  ]
}

data "google_project" "this" {
  project_id = var.gcp_project_id
}

resource "google_project_service" "required" {
  for_each = toset(local.required_apis)

  project            = var.gcp_project_id
  service            = each.value
  disable_on_destroy = false
}

module "storage" {
  source = "./modules/storage"

  gcp_project_id      = var.gcp_project_id
  bucket_name         = var.terraform_state_bucket_name
  location            = var.gcp_region
  state_object_admins = var.state_object_admins
}

module "artifact_registry" {
  source = "./modules/artifact_registry"

  gcp_project_id = var.gcp_project_id
  gcp_region     = var.gcp_region
  repository_id  = var.artifact_registry_repository_id
  keep_count     = var.artifact_registry_keep_count

  depends_on = [google_project_service.required]
}

module "github_actions" {
  source = "./modules/github_actions"

  app_name                        = var.app_name
  gcp_project_id                  = var.gcp_project_id
  gcp_region                      = var.gcp_region
  github_owner                    = local.github_owner
  github_repo                     = local.github_repo_name
  artifact_registry_repository_id = module.artifact_registry.repository_id
  artifact_registry_location      = module.artifact_registry.location

  enable_environment_protection = var.enable_environment_protection
  production_reviewer_ids       = var.production_reviewer_ids
  production_wait_timer_minutes = var.production_wait_timer_minutes

  depends_on = [google_project_service.required]
}
