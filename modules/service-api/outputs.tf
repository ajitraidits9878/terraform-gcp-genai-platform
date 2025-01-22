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

output "artifact_registry_repository_id" {
  value = google_artifact_registry_repository.docker.repository_id
}

output "model_cache_bucket_name" {
  value = length(google_storage_bucket.model_cache) > 0 ? google_storage_bucket.model_cache[0].name : ""
}
