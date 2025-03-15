output "secret_names" {
  value = module.api_services["tow_vehicle"].secret_names
}

output "service_account_email" {
  value = module.api_services["tow_vehicle"].service_account_email
}

output "service_url" {
  value = module.api_services["tow_vehicle"].service_url
}

output "buffalo_joe_analytics_dataset_id" {
  value = module.shopping_agents["buffalo_joe"].analytics_dataset_id
}

output "buffalo_joe_logs_bucket_name" {
  value = module.shopping_agents["buffalo_joe"].logs_bucket_name
}

output "buffalo_joe_secret_names" {
  value = module.shopping_agents["buffalo_joe"].secret_names
}

output "buffalo_joe_service_account_email" {
  value = module.shopping_agents["buffalo_joe"].app_service_account_email
}

output "rv_shopping_agent_analytics_dataset_id" {
  value = module.shopping_agents["rv_shopping_agent"].analytics_dataset_id
}

output "rv_shopping_agent_logs_bucket_name" {
  value = module.shopping_agents["rv_shopping_agent"].logs_bucket_name
}

output "rv_shopping_agent_recaptcha_site_key_id" {
  value = module.shopping_agents["rv_shopping_agent"].recaptcha_site_key_id
}

output "rv_shopping_agent_secret_names" {
  value = module.shopping_agents["rv_shopping_agent"].secret_names
}

output "rv_shopping_agent_service_account_email" {
  value = module.shopping_agents["rv_shopping_agent"].app_service_account_email
}

output "customer_firestore_database" {
  value = module.gateway_pair[0].customer_firestore_database
}

output "customer_model_armor_template" {
  value = module.gateway_pair[0].customer_model_armor_template
}

output "customer_secret_names" {
  value = module.gateway_pair[0].customer_secret_names
}

output "customer_service_account_email" {
  value = module.gateway_pair[0].customer_service_account_email
}

output "customer_service_url" {
  value = module.gateway_pair[0].customer_service_url
}

output "dealer_firestore_database" {
  value = module.gateway_pair[0].dealer_firestore_database
}

output "dealer_model_armor_template" {
  value = module.gateway_pair[0].dealer_model_armor_template
}

output "dealer_secret_names" {
  value = module.gateway_pair[0].dealer_secret_names
}

output "dealer_service_account_email" {
  value = module.gateway_pair[0].dealer_service_account_email
}

output "dealer_service_url" {
  value = module.gateway_pair[0].dealer_service_url
}

output "model_cache_bucket_name" {
  value = module.api_services["rv_assistant_search"].model_cache_bucket_name
}
