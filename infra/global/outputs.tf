output "terraform_state_bucket_name" {
  value = module.storage.bucket_name
}

output "artifact_registry_url" {
  description = "Docker registry path: <url>/api:<sha>."
  value       = module.artifact_registry.url
}

output "deployer_service_account_email" {
  description = "SA that GitHub Actions impersonates. Goes into services/<env>/terraform.tfvars."
  value       = module.github_actions.service_account_email
}

output "workload_identity_provider" {
  description = "Full WIF provider resource name (GitHub secret GCP_WORKLOAD_IDENTITY_PROVIDER)."
  value       = module.github_actions.workload_identity_provider
}
