# Workload Identity Federation: GitHub's OIDC token is exchanged for a short-lived token of the
# deployer SA. Restricted twice to the one repository: the provider's attribute_condition rejects
# tokens from any other repo, and the IAM binding only trusts principals with that repository.

locals {
  repository_lower = lower("${var.github_owner}/${var.github_repo}")
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = var.gcp_project_id
  workload_identity_pool_id = "${var.app_name}-github"
  display_name              = "GitHub Actions (${var.app_name})"
  description               = "OIDC identities from GitHub Actions"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.gcp_project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "GitHub Actions OIDC"

  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.actor"            = "assertion.actor"
    "attribute.ref"              = "assertion.ref"
    "attribute.repository"       = "assertion.repository.lowerAscii()"
    "attribute.repository_owner" = "assertion.repository_owner"
  }

  # Owner/repo casing in the token may differ from the configured value: compare lowercased.
  attribute_condition = "assertion.repository.lowerAscii() == '${local.repository_lower}'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "deployer_wif" {
  service_account_id = google_service_account.deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${local.repository_lower}"
}
