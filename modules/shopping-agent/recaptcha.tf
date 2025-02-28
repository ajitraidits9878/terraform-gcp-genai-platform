resource "google_recaptcha_enterprise_key" "site_key" {
  count = var.enable_recaptcha_enterprise ? 1 : 0

  project      = var.project_id
  display_name = "${var.project_name} reCAPTCHA Key"
  labels       = local.common_labels

  web_settings {
    integration_type  = "SCORE"
    allow_all_domains = false
    allow_amp_traffic = false
    allowed_domains   = var.recaptcha_allowed_domains
  }
}
