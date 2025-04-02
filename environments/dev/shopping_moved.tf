moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_connection.genai_telemetry_connection
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_connection.genai_telemetry_connection[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_dataset.analytics_dataset
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_dataset.analytics_dataset[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_dataset.telemetry_dataset
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_dataset.telemetry_dataset[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_dataset_iam_member.analytics_writer
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_dataset_iam_member.analytics_writer[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.turns
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.turns[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.feedback
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.feedback[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.completions_external_table
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.completions_external_table[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.completions_view
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.completions_view[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.conversations_view
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.conversations_view[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.daily_stats_view
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.daily_stats_view[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_bigquery_table.turns_with_feedback_view
  to   = module.shopping_agents["buffalo_joe"].google_bigquery_table.turns_with_feedback_view[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_storage_bucket.logs_data_bucket
  to   = module.shopping_agents["buffalo_joe"].google_storage_bucket.logs_data_bucket[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_logging_project_bucket_config.genai_telemetry_bucket
  to   = module.shopping_agents["buffalo_joe"].google_logging_project_bucket_config.genai_telemetry_bucket[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_logging_project_sink.genai_logs_to_bucket
  to   = module.shopping_agents["buffalo_joe"].google_logging_project_sink.genai_logs_to_bucket[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_logging_linked_dataset.genai_logs_linked_dataset
  to   = module.shopping_agents["buffalo_joe"].google_logging_linked_dataset.genai_logs_linked_dataset[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].google_storage_bucket_iam_member.telemetry_connection_access
  to   = module.shopping_agents["buffalo_joe"].google_storage_bucket_iam_member.telemetry_connection_access[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].time_sleep.wait_for_bq_connection_sa
  to   = module.shopping_agents["buffalo_joe"].time_sleep.wait_for_bq_connection_sa[0]
}

moved {
  from = module.shopping_agents["buffalo_joe"].time_sleep.wait_for_linked_dataset
  to   = module.shopping_agents["buffalo_joe"].time_sleep.wait_for_linked_dataset[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_connection.genai_telemetry_connection
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_connection.genai_telemetry_connection[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset.analytics_dataset
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset.analytics_dataset[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset.telemetry_dataset
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset.telemetry_dataset[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset_iam_member.analytics_writer
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_dataset_iam_member.analytics_writer[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.turns
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.turns[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.feedback
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.feedback[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.completions_external_table
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.completions_external_table[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.completions_view
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.completions_view[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.conversations_view
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.conversations_view[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.daily_stats_view
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.daily_stats_view[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.turns_with_feedback_view
  to   = module.shopping_agents["rv_shopping_agent"].google_bigquery_table.turns_with_feedback_view[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_storage_bucket.logs_data_bucket
  to   = module.shopping_agents["rv_shopping_agent"].google_storage_bucket.logs_data_bucket[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_logging_project_bucket_config.genai_telemetry_bucket
  to   = module.shopping_agents["rv_shopping_agent"].google_logging_project_bucket_config.genai_telemetry_bucket[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_logging_project_sink.genai_logs_to_bucket
  to   = module.shopping_agents["rv_shopping_agent"].google_logging_project_sink.genai_logs_to_bucket[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_logging_linked_dataset.genai_logs_linked_dataset
  to   = module.shopping_agents["rv_shopping_agent"].google_logging_linked_dataset.genai_logs_linked_dataset[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].google_storage_bucket_iam_member.telemetry_connection_access
  to   = module.shopping_agents["rv_shopping_agent"].google_storage_bucket_iam_member.telemetry_connection_access[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].time_sleep.wait_for_bq_connection_sa
  to   = module.shopping_agents["rv_shopping_agent"].time_sleep.wait_for_bq_connection_sa[0]
}

moved {
  from = module.shopping_agents["rv_shopping_agent"].time_sleep.wait_for_linked_dataset
  to   = module.shopping_agents["rv_shopping_agent"].time_sleep.wait_for_linked_dataset[0]
}
