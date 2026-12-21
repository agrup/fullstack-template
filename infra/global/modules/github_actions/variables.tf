variable "app_name" {
  description = "Prefix for resource names."
  type        = string
}

variable "gcp_project_id" {
  description = "GCP project id."
  type        = string
}

variable "gcp_region" {
  description = "Region exposed to CI as GCP_REGION."
  type        = string
}

variable "github_owner" {
  description = "GitHub organization or user that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "Repository name (without owner)."
  type        = string
}

variable "artifact_registry_repository_id" {
  description = "Docker repository id the deployer may push to."
  type        = string
}

variable "artifact_registry_location" {
  description = "Location of the Docker repository."
  type        = string
}

variable "enable_environment_protection" {
  description = "Add branch policies, reviewers and wait timer to the Environments."
  type        = bool
  default     = false
}

variable "production_reviewer_ids" {
  description = "GitHub user ids that approve production deployments."
  type        = list(number)
  default     = []
}

variable "production_wait_timer_minutes" {
  description = "Wait timer for production deployments, in minutes."
  type        = number
  default     = 0
}
