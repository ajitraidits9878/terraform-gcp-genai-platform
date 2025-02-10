variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "artifact_registry_id" {
  type = string
}

variable "initial_image" {
  type    = string
  default = ""
}

variable "cloudbuild_connection" {
  type = string
}

variable "cloudbuild_repo" {
  type = string
}

variable "trigger_branch" {
  type    = string
  default = "^dev$"
}

variable "customer" {
  type = object({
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
}

variable "dealer" {
  type = object({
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
}

variable "labels" {
  type    = map(string)
  default = {}
}
