# Repository variables, secrets and Environments consumed by the CD workflows.
# Names are part of the template contract (CONTRACT.md): do not rename without updating the workflows.

resource "github_actions_variable" "gcp_project_id" {
  repository    = var.github_repo
  variable_name = "GCP_PROJECT_ID"
  value         = var.gcp_project_id
}

resource "github_actions_variable" "gcp_region" {
  repository    = var.github_repo
  variable_name = "GCP_REGION"
  value         = var.gcp_region
}

resource "github_actions_variable" "artifact_registry_repo" {
  repository    = var.github_repo
  variable_name = "ARTIFACT_REGISTRY_REPO"
  value         = var.artifact_registry_repository_id
}

resource "github_actions_secret" "workload_identity_provider" {
  repository      = var.github_repo
  secret_name     = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  plaintext_value = google_iam_workload_identity_pool_provider.github.name
}

resource "github_actions_secret" "service_account" {
  repository      = var.github_repo
  secret_name     = "GCP_SERVICE_ACCOUNT"
  plaintext_value = google_service_account.deployer.email
}

# Environments: branch "stage" deploys to stage, "main" to production.
locals {
  environments = {
    stage      = "stage"
    production = "main"
  }
}

resource "github_repository_environment" "env" {
  for_each = local.environments

  repository  = var.github_repo
  environment = each.key

  # Protection rules return 422 on private repos of the GitHub Free plan, hence the flag.
  wait_timer = var.enable_environment_protection && each.key == "production" ? var.production_wait_timer_minutes : null

  dynamic "reviewers" {
    for_each = var.enable_environment_protection && each.key == "production" && length(var.production_reviewer_ids) > 0 ? [1] : []
    content {
      users = var.production_reviewer_ids
    }
  }

  dynamic "deployment_branch_policy" {
    for_each = var.enable_environment_protection ? [1] : []
    content {
      protected_branches     = false
      custom_branch_policies = true
    }
  }
}

resource "github_repository_environment_deployment_policy" "branch" {
  for_each = var.enable_environment_protection ? local.environments : {}

  repository     = var.github_repo
  environment    = github_repository_environment.env[each.key].environment
  branch_pattern = each.value
}
