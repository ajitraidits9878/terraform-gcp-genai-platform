output "service_name" {
  value = google_cloud_run_v2_service.service.name
}

output "service_url" {
  value = google_cloud_run_v2_service.service.uri
}

output "secret_names" {
  value = { for k, v in var.secrets : k => google_secret_manager_secret.secrets[k].secret_id }
}

output "service_account_email" {
  value = google_service_account.app_sa.email
}

output "firestore_database_name" {
  value = var.firestore_database_name
}

output "model_armor_template_name" {
  value = var.firestore_database_name
}
