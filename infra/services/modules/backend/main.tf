# Backend for one environment: runtime SA, DATABASE_URL secret, Cloud Run service and the
# Cloud Run Job that runs Alembic migrations. The CD owns the image of both; Terraform owns the rest.

locals {
  # Runtime env vars from CONTRACT.md. FIREBASE_AUTH_EMULATOR_HOST is left out on purpose:
  # it must be unset in the cloud. Empty optional values are dropped.
  base_env = {
    ENV                         = var.environment
    FIREBASE_PROJECT_ID         = var.firebase_project_id
    ALLOWED_ORIGINS             = jsonencode(var.allowed_origins)
    LOG_LEVEL                   = var.log_level
    OTEL_EXPORTER_OTLP_ENDPOINT = var.otel_exporter_otlp_endpoint
  }
  env_vars = { for k, v in merge(local.base_env, var.extra_env_vars) : k => v if v != "" }

  runtime_sa_member = "serviceAccount:${google_service_account.runtime.email}"
}

# --- Runtime identity --------------------------------------------------------

resource "google_service_account" "runtime" {
  project      = var.gcp_project_id
  account_id   = "${var.app_name}-run-${var.environment}"
  display_name = "Cloud Run runtime (${var.app_name}, ${var.environment})"
}

# CI deploys revisions that run as the runtime SA, so it must be able to "act as" it.
# Scoped to this SA only (not project-wide serviceAccountUser).
resource "google_service_account_iam_member" "deployer_act_as" {
  service_account_id = google_service_account.runtime.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${var.deployer_service_account_email}"
}

# --- DATABASE_URL secret -----------------------------------------------------
# Container only. The value is added by hand, outside Terraform, so it never lands in tfstate:
#   printf '%s' "$DATABASE_URL" | gcloud secrets versions add <secret_id> --data-file=-
# Cloud Run resolves "latest" when an instance starts, so the version must exist before the
# service is created (see the bootstrap step in infra/README.md).

resource "google_secret_manager_secret" "database_url" {
  project   = var.gcp_project_id
  secret_id = "${var.app_name}-database-url-${var.environment}"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "runtime_accessor" {
  project   = var.gcp_project_id
  secret_id = google_secret_manager_secret.database_url.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = local.runtime_sa_member
}

# --- Cloud Run service -------------------------------------------------------

resource "google_cloud_run_v2_service" "api" {
  project             = var.gcp_project_id
  name                = "${var.app_name}-api-${var.environment}"
  location            = var.gcp_region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = var.deletion_protection

  template {
    service_account = google_service_account.runtime.email

    scaling {
      min_instance_count = 0
      max_instance_count = var.max_instance_count
    }

    containers {
      image = var.container_image

      ports {
        container_port = var.container_port
      }

      dynamic "env" {
        for_each = local.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      env {
        name = "DATABASE_URL"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.database_url.secret_id
            version = "latest"
          }
        }
      }

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
        # CPU billed only while serving requests (scale-to-zero friendly).
        cpu_idle = true
        # Extra CPU while booting shortens Python cold starts; billed only for those seconds.
        startup_cpu_boost = true
      }

      startup_probe {
        http_get {
          path = var.health_path
        }
        initial_delay_seconds = 0
        period_seconds        = 3
        timeout_seconds       = 2
        failure_threshold     = 20
      }

      liveness_probe {
        http_get {
          path = var.health_path
        }
        period_seconds    = 30
        timeout_seconds   = 5
        failure_threshold = 3
      }
    }
  }

  # The CD (gcloud run deploy) sets the running image and stamps client metadata.
  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
    ]

    precondition {
      condition     = !contains(keys(local.env_vars), "DATABASE_URL")
      error_message = "DATABASE_URL comes from Secret Manager; do not set it in extra_env_vars."
    }
  }

  depends_on = [
    google_secret_manager_secret_iam_member.runtime_accessor,
  ]
}

# The API does its own auth (Firebase ID tokens), so the front door is public by default.
resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = google_cloud_run_v2_service.api.project
  location = google_cloud_run_v2_service.api.location
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# --- Migrations job ----------------------------------------------------------
# CD updates the job image to the new SHA and executes it before deploying the service.

resource "google_cloud_run_v2_job" "migrate" {
  project             = var.gcp_project_id
  name                = "${var.app_name}-migrate-${var.environment}"
  location            = var.gcp_region
  deletion_protection = var.deletion_protection

  template {
    task_count = 1

    template {
      service_account = google_service_account.runtime.email
      max_retries     = 0
      timeout         = "600s"

      containers {
        image   = var.container_image
        command = ["alembic"]
        args    = ["upgrade", "head"]

        env {
          name  = "ENV"
          value = var.environment
        }

        env {
          name = "DATABASE_URL"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.database_url.secret_id
              version = "latest"
            }
          }
        }

        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
      client,
      client_version,
    ]
  }

  depends_on = [
    google_secret_manager_secret_iam_member.runtime_accessor,
  ]
}
