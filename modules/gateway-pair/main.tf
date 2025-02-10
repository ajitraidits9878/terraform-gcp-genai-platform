data "google_project" "project" {
  project_id = var.project_id
}

resource "google_artifact_registry_repository" "docker" {
  project       = var.project_id
  location      = var.region
  repository_id = var.artifact_registry_id
  format        = "DOCKER"
  description   = "Docker images for ${var.artifact_registry_id} services"
}

module "customer" {
  source = "../service-gateway"

  project_id                 = var.project_id
  region                     = var.region
  environment                = var.environment
  service_name               = var.customer.service_name
  sa_account_id              = var.customer.sa_account_id
  initial_image              = var.initial_image
  agent_type                 = "customer"
  agent_engine_resource_name = var.customer.agent_engine_resource_name
  env_vars                   = var.customer.env_vars
  secrets                    = var.customer.secrets
  secret_name_prefix         = var.customer.secret_name_prefix
  app_sa_roles               = var.customer.app_sa_roles
  min_instances              = var.customer.min_instances
  max_instances              = var.customer.max_instances
  cpu                        = var.customer.cpu
  memory                     = var.customer.memory
  concurrency                = var.customer.concurrency
  timeout                    = var.customer.timeout
  cpu_idle                   = var.customer.cpu_idle
  startup_cpu_boost          = var.customer.startup_cpu_boost
  artifact_registry_id       = var.artifact_registry_id
  firestore_database_name    = lookup(var.customer.env_vars, "FIRESTORE_DATABASE", "")
  labels                     = var.labels
}

module "dealer" {
  source = "../service-gateway"

  project_id                 = var.project_id
  region                     = var.region
  environment                = var.environment
  service_name               = var.dealer.service_name
  sa_account_id              = var.dealer.sa_account_id
  initial_image              = var.initial_image
  agent_type                 = "dealer"
  agent_engine_resource_name = var.dealer.agent_engine_resource_name
  env_vars                   = var.dealer.env_vars
  secrets                    = var.dealer.secrets
  secret_name_prefix         = var.dealer.secret_name_prefix
  app_sa_roles               = var.dealer.app_sa_roles
  min_instances              = var.dealer.min_instances
  max_instances              = var.dealer.max_instances
  cpu                        = var.dealer.cpu
  memory                     = var.dealer.memory
  concurrency                = var.dealer.concurrency
  timeout                    = var.dealer.timeout
  cpu_idle                   = var.dealer.cpu_idle
  startup_cpu_boost          = var.dealer.startup_cpu_boost
  artifact_registry_id       = var.artifact_registry_id
  firestore_database_name    = lookup(var.dealer.env_vars, "FIRESTORE_DATABASE", "")
  labels                     = var.labels
}

resource "google_cloudbuild_trigger" "customer_deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${replace(var.customer.service_name, "-dev", "")}-build-trigger"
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
    _SERVICE_NAME  = var.customer.service_name
    _AR_REPOSITORY = var.artifact_registry_id
  }
}

resource "google_cloudbuild_trigger" "dealer_deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${replace(var.dealer.service_name, "-dev", "")}-build-trigger"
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
    _SERVICE_NAME  = var.dealer.service_name
    _AR_REPOSITORY = var.artifact_registry_id
  }
}
