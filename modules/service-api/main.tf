locals {
  common_labels = merge({
    service     = var.service_name
    environment = var.environment
    managed_by  = "terraform"
  }, var.labels)

  scheduler_time_zone = var.job_schedule_timezone == "UTC" ? "Etc/UTC" : var.job_schedule_timezone
}

data "google_project" "project" {
  project_id = var.project_id
}

resource "google_artifact_registry_repository" "docker" {
  project       = var.project_id
  location      = var.region
  repository_id = var.service_name
  format        = "DOCKER"
  description   = "Docker images for ${var.service_name}"
  labels        = local.common_labels
}

resource "google_service_account" "app_sa" {
  account_id   = var.sa_account_id
  display_name = "${var.service_name} Service Account"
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
  secret_id = "${var.service_name}-${each.value.secret_id_suffix}"

  replication {
    auto {}
  }

  labels = local.common_labels
}

resource "google_secret_manager_secret_version" "secrets" {
  for_each = var.secrets

  secret      = google_secret_manager_secret.secrets[each.key].id
  secret_data = "placeholder"

  lifecycle {
    ignore_changes = [secret_data]
  }
}

resource "google_storage_bucket" "model_cache" {
  count                       = var.model_cache_bucket_name != "" ? 1 : 0
  name                        = var.model_cache_bucket_name
  location                    = var.region
  project                     = var.project_id
  uniform_bucket_level_access = true
  force_destroy               = false
  labels                      = local.common_labels

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_cloud_run_v2_service" "service" {
  name                = var.service_name
  location            = var.region
  project             = var.project_id
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  scaling {
    min_instance_count = 1
  }

  template {
    service_account = google_service_account.app_sa.email
    timeout         = "300s"

    scaling {
      max_instance_count = var.max_instances
    }

    containers {
      image = var.initial_image != "" ? var.initial_image : "${var.region}-docker.pkg.dev/${var.project_id}/${var.service_name}/${var.service_name}:latest"

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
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

resource "google_cloud_run_v2_job" "job" {
  count = length(var.job_command) > 0 ? 1 : 0

  name                = var.job_name != "" ? var.job_name : "${var.service_name}-job"
  location            = var.region
  project             = var.project_id
  deletion_protection = false

  template {
    task_count  = 1
    parallelism = 0

    template {
      service_account = google_service_account.app_sa.email
      timeout         = var.job_timeout
      max_retries     = 0

      execution_environment = "EXECUTION_ENVIRONMENT_GEN2"

      containers {
        image   = var.initial_image != "" ? var.initial_image : "${var.region}-docker.pkg.dev/${var.project_id}/${var.service_name}/${var.job_image_tag}:latest"
        command = var.job_command
        args    = var.job_args

        resources {
          limits = {
            cpu    = var.job_cpu
            memory = var.job_memory
          }
        }

        dynamic "env" {
          for_each = merge(var.env_vars, var.job_env_vars)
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

resource "google_cloud_run_v2_job_iam_member" "scheduler_invoker" {
  count = length(var.job_command) > 0 && var.grant_cloud_run_job_scheduler_self_invoker ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.job[0].name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_cloud_scheduler_job" "job" {
  count = var.job_schedule != "" && length(var.job_command) > 0 ? 1 : 0

  name      = var.scheduler_name != "" ? var.scheduler_name : (var.job_name != "" ? "${var.job_name}-scheduler" : "${var.service_name}-scheduler")
  project   = var.project_id
  region    = var.region
  schedule  = var.job_schedule
  time_zone = local.scheduler_time_zone

  http_target {
    http_method = "POST"
    uri = var.cloud_scheduler_job_uri != "" ? var.cloud_scheduler_job_uri : "https://${var.region}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${var.project_id}/jobs/${google_cloud_run_v2_job.job[0].name}:run"

    oauth_token {
      service_account_email = var.cloud_scheduler_oauth_service_account_email != "" ? var.cloud_scheduler_oauth_service_account_email : "${data.google_project.project.number}-compute@developer.gserviceaccount.com"
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  attempt_deadline = "180s"

  lifecycle {
    ignore_changes = [
      http_target,
      time_zone,
      attempt_deadline,
      retry_config,
    ]
  }
}

resource "google_cloud_run_v2_job" "crs_job" {
  count = length(var.job_command) > 0 && length(var.crs_job_args) > 0 ? 1 : 0

  name                = var.crs_job_name != "" ? var.crs_job_name : "${var.service_name}-crs-features-refresh"
  location            = var.region
  project             = var.project_id
  deletion_protection = false

  template {
    task_count  = 1
    parallelism = 1

    template {
      service_account = google_service_account.app_sa.email
      timeout         = var.crs_job_timeout
      max_retries     = 0

      execution_environment = "EXECUTION_ENVIRONMENT_GEN2"

      containers {
        image   = var.initial_image != "" ? var.initial_image : "${var.region}-docker.pkg.dev/${var.project_id}/${var.service_name}/${var.job_image_tag}:latest"
        command = var.job_command
        args    = var.crs_job_args

        resources {
          limits = {
            cpu    = var.crs_job_cpu
            memory = var.crs_job_memory
          }
        }

        dynamic "env" {
          for_each = merge(var.env_vars, var.crs_job_env_vars)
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

resource "google_cloud_scheduler_job" "crs_job" {
  count = var.crs_job_schedule != "" && length(var.job_command) > 0 && length(var.crs_job_args) > 0 ? 1 : 0

  name      = var.crs_scheduler_name != "" ? var.crs_scheduler_name : (var.crs_job_name != "" ? "${var.crs_job_name}-scheduler" : "${var.service_name}-crs-features-refresh-scheduler")
  project   = var.project_id
  region    = var.region
  schedule  = var.crs_job_schedule
  time_zone = local.scheduler_time_zone

  http_target {
    http_method = "POST"
    uri         = "https://${var.region}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${var.project_id}/jobs/${google_cloud_run_v2_job.crs_job[0].name}:run"

    oauth_token {
      service_account_email = "${data.google_project.project.number}-compute@developer.gserviceaccount.com"
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  attempt_deadline = "180s"

  lifecycle {
    ignore_changes = [
      http_target,
      time_zone,
      attempt_deadline,
      retry_config,
    ]
  }
}

resource "google_cloudbuild_trigger" "deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${var.service_name}-build-trigger"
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
    _SERVICE_NAME = var.service_name
  }
}
