output "service_name" {
  value = google_cloud_run_v2_service.api.name
}

output "service_url" {
  value = google_cloud_run_v2_service.api.uri
}

output "migrate_job_name" {
  value = google_cloud_run_v2_job.migrate.name
}

output "runtime_service_account_email" {
  value = google_service_account.runtime.email
}

output "database_url_secret_id" {
  value = google_secret_manager_secret.database_url.secret_id
}
