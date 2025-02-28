variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "sa_account_id" {
  type = string
}

variable "app_sa_roles" {
  type = list(string)
  default = [
    "roles/secretmanager.secretAccessor",
    "roles/aiplatform.user",
    "roles/bigquery.dataEditor",
    "roles/cloudtrace.agent",
    "roles/logging.logWriter",
    "roles/discoveryengine.editor",
    "roles/speech.client",
    "roles/recaptchaenterprise.agent",
    "roles/datastore.user",
    "roles/modelarmor.user",
    "roles/modelarmor.viewer",
    "roles/storage.objectAdmin",
    "roles/serviceusage.serviceUsageConsumer",
  ]
}

variable "app_label" {
  type    = string
  default = ""
}

variable "initial_image" {
  type    = string
  default = ""
}

variable "force_destroy" {
  type    = bool
  default = false
}

variable "enable_versioning" {
  type    = bool
  default = true
}

variable "model_cache_bucket_name" {
  type    = string
  default = ""
}

variable "recaptcha_allowed_domains" {
  type    = list(string)
  default = []
}

variable "feedback_logs_filter" {
  type    = string
  default = ""
}

variable "telemetry_logs_filter" {
  type    = string
  default = ""
}

variable "rv_search_api_url" {
  type    = string
  default = ""
}

variable "rv_resolver_api_url" {
  type    = string
  default = ""
}

variable "dealer_search_api_url" {
  type    = string
  default = ""
}

variable "tow_resolver_api_url" {
  type    = string
  default = ""
}

variable "leads_api_url" {
  type    = string
  default = ""
}

variable "env_vars" {
  type    = map(string)
  default = {}
}

variable "secrets" {
  type = map(object({
    env_var_name     = string
    secret_id_suffix = string
  }))
  default = {}
}

variable "cpu" {
  type    = string
  default = "1"
}

variable "memory" {
  type    = string
  default = "2Gi"
}

variable "concurrency" {
  type    = number
  default = 40
}

variable "timeout" {
  type    = string
  default = "300s"
}

variable "min_instances" {
  type    = number
  default = 1
}

variable "max_instances" {
  type    = number
  default = 10
}

variable "cpu_idle" {
  type    = bool
  default = true
}

variable "startup_cpu_boost" {
  type    = bool
  default = true
}

variable "cloudbuild_connection" {
  type    = string
  default = ""
}

variable "cloudbuild_repo" {
  type    = string
  default = ""
}

variable "trigger_branch" {
  type    = string
  default = "^dev$"
}

variable "logs_bucket_name" {
  type    = string
  default = ""
}

variable "analytics_dataset_id" {
  type    = string
  default = ""
}

variable "telemetry_dataset_id" {
  type    = string
  default = ""
}

variable "logs_retention_days" {
  type    = number
  default = 3650
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "telemetry_embed_prefix" {
  type        = string
  description = "Prefix for embedded/state-derived SQL files (for_each key, e.g. rv_shopping_agent)"
}

variable "manage_cloud_run_service" {
  type    = bool
  default = false
}

variable "enable_recaptcha_enterprise" {
  type    = bool
  default = false
}
