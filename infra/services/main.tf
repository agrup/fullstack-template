# Per-environment resources. The Terraform workspace IS the environment:
#   terraform workspace select stage      && terraform apply -var-file=stage/terraform.tfvars
#   terraform workspace select production && terraform apply -var-file=production/terraform.tfvars
# Requires global/ to be applied first (APIs, deployer SA).

locals {
  environment = terraform.workspace
}

resource "terraform_data" "workspace_guard" {
  lifecycle {
    precondition {
      condition     = contains(["stage", "production"], local.environment)
      error_message = "Select the stage or production workspace (current: ${local.environment})."
    }
  }
}

module "backend" {
  source = "./modules/backend"

  environment                    = local.environment
  app_name                       = var.app_name
  gcp_project_id                 = var.gcp_project_id
  gcp_region                     = var.gcp_region
  deployer_service_account_email = var.deployer_service_account_email
  container_image                = var.container_image
  container_port                 = var.container_port
  max_instance_count             = var.max_instance_count
  cpu                            = var.cpu
  memory                         = var.memory
  health_path                    = var.health_path
  firebase_project_id            = var.firebase_project_id
  allowed_origins                = var.allowed_origins
  log_level                      = var.log_level
  otel_exporter_otlp_endpoint    = var.otel_exporter_otlp_endpoint
  extra_env_vars                 = var.extra_env_vars
  allow_unauthenticated          = var.allow_unauthenticated
  deletion_protection            = var.deletion_protection

  depends_on = [terraform_data.workspace_guard]
}
