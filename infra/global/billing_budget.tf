# Optional budget with email alerts at 25 %, 50 %, 90 % and 100 % of the monthly amount.

locals {
  billing_budget_enabled = var.enable_billing_budget
}

resource "google_project_service" "billing" {
  for_each = local.billing_budget_enabled ? toset(["billingbudgets.googleapis.com", "monitoring.googleapis.com"]) : toset([])

  project            = var.gcp_project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_monitoring_notification_channel" "billing_email" {
  count = local.billing_budget_enabled ? 1 : 0

  project      = var.gcp_project_id
  display_name = "Billing alerts (${var.gcp_project_id})"
  type         = "email"
  labels = {
    email_address = var.billing_alert_email
  }

  lifecycle {
    precondition {
      condition     = var.billing_alert_email != null && var.billing_account_id != null
      error_message = "enable_billing_budget = true needs billing_account_id and billing_alert_email."
    }
  }

  depends_on = [google_project_service.billing]
}

resource "google_billing_budget" "project" {
  count = local.billing_budget_enabled ? 1 : 0

  billing_account = var.billing_account_id
  display_name    = "${var.app_name} budget (${var.gcp_project_id})"

  budget_filter {
    projects = ["projects/${data.google_project.this.number}"]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = tostring(var.billing_budget_amount_usd)
    }
  }

  dynamic "threshold_rules" {
    for_each = [0.25, 0.5, 0.9, 1.0]
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "CURRENT_SPEND"
    }
  }

  all_updates_rule {
    monitoring_notification_channels = [google_monitoring_notification_channel.billing_email[0].id]
    disable_default_iam_recipients   = false
  }

  depends_on = [google_project_service.billing]
}
