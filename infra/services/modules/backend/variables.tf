variable "environment" {
  description = "Environment name (stage | production)."
  type        = string
}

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
  description = "Region for Cloud Run and the migrations job."
  type        = string
  default     = "us-central1"
}

variable "deployer_service_account_email" {
  description = "GitHub Actions deployer SA (output deployer_service_account_email of global/)."
  type        = string
}

variable "container_image" {
  description = "Image used only when the service and job are first created; afterwards the CD owns the image. The default is Google's public hello container (listens on $PORT and answers 200 on any path, so probes pass)."
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "container_port" {
  description = "Port the container listens on (Cloud Run passes it as $PORT)."
  type        = number
  default     = 8080
}

variable "max_instance_count" {
  description = "Upper bound for autoscaling. Min instances is always 0 (scale to zero)."
  type        = number
  default     = 2
}

variable "cpu" {
  description = "CPU limit per instance."
  type        = string
  default     = "1"
}

variable "memory" {
  description = "Memory limit per instance."
  type        = string
  default     = "512Mi"
}

variable "health_path" {
  description = "HTTP path used by the startup and liveness probes."
  type        = string
  default     = "/api/v1/health"
}

variable "firebase_project_id" {
  description = "Firebase project whose ID tokens the API accepts (FIREBASE_PROJECT_ID)."
  type        = string
}

variable "allowed_origins" {
  description = "CORS origins (ALLOWED_ORIGINS, rendered as a JSON list)."
  type        = list(string)
  default     = []
}

variable "log_level" {
  description = "LOG_LEVEL for the API."
  type        = string
  default     = "INFO"
}

variable "otel_exporter_otlp_endpoint" {
  description = "OTEL_EXPORTER_OTLP_ENDPOINT. Empty = tracing off (the env var is not set)."
  type        = string
  default     = ""
}

variable "extra_env_vars" {
  description = "Extra non-sensitive env vars for the service. Sensitive values belong in Secret Manager."
  type        = map(string)
  default     = {}
}

variable "allow_unauthenticated" {
  description = "Grant roles/run.invoker to allUsers (the API authenticates requests itself)."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Block terraform destroy of the Cloud Run service and job."
  type        = bool
  default     = true
}
