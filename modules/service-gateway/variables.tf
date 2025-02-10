variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "service_name" {
  type = string
}

variable "sa_account_id" {
  type = string
}

variable "initial_image" {
  type    = string
  default = ""
}

variable "agent_type" {
  type = string
}

variable "agent_engine_resource_name" {
  type    = string
  default = ""
}

variable "concurrency" {
  type    = number
  default = 40
}

variable "timeout" {
  type    = string
  default = "300s"
}

variable "cpu_idle" {
  type    = bool
  default = true
}

variable "startup_cpu_boost" {
  type    = bool
  default = true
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

variable "secret_name_prefix" {
  type    = string
  default = ""
}

variable "app_sa_roles" {
  type = list(string)
  default = [
    "roles/secretmanager.secretAccessor",
    "roles/logging.logWriter",
    "roles/cloudtrace.agent",
    "roles/cloudsql.client",
    "roles/storage.objectAdmin",
  ]
}

variable "min_instances" {
  type    = number
  default = 0
}

variable "max_instances" {
  type    = number
  default = 10
}

variable "cpu" {
  type    = string
  default = "1"
}

variable "memory" {
  type    = string
  default = "512Mi"
}

variable "artifact_registry_id" {
  type = string
}

variable "invoker_service_account_ids" {
  type    = list(string)
  default = []
}

variable "firestore_database_name" {
  type    = string
  default = ""
}

variable "labels" {
  type    = map(string)
  default = {}
}
