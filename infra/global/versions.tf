terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }

  # Partial configuration: bucket and prefix come from backend.hcl
  # (`terraform init -backend-config=backend.hcl`). See backend.hcl.example.
  backend "gcs" {}
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region

  # Bill API quota (e.g. Billing Budgets) to the project instead of the caller's ADC project.
  user_project_override = true
  billing_project       = var.gcp_project_id
}

# The GitHub provider reads its token from the GITHUB_TOKEN env var (never from a tfvars file).
provider "github" {
  owner = local.github_owner
}
