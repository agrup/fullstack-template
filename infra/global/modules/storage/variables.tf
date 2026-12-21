variable "gcp_project_id" {
  description = "GCP project id."
  type        = string
}

variable "bucket_name" {
  description = "State bucket name (globally unique)."
  type        = string
}

variable "location" {
  description = "Bucket location (region or multi-region)."
  type        = string
}

variable "state_object_admins" {
  description = "IAM members with objectAdmin on the bucket."
  type        = list(string)
  default     = []
}
