locals {
  service_name = var.app_label != "" ? var.app_label : var.sa_account_id
  common_labels = merge({
    app         = local.service_name
    environment = var.environment
    managed_by  = "terraform"
  }, var.labels)
}

data "google_project" "project" {
  project_id = var.project_id
}

resource "google_service_account" "app_sa" {
  account_id   = var.sa_account_id
  display_name = "${var.project_name} Agent Service Account"
  project      = var.project_id
}

resource "google_project_iam_member" "app_sa_roles" {
  for_each = toset(var.app_sa_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_secret_manager_secret" "secrets" {
  for_each = var.secrets

  project   = var.project_id
  secret_id = "${var.project_name}-${each.value.secret_id_suffix}"

  replication {
    auto {}
  }

  labels = local.common_labels
}

resource "google_secret_manager_secret_version" "initial" {
  for_each = var.secrets

  secret                 = google_secret_manager_secret.secrets[each.key].id
  secret_data            = "placeholder"
  deletion_policy        = "DELETE"
  is_secret_data_base64  = false

  lifecycle {
    ignore_changes = [
      secret_data,
      secret_data_wo,
      secret_data_wo_version,
    ]
  }

  depends_on = [google_secret_manager_secret.secrets]
}

resource "google_storage_bucket" "model_cache" {
  count                       = var.model_cache_bucket_name != "" ? 1 : 0
  name                        = var.model_cache_bucket_name
  location                    = var.region
  project                     = var.project_id
  uniform_bucket_level_access = true
  force_destroy               = var.force_destroy
  labels                      = local.common_labels

  versioning {
    enabled = var.enable_versioning
  }
}

resource "google_cloud_run_v2_service" "service" {
  count = var.manage_cloud_run_service ? 1 : 0

  name                = local.service_name
  location            = var.region
  project             = var.project_id
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  scaling {
    min_instance_count = var.min_instances
  }

  template {
    service_account                  = google_service_account.app_sa.email
    max_instance_request_concurrency = var.concurrency
    timeout                          = var.timeout

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    containers {
      image = var.initial_image != "" ? var.initial_image : "${var.region}-docker.pkg.dev/${var.project_id}/${local.service_name}/${local.service_name}:latest"

      ports {
        container_port = 8080
      }

      resources {
        cpu_idle          = var.cpu_idle
        startup_cpu_boost = var.startup_cpu_boost
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
      }

      dynamic "env" {
        for_each = merge({
          ENVIRONMENT           = var.environment
          GOOGLE_CLOUD_PROJECT  = var.project_id
          GOOGLE_CLOUD_LOCATION = var.region
          }, {
          RV_SEARCH_API_URL     = var.rv_search_api_url
          RV_RESOLVER_API_URL   = var.rv_resolver_api_url
          DEALER_SEARCH_API_URL = var.dealer_search_api_url
          TOW_RESOLVER_API_URL  = var.tow_resolver_api_url
          LEADS_API_URL         = var.leads_api_url
        }, var.env_vars)
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.secrets
        content {
          name = env.value.env_var_name
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets[env.key].secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }

  labels = local.common_labels

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      template[0].containers[0].name,
      client,
      client_version,
    ]
  }

  depends_on = [google_project_iam_member.app_sa_roles]
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  count = var.manage_cloud_run_service ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.service[0].name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloudbuild_trigger" "deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${local.service_name}-build-trigger"
  project         = var.project_id
  location        = var.region
  service_account = "projects/${var.project_id}/serviceAccounts/${data.google_project.project.number}-compute@developer.gserviceaccount.com"

  repository_event_config {
    repository = "projects/${var.project_id}/locations/${var.region}/connections/${var.cloudbuild_connection}/repositories/${var.cloudbuild_repo}"
    push {
      branch = var.trigger_branch
    }
  }

  filename = "cloudbuild.yaml"

  substitutions = {
    _SERVICE_NAME = local.service_name
  }
}

# ── Cloud Storage bucket for agent logs ──
resource "google_storage_bucket" "logs_data_bucket" {
  count                       = var.logs_bucket_name != "" ? 1 : 0
  name                        = var.logs_bucket_name
  location                    = var.region
  project                     = var.project_id
  uniform_bucket_level_access = true
  force_destroy               = var.force_destroy
  labels                      = local.common_labels
}

# ── BigQuery Connection for telemetry data ──
resource "google_bigquery_connection" "genai_telemetry_connection" {
  count         = var.analytics_dataset_id != "" ? 1 : 0
  project       = var.project_id
  location      = var.region
  connection_id = "${var.project_name}-genai-telemetry"
  friendly_name = "${var.project_name} GenAI Telemetry Connection"
  cloud_resource {}
}

# ── BigQuery Analytics Dataset ──
resource "google_bigquery_dataset" "analytics_dataset" {
  count         = var.analytics_dataset_id != "" ? 1 : 0
  project       = var.project_id
  dataset_id    = var.analytics_dataset_id
  friendly_name = "${var.project_name} Analytics"
  description   = "Conversation analytics with turn-level metrics and feedback"
  location      = var.region

  labels = local.common_labels

  access {
    role          = "OWNER"
    user_by_email = google_service_account.app_sa.email
  }

  lifecycle {
    ignore_changes = [access]
  }
}

# ── BigQuery Telemetry Dataset ──
resource "google_bigquery_dataset" "telemetry_dataset" {
  count         = var.telemetry_dataset_id != "" ? 1 : 0
  project       = var.project_id
  dataset_id    = var.telemetry_dataset_id
  friendly_name = "${var.project_name} Telemetry"
  description   = "Dataset for GenAI telemetry data stored in GCS"
  location      = var.region

  labels = local.common_labels

  lifecycle {
    ignore_changes = [access]
  }
}

# ── BigQuery Dataset IAM Member ──
resource "google_bigquery_dataset_iam_member" "analytics_writer" {
  count      = var.analytics_dataset_id != "" ? 1 : 0
  project    = var.project_id
  dataset_id = google_bigquery_dataset.analytics_dataset[0].dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.app_sa.email}"
}

# ── BigQuery Tables for Analytics ──
resource "google_bigquery_table" "turns" {
  count               = var.analytics_dataset_id != "" ? 1 : 0
  project             = var.project_id
  dataset_id          = google_bigquery_dataset.analytics_dataset[0].dataset_id
  table_id            = "turns"
  description         = "Per-turn analytics: timing, content, tools, safety, session state"
  clustering          = ["session_id"]
  deletion_protection = false

  labels = local.common_labels

  time_partitioning {
    type          = "DAY"
    field         = "timestamp"
    expiration_ms = 0
  }

  schema = file("${path.module}/embedded/${var.telemetry_embed_prefix}_turns_schema.json")
}

resource "google_bigquery_table" "feedback" {
  count               = var.analytics_dataset_id != "" ? 1 : 0
  project             = var.project_id
  dataset_id          = google_bigquery_dataset.analytics_dataset[0].dataset_id
  table_id            = "feedback"
  description         = "User feedback (thumbs up/down) linked to turns"
  clustering          = ["session_id"]
  deletion_protection = false

  labels = local.common_labels

  time_partitioning {
    type          = "DAY"
    field         = "timestamp"
    expiration_ms = 0
  }

  schema = file("${path.module}/embedded/${var.telemetry_embed_prefix}_feedback_schema.json")
}

# ── Cloud Logging Bucket for GenAI Telemetry ──
resource "google_logging_project_bucket_config" "genai_telemetry_bucket" {
  count            = var.logs_bucket_name != "" ? 1 : 0
  project          = "projects/${var.project_id}"
  location         = var.region
  bucket_id        = "${var.project_name}-genai-telemetry"
  retention_days   = var.logs_retention_days
  enable_analytics = true
  description      = "Dedicated Cloud Logging bucket for ${var.project_name} GenAI telemetry with ${var.logs_retention_days / 365} year retention"
}

# ── Cloud Logging Sink ──
resource "google_logging_project_sink" "genai_logs_to_bucket" {
  count       = var.logs_bucket_name != "" ? 1 : 0
  name        = "${var.project_name}-genai-logs"
  project     = var.project_id
  destination = "logging.googleapis.com/projects/${var.project_id}/locations/${var.region}/buckets/${google_logging_project_bucket_config.genai_telemetry_bucket[0].bucket_id}"
  filter      = "log_name=\"projects/${var.project_id}/logs/gen_ai.client.inference.operation.details\" AND (labels.\"gen_ai.input.messages_ref\" =~ \".*${var.project_name}.*\" OR labels.\"gen_ai.output.messages_ref\" =~ \".*${var.project_name}.*\")"

  depends_on = [google_logging_project_bucket_config.genai_telemetry_bucket[0]]
}

# ── Wait for BigQuery Connection Service Account ──
resource "time_sleep" "wait_for_bq_connection_sa" {
  count           = var.analytics_dataset_id != "" ? 1 : 0
  create_duration = "10s"
  depends_on      = [google_bigquery_connection.genai_telemetry_connection[0]]
}

# ── Cloud Logging Linked Dataset ──
resource "google_logging_linked_dataset" "genai_logs_linked_dataset" {
  count       = var.logs_bucket_name != "" ? 1 : 0
  bucket      = google_logging_project_bucket_config.genai_telemetry_bucket[0].bucket_id
  location    = var.region
  link_id     = "${replace(var.telemetry_embed_prefix, "-", "_")}_genai_telemetry_logs"
  description = "Linked dataset for ${var.project_name} GenAI telemetry Cloud Logging bucket"

  depends_on = [
    google_logging_project_sink.genai_logs_to_bucket[0],
    time_sleep.wait_for_bq_connection_sa[0],
  ]
}

# ── Storage Bucket IAM Member for BQ Connection ──
resource "google_storage_bucket_iam_member" "telemetry_connection_access" {
  count  = var.logs_bucket_name != "" && var.analytics_dataset_id != "" ? 1 : 0
  bucket = google_storage_bucket.logs_data_bucket[0].name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_bigquery_connection.genai_telemetry_connection[0].cloud_resource[0].service_account_id}"

  depends_on = [time_sleep.wait_for_bq_connection_sa]
}
