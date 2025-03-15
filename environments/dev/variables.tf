variable "project_id" {
  type        = string
  description = "GCP project ID for dev"
}

variable "region" {
  type        = string
  description = "Primary region"
  default     = "us-central1"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "labels" {
  type        = map(string)
  description = "Extra labels applied to everything"
  default     = {}
}

# ── Top-level API URLs ──
variable "rv_search_api_url" {
  type        = string
  description = "RV search API URL"
  default     = ""
}

variable "rv_resolver_api_url" {
  type        = string
  description = "RV resolver API URL"
  default     = ""
}

variable "dealer_search_api_url" {
  type        = string
  description = "Dealer search API URL"
  default     = ""
}

variable "tow_resolver_api_url" {
  type        = string
  description = "Tow resolver API URL"
  default     = ""
}

variable "leads_api_url" {
  type        = string
  description = "Leads API URL"
  default     = ""
}

# ── Top-level Service Accounts ──
variable "rv_shopping_agent_app_sa" {
  type        = string
  description = "RV shopping agent service account email"
  default     = ""
}

variable "buffalo_joe_app_sa" {
  type        = string
  description = "Buffalo Joe agent service account email"
  default     = ""
}

# ── Top-level Cloud Build Configuration ──
variable "cloudbuild_connection" {
  type        = string
  description = "Cloud Build connection name"
  default     = "GitHub"
}

variable "cloudbuild_repo" {
  type        = string
  description = "Cloud Build repository name"
  default     = ""
}

variable "trigger_branch" {
  type        = string
  description = "Cloud Build trigger branch pattern"
  default     = "^dev$"
}

variable "api_services" {
  type = map(object({
    service_name                = string
    sa_account_id               = string
    initial_image               = string
    invoker_service_account_ids = list(string)
    env_vars                    = map(string)
    secrets = map(object({
      env_var_name     = string
      secret_id_suffix = string
    }))
    app_sa_roles                                = list(string)
    cpu                                         = string
    memory                                      = string
    max_instances                               = number
    job_command                                 = list(string)
    job_args                                    = list(string)
    job_env_vars                                = map(string)
    job_cpu                                     = string
    job_memory                                  = string
    job_timeout                                 = string
    job_image_tag                               = string
    job_schedule                                = string
    job_schedule_timezone                       = string
    crs_job_args                                = list(string)
    crs_job_env_vars                            = map(string)
    crs_job_cpu                                 = string
    crs_job_memory                              = string
    crs_job_timeout                             = string
    crs_job_schedule                            = string
    crs_job_name                                = optional(string, "")
    crs_scheduler_name                          = optional(string, "")
    model_cache_bucket_name                     = string
    cloudbuild_connection                       = string
    cloudbuild_repo                             = string
    trigger_branch                              = string
    labels                                      = map(string)
    job_name                                    = optional(string, "")
    scheduler_name                              = optional(string, "")
    grant_cloud_run_job_scheduler_self_invoker  = optional(bool, false)
    cloud_scheduler_job_uri                     = optional(string, "")
    cloud_scheduler_oauth_service_account_email = optional(string, "")
  }))
  default = {}
}

variable "gateway_pair" {
  type = object({
    artifact_registry_id  = string
    initial_image         = string
    cloudbuild_connection = string
    cloudbuild_repo       = string
    trigger_branch        = string
    customer = object({
      service_name               = string
      sa_account_id              = string
      agent_engine_resource_name = string
      env_vars                   = map(string)
      secrets = map(object({
        env_var_name     = string
        secret_id_suffix = string
      }))
      min_instances      = number
      max_instances      = number
      cpu                = string
      memory             = string
      concurrency        = number
      timeout            = string
      cpu_idle           = bool
      startup_cpu_boost  = bool
      secret_name_prefix = string
      app_sa_roles       = list(string)
    })
    dealer = object({
      service_name               = string
      sa_account_id              = string
      agent_engine_resource_name = string
      env_vars                   = map(string)
      secrets = map(object({
        env_var_name     = string
        secret_id_suffix = string
      }))
      min_instances      = number
      max_instances      = number
      cpu                = string
      memory             = string
      concurrency        = number
      timeout            = string
      cpu_idle           = bool
      startup_cpu_boost  = bool
      secret_name_prefix = string
      app_sa_roles       = list(string)
    })
    labels = map(string)
  })
  default = null
}

variable "shopping_agents" {
  type = map(object({
    project_name              = string
    sa_account_id             = string
    app_sa_roles              = list(string)
    app_label                 = string
    initial_image             = string
    force_destroy             = bool
    enable_versioning         = bool
    model_cache_bucket_name   = string
    recaptcha_allowed_domains = list(string)
    feedback_logs_filter      = string
    telemetry_logs_filter     = string
    rv_search_api_url         = string
    rv_resolver_api_url       = string
    dealer_search_api_url     = string
    tow_resolver_api_url      = string
    leads_api_url             = string
    env_vars                  = map(string)
    secrets = map(object({
      env_var_name     = string
      secret_id_suffix = string
    }))
    cpu                         = string
    memory                      = string
    concurrency                 = number
    timeout                     = string
    min_instances               = number
    max_instances               = number
    cpu_idle                    = bool
    startup_cpu_boost           = bool
    cloudbuild_connection       = string
    cloudbuild_repo             = string
    trigger_branch              = string
    labels                      = map(string)
    logs_bucket_name            = optional(string, "")
    analytics_dataset_id        = optional(string, "")
    telemetry_dataset_id        = optional(string, "")
    logs_retention_days         = optional(number, 3650)
    manage_cloud_run_service    = optional(bool, false)
    enable_recaptcha_enterprise = optional(bool, false)
  }))
  default = {}
}

variable "agent_engines" {
  type = object({
    cloudbuild_connection = string
    cloudbuild_repo       = string
    trigger_branch        = string
    rv_shopping_agent = object({
      display_name        = string
      app_service_account = string
      engine_suffix       = string
      secret_prefix       = optional(string, "rv-shopping-agent")
    })
    buffalo_joe = object({
      display_name        = string
      app_service_account = string
      engine_suffix       = string
      secret_prefix       = optional(string, "buffalo-joe")
    })
  })
  default = null
}
