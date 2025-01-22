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

variable "invoker_service_account_ids" {
  type    = list(string)
  default = []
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

variable "app_sa_roles" {
  type = list(string)
  default = [
    "roles/secretmanager.secretAccessor",
    "roles/logging.logWriter",
    "roles/cloudtrace.agent",
    "roles/cloudsql.client",
  ]
}

variable "cpu" {
  type    = string
  default = "1"
}

variable "memory" {
  type    = string
  default = "512Mi"
}

variable "max_instances" {
  type    = number
  default = 10
}

variable "job_command" {
  type    = list(string)
  default = []
}

variable "job_args" {
  type    = list(string)
  default = []
}

variable "job_env_vars" {
  type    = map(string)
  default = {}
}

variable "job_cpu" {
  type    = string
  default = "1"
}

variable "job_memory" {
  type    = string
  default = "512Mi"
}

variable "job_timeout" {
  type    = string
  default = "300s"
}

variable "job_image_tag" {
  type    = string
  default = "job"
}

variable "job_name" {
  type    = string
  default = ""
}

variable "scheduler_name" {
  type    = string
  default = ""
}

variable "job_schedule" {
  type    = string
  default = ""
}

variable "job_schedule_timezone" {
  type    = string
  default = "UTC"
}

variable "crs_job_args" {
  type    = list(string)
  default = []
}

variable "crs_job_env_vars" {
  type    = map(string)
  default = {}
}

variable "crs_job_cpu" {
  type    = string
  default = "1"
}

variable "crs_job_name" {
  type    = string
  default = ""
}

variable "crs_scheduler_name" {
  type    = string
  default = ""
}

variable "crs_job_memory" {
  type    = string
  default = "512Mi"
}

variable "crs_job_timeout" {
  type    = string
  default = "300s"
}

variable "crs_job_schedule" {
  type    = string
  default = ""
}

variable "model_cache_bucket_name" {
  type    = string
  default = ""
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

variable "labels" {
  type    = map(string)
  default = {}
}

variable "grant_cloud_run_job_scheduler_self_invoker" {
  type        = bool
  description = "When true, grant the service job SA roles/run.invoker on its Cloud Run job (matches legacy tow-vehicle-api layout)."
  default     = false
}

variable "cloud_scheduler_job_uri" {
  type        = string
  description = "Optional override for the Cloud Scheduler HTTP POST URI (e.g. Run API v2 job run URL)."
  default     = ""
}

variable "cloud_scheduler_oauth_service_account_email" {
  type        = string
  description = "Optional override for the OAuth token service account on the scheduler job."
  default     = ""
}
