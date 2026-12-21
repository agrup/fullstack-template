variable "gcp_project_id" {
  description = "GCP project id."
  type        = string
}

variable "gcp_region" {
  description = "Repository location."
  type        = string
}

variable "repository_id" {
  description = "Docker repository id."
  type        = string
}

variable "keep_count" {
  description = "Number of most recent image versions to keep."
  type        = number
  default     = 5
}
