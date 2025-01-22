variable "project_id" {
  type        = string
  description = "GCP project ID shared by all services"
}

variable "region" {
  type        = string
  description = "Primary GCP region"
  default     = "us-central1"
}

variable "environment" {
  type        = string
  description = "Environment name for this root"
  default     = "development"
}

variable "labels" {
  type        = map(string)
  description = "Shared labels applied to resources"
  default     = {}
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
    app_sa_roles            = list(string)
    cpu                     = string
    memory                  = string
    max_instances           = number
    job_command             = list(string)
    job_args                = list(string)
    job_env_vars            = map(string)
    job_cpu                 = string
    job_memory              = string
    job_timeout             = string
    job_image_tag           = string
    job_schedule            = string
    job_schedule_timezone   = string
    crs_job_args            = list(string)
    crs_job_env_vars        = map(string)
    crs_job_cpu             = string
    crs_job_memory          = string
    crs_job_timeout         = string
    crs_job_schedule        = string
    model_cache_bucket_name = string
    cloudbuild_connection   = string
    cloudbuild_repo         = string
    trigger_branch          = string
    labels                  = map(string)
  }))
  description = "API service definitions for dealer-search-api, tow-vehicle-api, and rv-assistant-search-api"
  default     = {}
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
  description = "Two-service gateway bundle for customer and dealer backends"
  default     = null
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
    cpu                   = string
    memory                = string
    concurrency           = number
    timeout               = string
    min_instances         = number
    max_instances         = number
    cpu_idle              = bool
    startup_cpu_boost     = bool
    cloudbuild_connection = string
    cloudbuild_repo       = string
    trigger_branch        = string
    labels                = map(string)
  }))
  description = "Shopping-agent style services for rv-shopping-agent and buffalo-joe"
  default     = {}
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
    })
    buffalo_joe = object({
      display_name        = string
      app_service_account = string
      engine_suffix       = string
    })
  })
  description = "Vertex AI reasoning engines and deploy triggers"
  default     = null
}
