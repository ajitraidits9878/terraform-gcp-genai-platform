# BigQuery external table + views (state-aligned; SQL under embedded/)

resource "google_bigquery_table" "completions_external_table" {
  count = var.telemetry_dataset_id != "" && var.logs_bucket_name != "" ? 1 : 0

  project             = var.project_id
  dataset_id          = google_bigquery_dataset.telemetry_dataset[0].dataset_id
  table_id            = "completions"
  deletion_protection = false

  external_data_configuration {
    autodetect            = false
    source_format         = "NEWLINE_DELIMITED_JSON"
    ignore_unknown_values = true
    max_bad_records       = 1000
    connection_id = "${data.google_project.project.number}.${var.region}.${google_bigquery_connection.genai_telemetry_connection[0].connection_id}"
    source_uris   = ["gs://${var.logs_bucket_name}/completions/*"]
  }

  depends_on = [
    google_bigquery_dataset.telemetry_dataset[0],
    google_bigquery_connection.genai_telemetry_connection[0],
  ]
}

resource "google_bigquery_table" "completions_view" {
  count      = var.telemetry_dataset_id != "" ? 1 : 0
  project    = var.project_id
  dataset_id = google_bigquery_dataset.telemetry_dataset[0].dataset_id
  table_id   = "completions_view"

  description         = "View of GenAI completion logs joined with the GCS prompt/response external table"
  deletion_protection = false

  view {
    query          = file("${path.module}/embedded/${var.telemetry_embed_prefix}_completions_view_view.sql")
    use_legacy_sql = false
  }

  depends_on = [
    google_bigquery_table.completions_external_table[0],
    google_logging_linked_dataset.genai_logs_linked_dataset[0],
  ]
}

resource "google_bigquery_table" "conversations_view" {
  count      = var.analytics_dataset_id != "" ? 1 : 0
  project    = var.project_id
  dataset_id = google_bigquery_dataset.analytics_dataset[0].dataset_id
  table_id   = "conversations"

  description         = "Session-level aggregates: timing, tools, feedback, leads, safety"
  deletion_protection = false

  view {
    query          = file("${path.module}/embedded/${var.telemetry_embed_prefix}_conversations_view_view.sql")
    use_legacy_sql = false
  }

  depends_on = [
    google_bigquery_table.turns[0],
    google_bigquery_table.feedback[0],
  ]
}

resource "google_bigquery_table" "daily_stats_view" {
  count      = var.analytics_dataset_id != "" ? 1 : 0
  project    = var.project_id
  dataset_id = google_bigquery_dataset.analytics_dataset[0].dataset_id
  table_id   = "daily_stats"

  description         = "Daily aggregate metrics: volume, performance, feedback, safety"
  deletion_protection = false

  view {
    query          = file("${path.module}/embedded/${var.telemetry_embed_prefix}_daily_stats_view_view.sql")
    use_legacy_sql = false
  }

  depends_on = [
    google_bigquery_table.turns[0],
    google_bigquery_table.feedback[0],
  ]
}

resource "google_bigquery_table" "turns_with_feedback_view" {
  count       = var.analytics_dataset_id != "" ? 1 : 0
  project     = var.project_id
  dataset_id  = google_bigquery_dataset.analytics_dataset[0].dataset_id
  table_id    = "turns_with_feedback"
  description = "Turns joined with feedback — primary query surface for per-turn analysis"

  deletion_protection = false

  view {
    query          = file("${path.module}/embedded/${var.telemetry_embed_prefix}_turns_with_feedback_view_view.sql")
    use_legacy_sql = false
  }

  depends_on = [
    google_bigquery_table.turns[0],
    google_bigquery_table.feedback[0],
  ]
}

resource "time_sleep" "wait_for_linked_dataset" {
  count           = var.logs_bucket_name != "" ? 1 : 0
  create_duration = "10s"

  depends_on = [
    google_logging_linked_dataset.genai_logs_linked_dataset[0],
    google_logging_project_sink.genai_logs_to_bucket[0],
    google_logging_project_bucket_config.genai_telemetry_bucket[0],
  ]
}
