locals {
  env_suffix = var.environment == "development" ? "-dev" : var.environment == "staging" ? "-stage" : ""
  common_labels = merge({
    environment = var.environment
    managed_by  = "terraform"
  }, var.labels)
}

data "google_project" "project" {
  project_id = var.project_id
}

resource "google_vertex_ai_reasoning_engine" "rv_shopping_agent" {
  project      = var.project_id
  region       = var.region
  display_name = "${var.rv_shopping_agent.display_name}${var.rv_shopping_agent.engine_suffix != "" ? var.rv_shopping_agent.engine_suffix : local.env_suffix}"

  lifecycle {
    ignore_changes = [spec]
  }
}

resource "google_vertex_ai_reasoning_engine" "buffalo_joe" {
  project      = var.project_id
  region       = var.region
  display_name = "${var.buffalo_joe.display_name}${var.buffalo_joe.engine_suffix != "" ? var.buffalo_joe.engine_suffix : local.env_suffix}"

  lifecycle {
    ignore_changes = [spec]
  }
}

resource "google_cloudbuild_trigger" "rv_shopping_agent_deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${var.rv_shopping_agent.display_name}-build-trigger"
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
    _AGENT_ENGINE_ID       = google_vertex_ai_reasoning_engine.rv_shopping_agent.id
    _AGENT_TYPE            = "customer"
    _APP_SERVICE_ACCOUNT   = var.rv_trigger_app_service_account
    _DEALER_SEARCH_API_URL = var.dealer_search_api_url
    _DISPLAY_NAME          = google_vertex_ai_reasoning_engine.rv_shopping_agent.display_name
    _LEADS_API_URL         = var.leads_api_url
    _LOGS_BUCKET_NAME      = var.rv_logs_bucket_name
    _RV_RESOLVER_API_URL   = var.rv_resolver_api_url
    _RV_SEARCH_API_URL     = var.rv_search_api_url
    _SECRET_PREFIX         = var.rv_shopping_agent.secret_prefix
    _TOW_RESOLVER_API_URL  = var.tow_resolver_api_url
  }
}

resource "google_cloudbuild_trigger" "buffalo_joe_deploy" {
  count           = var.cloudbuild_repo != "" ? 1 : 0
  name            = "${var.buffalo_joe.display_name}-build-trigger"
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
    _AGENT_ENGINE_ID       = google_vertex_ai_reasoning_engine.buffalo_joe.id
    _AGENT_TYPE            = "dealer"
    _APP_SERVICE_ACCOUNT   = var.buffalo_trigger_app_service_account
    _DEALER_SEARCH_API_URL = var.dealer_search_api_url
    _DISPLAY_NAME          = google_vertex_ai_reasoning_engine.buffalo_joe.display_name
    _LEADS_API_URL         = var.leads_api_url
    _LOGS_BUCKET_NAME      = var.buffalo_logs_bucket_name
    _RV_RESOLVER_API_URL   = var.rv_resolver_api_url
    _RV_SEARCH_API_URL     = var.rv_search_api_url
    _SECRET_PREFIX         = var.buffalo_joe.secret_prefix
    _TOW_RESOLVER_API_URL  = var.tow_resolver_api_url
  }
}
