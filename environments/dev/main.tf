module "api_services" {
  for_each = var.api_services

  source = "../../modules/service-api"

  project_id                                  = var.project_id
  region                                      = var.region
  environment                                 = var.environment
  service_name                                = each.value.service_name
  sa_account_id                               = each.value.sa_account_id
  initial_image                               = each.value.initial_image
  invoker_service_account_ids                 = each.value.invoker_service_account_ids
  env_vars                                    = each.value.env_vars
  secrets                                     = each.value.secrets
  app_sa_roles                                = each.value.app_sa_roles
  cpu                                         = each.value.cpu
  memory                                      = each.value.memory
  max_instances                               = each.value.max_instances
  job_command                                 = each.value.job_command
  job_args                                    = each.value.job_args
  job_env_vars                                = each.value.job_env_vars
  job_cpu                                     = each.value.job_cpu
  job_memory                                  = each.value.job_memory
  job_timeout                                 = each.value.job_timeout
  job_image_tag                               = each.value.job_image_tag
  job_schedule                                = each.value.job_schedule
  job_schedule_timezone                       = each.value.job_schedule_timezone
  crs_job_args                                = each.value.crs_job_args
  crs_job_env_vars                            = each.value.crs_job_env_vars
  crs_job_cpu                                 = each.value.crs_job_cpu
  crs_job_memory                              = each.value.crs_job_memory
  crs_job_timeout                             = each.value.crs_job_timeout
  crs_job_schedule                            = each.value.crs_job_schedule
  job_name                                    = try(each.value.job_name, "")
  scheduler_name                              = try(each.value.scheduler_name, "")
  crs_job_name                                = try(each.value.crs_job_name, "")
  crs_scheduler_name                          = try(each.value.crs_scheduler_name, "")
  grant_cloud_run_job_scheduler_self_invoker  = try(each.value.grant_cloud_run_job_scheduler_self_invoker, false)
  cloud_scheduler_job_uri                     = try(each.value.cloud_scheduler_job_uri, "")
  cloud_scheduler_oauth_service_account_email = try(each.value.cloud_scheduler_oauth_service_account_email, "")
  model_cache_bucket_name                     = each.value.model_cache_bucket_name
  cloudbuild_connection                       = each.value.cloudbuild_connection
  cloudbuild_repo                             = each.value.cloudbuild_repo
  trigger_branch                              = each.value.trigger_branch
  labels                                      = merge(var.labels, each.value.labels)
}

module "gateway_pair" {
  count  = var.gateway_pair == null ? 0 : 1
  source = "../../modules/gateway-pair"

  project_id            = var.project_id
  region                = var.region
  environment           = var.environment
  artifact_registry_id  = try(var.gateway_pair.artifact_registry_id, "")
  initial_image         = try(var.gateway_pair.initial_image, "")
  cloudbuild_connection = try(var.gateway_pair.cloudbuild_connection, "")
  cloudbuild_repo       = try(var.gateway_pair.cloudbuild_repo, "")
  trigger_branch        = try(var.gateway_pair.trigger_branch, "^dev$")
  customer              = try(var.gateway_pair.customer, null)
  dealer                = try(var.gateway_pair.dealer, null)
  labels                = merge(var.labels, try(var.gateway_pair.labels, {}))
}

module "shopping_agents" {
  for_each = var.shopping_agents

  source = "../../modules/shopping-agent"

  project_id                  = var.project_id
  region                      = var.region
  environment                 = var.environment
  project_name                = each.value.project_name
  sa_account_id               = each.value.sa_account_id
  app_sa_roles                = each.value.app_sa_roles
  app_label                   = each.value.app_label
  initial_image               = each.value.initial_image
  force_destroy               = each.value.force_destroy
  enable_versioning           = each.value.enable_versioning
  model_cache_bucket_name     = each.value.model_cache_bucket_name
  recaptcha_allowed_domains   = each.value.recaptcha_allowed_domains
  feedback_logs_filter        = each.value.feedback_logs_filter
  telemetry_logs_filter       = each.value.telemetry_logs_filter
  rv_search_api_url           = each.value.rv_search_api_url
  rv_resolver_api_url         = each.value.rv_resolver_api_url
  dealer_search_api_url       = each.value.dealer_search_api_url
  tow_resolver_api_url        = each.value.tow_resolver_api_url
  leads_api_url               = each.value.leads_api_url
  env_vars                    = each.value.env_vars
  secrets                     = each.value.secrets
  cpu                         = each.value.cpu
  memory                      = each.value.memory
  concurrency                 = each.value.concurrency
  timeout                     = each.value.timeout
  min_instances               = each.value.min_instances
  max_instances               = each.value.max_instances
  cpu_idle                    = each.value.cpu_idle
  startup_cpu_boost           = each.value.startup_cpu_boost
  cloudbuild_connection       = each.value.cloudbuild_connection
  cloudbuild_repo             = each.value.cloudbuild_repo
  trigger_branch              = each.value.trigger_branch
  logs_bucket_name            = try(each.value.logs_bucket_name, "")
  analytics_dataset_id        = try(each.value.analytics_dataset_id, "")
  telemetry_dataset_id        = try(each.value.telemetry_dataset_id, "")
  logs_retention_days         = try(each.value.logs_retention_days, 3650)
  labels                      = merge(var.labels, each.value.labels)
  telemetry_embed_prefix      = each.key
  manage_cloud_run_service    = try(each.value.manage_cloud_run_service, false)
  enable_recaptcha_enterprise = try(each.value.enable_recaptcha_enterprise, false)
}

module "agent_engines" {
  count  = var.agent_engines == null ? 0 : 1
  source = "../../modules/agent-engines"

  project_id            = var.project_id
  region                = var.region
  environment           = var.environment
  cloudbuild_connection = try(var.agent_engines.cloudbuild_connection, "")
  cloudbuild_repo       = try(var.agent_engines.cloudbuild_repo, "")
  trigger_branch        = try(var.agent_engines.trigger_branch, "^dev$")
  rv_shopping_agent     = try(var.agent_engines.rv_shopping_agent, null)
  buffalo_joe           = try(var.agent_engines.buffalo_joe, null)
  labels                = var.labels

  dealer_search_api_url               = var.dealer_search_api_url
  rv_search_api_url                   = var.rv_search_api_url
  rv_resolver_api_url                 = var.rv_resolver_api_url
  tow_resolver_api_url                = var.tow_resolver_api_url
  leads_api_url                       = var.leads_api_url
  rv_logs_bucket_name                 = module.shopping_agents["rv_shopping_agent"].logs_bucket_name
  buffalo_logs_bucket_name            = module.shopping_agents["buffalo_joe"].logs_bucket_name
  rv_trigger_app_service_account      = var.rv_shopping_agent_app_sa
  buffalo_trigger_app_service_account = var.buffalo_joe_app_sa
}
