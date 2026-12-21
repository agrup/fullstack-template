output "service_account_email" {
  value = google_service_account.deployer.email
}

output "workload_identity_provider" {
  description = "projects/<number>/locations/global/workloadIdentityPools/<pool>/providers/github"
  value       = google_iam_workload_identity_pool_provider.github.name
}
