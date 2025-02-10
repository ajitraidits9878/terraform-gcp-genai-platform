locals {
  secret_prefix = var.secret_name_prefix != "" ? var.secret_name_prefix : var.service_name
  common_labels = merge({
    service     = var.service_name
    environment = var.environment
    managed_by  = "terraform"
    agent_type  = var.agent_type
  }, var.labels)
}

data "google_project" "project" {
  project_id = var.project_id
}

resource "google_service_account" "app_sa" {
  account_id   = var.sa_account_id
  display_name = "${var.service_name} Cloud Run SA"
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
  secret_id = "${local.secret_prefix}-${each.value.secret_id_suffix}"

  replication {
    auto {}
  }

  labels = local.common_labels

  lifecycle {
    ignore_changes = [labels]
  }
}

resource "random_password" "secrets" {
  for_each = var.secrets

  length  = 64
  special = false
}

resource "google_secret_manager_secret_version" "initial" {
  for_each = var.secrets

  secret      = google_secret_manager_secret.secrets[each.key].id
  secret_data = random_password.secrets[each.key].result

  lifecycle {
    ignore_changes = [
      secret_data,
      secret_data_wo,
      secret_data_wo_version,
    ]
  }

  depends_on = [google_secret_manager_secret.secrets]
}

resource "google_cloud_run_v2_service" "service" {
  name                = var.service_name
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
      image = var.initial_image != "" ? var.initial_image : "${var.region}-docker.pkg.dev/${var.project_id}/${var.artifact_registry_id}/${var.service_name}:latest"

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

      env {
        name  = "ENVIRONMENT"
        value = var.environment
      }

      env {
        name  = "AGENT_TYPE"
        value = var.agent_type
      }

      env {
        name  = "AGENT_ENGINE_RESOURCE_NAME"
        value = var.agent_engine_resource_name
      }

      env {
        name  = "GOOGLE_CLOUD_LOCATION"
        value = var.region
      }

      env {
        name  = "GOOGLE_CLOUD_PROJECT"
        value = var.project_id
      }

      dynamic "env" {
        for_each = var.env_vars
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
      template,
      client,
      client_version,
    ]
  }

  depends_on = [google_project_iam_member.app_sa_roles]
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service_iam_member" "invokers" {
  for_each = toset(var.invoker_service_account_ids)

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.service.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${each.value}@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_firestore_database" "database" {
  count = var.firestore_database_name != "" ? 1 : 0

  project                 = var.project_id
  name                    = var.firestore_database_name
  location_id             = "nam5"
  type                    = "FIRESTORE_NATIVE"
  concurrency_mode        = "PESSIMISTIC"
  delete_protection_state = "DELETE_PROTECTION_DISABLED"
  deletion_policy         = "ABANDON"
}

resource "google_firestore_index" "magic_link_tokens_email_created" {
  count = var.firestore_database_name != "" ? 1 : 0

  project    = var.project_id
  database   = google_firestore_database.database[0].name
  collection = "magic_link_tokens"

  dynamic "fields" {
    for_each = ["email", "created_at", "__name__"]
    content {
      field_path = fields.value
      order      = "ASCENDING"
    }
  }

  query_scope = "COLLECTION"
}

resource "google_model_armor_template" "template" {
  count = var.firestore_database_name != "" ? 1 : 0

  project     = var.project_id
  location    = "us-central1"
  template_id = var.firestore_database_name

  filter_config {
    malicious_uri_filter_settings {
      filter_enforcement = "ENABLED"
    }
    pi_and_jailbreak_filter_settings {
      filter_enforcement = "ENABLED"
      confidence_level   = "HIGH"
    }
    rai_settings {
      rai_filters {
        filter_type      = "HATE_SPEECH"
        confidence_level = "HIGH"
      }
      rai_filters {
        filter_type      = "DANGEROUS"
        confidence_level = "HIGH"
      }
      rai_filters {
        filter_type      = "SEXUALLY_EXPLICIT"
        confidence_level = "HIGH"
      }
      rai_filters {
        filter_type      = "HARASSMENT"
        confidence_level = "HIGH"
      }
    }
    sdp_settings {
      basic_config {
        filter_enforcement = "ENABLED"
      }
    }
  }

  labels = local.common_labels

  lifecycle {
    ignore_changes = [template_metadata]
  }
}
