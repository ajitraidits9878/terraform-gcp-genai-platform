output "service_name" {
  value = var.manage_cloud_run_service ? google_cloud_run_v2_service.service[0].name : ""
}

output "app_service_account_email" {
  value = google_service_account.app_sa.email
}

output "logs_bucket_name" {
  value = length(google_storage_bucket.logs_data_bucket) > 0 ? google_storage_bucket.logs_data_bucket[0].name : ""
}

output "analytics_dataset_id" {
  value = length(google_bigquery_dataset.analytics_dataset) > 0 ? google_bigquery_dataset.analytics_dataset[0].dataset_id : ""
}

output "telemetry_dataset_id" {
  value = length(google_bigquery_dataset.telemetry_dataset) > 0 ? google_bigquery_dataset.telemetry_dataset[0].dataset_id : ""
}

output "secret_names" {
  value = { for k, v in var.secrets : k => google_secret_manager_secret.secrets[k].secret_id }
}

output "recaptcha_site_key_id" {
  value = var.enable_recaptcha_enterprise ? google_recaptcha_enterprise_key.site_key[0].name : ""
}
