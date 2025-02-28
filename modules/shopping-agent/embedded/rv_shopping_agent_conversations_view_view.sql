-- Session-level aggregates: one row per conversation.

WITH turn_agg AS (
  SELECT
    session_id,
    user_id,
    MIN(timestamp)                                          AS started_at,
    MAX(timestamp)                                          AS last_activity_at,
    COUNT(*)                                                AS turn_count,
    SUM(total_ms)                                           AS total_duration_ms,
    CAST(AVG(total_ms) AS INT64)                            AS avg_response_ms,
    MAX(total_ms)                                           AS max_response_ms,
    ARRAY_AGG(DISTINCT tool IGNORE NULLS)                   AS distinct_tools_used,
    SUM(rv_results_count)                                   AS total_rv_results,
    COUNTIF(had_error)                                      AS error_count,
    LOGICAL_OR(had_error)                                   AS had_errors,
    LOGICAL_OR(lead_submitted)                              AS had_lead_submission,
    ARRAY_AGG(lead_id IGNORE NULLS)                         AS lead_ids,
    COUNTIF(
      model_armor_flagged
      OR gemini_safety_blocked
      OR input_filter_blocked
      OR output_filter_blocked
      OR llm_self_blocked
    )                                                       AS safety_blocks,
    ARRAY_AGG(DISTINCT input_modality IGNORE NULLS)         AS input_modalities,
    -- Extract from last turn's session state
    ARRAY_AGG(session_state ORDER BY timestamp DESC LIMIT 1)[OFFSET(0)] AS last_session_state,
    -- Segment (take first non-null)
    ARRAY_AGG(segment_anonymous_id IGNORE NULLS ORDER BY timestamp LIMIT 1)[OFFSET(0)] AS segment_anonymous_id,
    ARRAY_AGG(segment_user_id IGNORE NULLS ORDER BY timestamp LIMIT 1)[OFFSET(0)]      AS segment_user_id,
  FROM `martech-integrations-dev.rv_shopping_agent_analytics.turns` t,
  UNNEST(IF(ARRAY_LENGTH(tools_invoked) > 0, tools_invoked, [CAST(NULL AS STRING)])) AS tool
  GROUP BY session_id, user_id
),

feedback_agg AS (
  SELECT
    session_id,
    COUNTIF(rating = 'positive')  AS positive_feedback_count,
    COUNTIF(rating = 'negative')  AS negative_feedback_count,
    COUNT(*)                      AS total_feedback_count,
  FROM `martech-integrations-dev.rv_shopping_agent_analytics.feedback`
  GROUP BY session_id
)

SELECT
  t.session_id,
  t.user_id,
  t.started_at,
  t.last_activity_at,
  t.turn_count,
  t.total_duration_ms,
  t.avg_response_ms,
  t.max_response_ms,
  t.distinct_tools_used,
  t.total_rv_results,
  COALESCE(f.positive_feedback_count, 0)  AS positive_feedback_count,
  COALESCE(f.negative_feedback_count, 0)  AS negative_feedback_count,
  SAFE_DIVIDE(COALESCE(f.total_feedback_count, 0), t.turn_count) AS feedback_rate,
  t.had_errors,
  t.error_count,
  t.had_lead_submission,
  t.lead_ids,
  t.safety_blocks,
  t.input_modalities,
  t.segment_anonymous_id,
  t.segment_user_id,
  -- Extracted from last turn's session_state JSON
  JSON_VALUE(t.last_session_state, '$.user_location.zip_code')  AS user_zip_code,
  JSON_VALUE(t.last_session_state, '$.user_location.city')      AS user_city,
  JSON_VALUE(t.last_session_state, '$.user_location.state')     AS user_state,
  CAST(JSON_VALUE(t.last_session_state, '$.search_nationally') AS BOOL) AS search_nationally,
  JSON_VALUE(t.last_session_state, '$.tow_vehicle.make')        AS tow_vehicle_make,
  JSON_VALUE(t.last_session_state, '$.tow_vehicle.model')       AS tow_vehicle_model,
  CAST(JSON_VALUE(t.last_session_state, '$.tow_vehicle.year') AS INT64) AS tow_vehicle_year,
  CAST(JSON_VALUE(t.last_session_state, '$.tow_vehicle.tow_capacity_lbs') AS INT64) AS tow_capacity_lbs,
  JSON_VALUE(JSON_QUERY_ARRAY(t.last_session_state, '$.nearby_stores')[OFFSET(0)], '$.name') AS nearest_store,
  ARRAY_LENGTH(JSON_QUERY_ARRAY(t.last_session_state, '$.submitted_leads')) AS total_leads_submitted,
FROM turn_agg t
LEFT JOIN feedback_agg f ON t.session_id = f.session_id
