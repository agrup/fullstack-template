variable "app_name" {
  description = "Short app name used as a prefix for every resource name."
  type        = string
  default     = "myapp"
}

variable "gcp_project_id" {
  description = "GCP project id (e.g. my-gcp-project)."
  type        = string
}

variable "gcp_region" {
  description = "Region for Artifact Registry, the state bucket and Cloud Run."
  type        = string
  default     = "us-central1"
}

variable "github_repository" {
  description = "GitHub repository as owner/name (e.g. my-github-org/myapp). Only this repo can use the WIF provider."
  type        = string

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "github_repository must look like owner/name."
  }
}

variable "terraform_state_bucket_name" {
  description = "GCS bucket for Terraform state (globally unique). Must match backend.hcl."
  type        = string
}

variable "state_object_admins" {
  description = "IAM members (user:you@example.com) that keep objectAdmin on the state bucket."
  type        = list(string)
  default     = []
}

variable "artifact_registry_repository_id" {
  description = "Artifact Registry Docker repository id (exposed to CI as ARTIFACT_REGISTRY_REPO)."
  type        = string
  default     = "myapp"
}

variable "artifact_registry_keep_count" {
  description = "How many most recent image versions to keep; older ones are deleted (keeps storage in the free tier)."
  type        = number
  default     = 5
}

variable "enable_environment_protection" {
  description = "Add branch policies, reviewers and wait timer to the GitHub Environments. Requires a public repo or a paid GitHub plan."
  type        = bool
  default     = false
}

variable "production_reviewer_ids" {
  description = "Numeric GitHub user ids that must approve production deployments (only with enable_environment_protection)."
  type        = list(number)
  default     = []
}

variable "production_wait_timer_minutes" {
  description = "Minutes to wait before a production deployment starts (only with enable_environment_protection)."
  type        = number
  default     = 0
}

variable "enable_billing_budget" {
  description = "Create a billing budget with email alerts for this project."
  type        = bool
  default     = false
}

variable "billing_account_id" {
  description = "Billing account id (gcloud billing accounts list). Required when enable_billing_budget = true."
  type        = string
  default     = null
}

variable "billing_alert_email" {
  description = "Email that receives budget alerts. Required when enable_billing_budget = true."
  type        = string
  default     = null
}

variable "billing_budget_amount_usd" {
  description = "Monthly budget in USD."
  type        = number
  default     = 5
}
