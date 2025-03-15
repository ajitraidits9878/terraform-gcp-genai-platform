variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "environment" {
  type = string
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

variable "rv_shopping_agent" {
  type = object({
    display_name        = string
    app_service_account = string
    engine_suffix       = string
    secret_prefix       = optional(string, "rv-shopping-agent")
  })
}

variable "buffalo_joe" {
  type = object({
    display_name        = string
    app_service_account = string
    engine_suffix       = string
    secret_prefix       = optional(string, "buffalo-joe")
  })
}

variable "dealer_search_api_url" {
  type = string
}

variable "rv_search_api_url" {
  type = string
}

variable "rv_resolver_api_url" {
  type = string
}

variable "tow_resolver_api_url" {
  type = string
}

variable "leads_api_url" {
  type = string
}

variable "rv_logs_bucket_name" {
  type = string
}

variable "buffalo_logs_bucket_name" {
  type = string
}

variable "rv_trigger_app_service_account" {
  type = string
}

variable "buffalo_trigger_app_service_account" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}
