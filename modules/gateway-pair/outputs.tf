output "artifact_registry_repository_id" {
  value = google_artifact_registry_repository.docker.repository_id
}

output "customer_service_name" {
  value = module.customer.service_name
}

output "dealer_service_name" {
  value = module.dealer.service_name
}

output "customer_firestore_database" {
  value = module.customer.firestore_database_name
}

output "dealer_firestore_database" {
  value = module.dealer.firestore_database_name
}

output "customer_model_armor_template" {
  value = module.customer.model_armor_template_name
}

output "dealer_model_armor_template" {
  value = module.dealer.model_armor_template_name
}

output "customer_secret_names" {
  value = module.customer.secret_names
}

output "customer_service_account_email" {
  value = module.customer.service_account_email
}

output "customer_service_url" {
  value = module.customer.service_url
}

output "dealer_secret_names" {
  value = module.dealer.secret_names
}

output "dealer_service_account_email" {
  value = module.dealer.service_account_email
}

output "dealer_service_url" {
  value = module.dealer.service_url
}
