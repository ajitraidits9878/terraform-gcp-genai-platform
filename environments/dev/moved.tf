moved {
  from = module.api_services["dealer_search"].google_cloud_run_v2_job.db_refresh
  to   = module.api_services["dealer_search"].google_cloud_run_v2_job.job[0]
}

moved {
  from = module.api_services["dealer_search"].google_cloud_scheduler_job.db_refresh[0]
  to   = module.api_services["dealer_search"].google_cloud_scheduler_job.job[0]
}

moved {
  from = module.api_services["dealer_search"].google_secret_manager_secret.api_key
  to   = module.api_services["dealer_search"].google_secret_manager_secret.secrets["api_key"]
}

moved {
  from = module.api_services["dealer_search"].google_secret_manager_secret.db_pass
  to   = module.api_services["dealer_search"].google_secret_manager_secret.secrets["db_pass"]
}

moved {
  from = module.api_services["dealer_search"].google_secret_manager_secret_version.api_key
  to   = module.api_services["dealer_search"].google_secret_manager_secret_version.secrets["api_key"]
}

moved {
  from = module.api_services["dealer_search"].google_secret_manager_secret_version.db_pass
  to   = module.api_services["dealer_search"].google_secret_manager_secret_version.secrets["db_pass"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_cloud_run_v2_job.crs_features_refresh
  to   = module.api_services["rv_assistant_search"].google_cloud_run_v2_job.crs_job[0]
}

moved {
  from = module.api_services["rv_assistant_search"].google_cloud_run_v2_job.db_refresh
  to   = module.api_services["rv_assistant_search"].google_cloud_run_v2_job.job[0]
}

moved {
  from = module.api_services["rv_assistant_search"].google_cloud_scheduler_job.crs_features_refresh[0]
  to   = module.api_services["rv_assistant_search"].google_cloud_scheduler_job.crs_job[0]
}

moved {
  from = module.api_services["rv_assistant_search"].google_cloud_scheduler_job.db_refresh[0]
  to   = module.api_services["rv_assistant_search"].google_cloud_scheduler_job.job[0]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.api_key
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["api_key"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.hf_token
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["hf_token"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.integrations_db_password
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["integrations_db_password"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.postgres_password
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["postgres_password"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.sf_pass
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["sf_pass"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret.sf_token
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret.secrets["sf_token"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.api_key
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["api_key"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.hf_token
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["hf_token"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.integrations_db_password
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["integrations_db_password"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.postgres_password
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["postgres_password"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.sf_pass
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["sf_pass"]
}

moved {
  from = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.sf_token
  to   = module.api_services["rv_assistant_search"].google_secret_manager_secret_version.secrets["sf_token"]
}

moved {
  from = module.api_services["tow_vehicle"].google_cloud_run_v2_job.data_refresh
  to   = module.api_services["tow_vehicle"].google_cloud_run_v2_job.job[0]
}

moved {
  from = module.api_services["tow_vehicle"].google_cloud_scheduler_job.data_refresh
  to   = module.api_services["tow_vehicle"].google_cloud_scheduler_job.job[0]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret.api_key
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret.secrets["api_key"]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret.db_password
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret.secrets["db_password"]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret.sftp_pass
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret.secrets["sftp_pass"]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret_version.api_key
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret_version.secrets["api_key"]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret_version.db_password
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret_version.secrets["db_password"]
}

moved {
  from = module.api_services["tow_vehicle"].google_secret_manager_secret_version.sftp_pass
  to   = module.api_services["tow_vehicle"].google_secret_manager_secret_version.secrets["sftp_pass"]
}

moved {
  from = module.api_services["tow_vehicle"].google_cloud_run_v2_job_iam_member.scheduler_invoker
  to   = module.api_services["tow_vehicle"].google_cloud_run_v2_job_iam_member.scheduler_invoker[0]
}

