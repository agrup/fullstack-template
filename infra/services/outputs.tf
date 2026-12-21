output "environment" {
  value = local.environment
}

output "service_name" {
  value = module.backend.service_name
}

output "service_url" {
  description = "Use it as VITE_API_URL for the front of this environment."
  value       = module.backend.service_url
}

output "migrate_job_name" {
  value = module.backend.migrate_job_name
}

output "runtime_service_account_email" {
  value = module.backend.runtime_service_account_email
}

output "database_url_secret_id" {
  description = "Add the real value with: gcloud secrets versions add <id> --data-file=-"
  value       = module.backend.database_url_secret_id
}
