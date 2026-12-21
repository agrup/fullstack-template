# Bucket that holds every Terraform state of this repo (versioned, never force-destroyed).
resource "google_storage_bucket" "terraform_state" {
  project       = var.gcp_project_id
  name          = var.bucket_name
  location      = var.location
  force_destroy = false

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  # Keep a bounded history of old state versions.
  lifecycle_rule {
    condition {
      num_newer_versions = 10
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Pin who can read/write state so access survives account or IAM reshuffles.
resource "google_storage_bucket_iam_member" "state_admins" {
  for_each = toset(var.state_object_admins)

  bucket = google_storage_bucket.terraform_state.name
  role   = "roles/storage.objectAdmin"
  member = each.value
}
