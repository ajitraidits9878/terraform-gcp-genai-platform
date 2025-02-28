-- Daily aggregate metrics: one row per day.

WITH daily_turns AS (
  SELECT
    DATE(timestamp)                                         AS date,
    COUNT(DISTINCT user_id)                                 AS unique_users,
    COUNT(DISTINCT session_id)                              AS unique_sessions,
    COUNT(*)                                                AS total_turns,
    CAST(AVG(total_ms) AS INT64)                            AS avg_response_ms,
    CAST(APPROX_QUANTILES(total_ms, 100)[OFFSET(50)] AS INT64) AS p50_response_ms,
    CAST(APPROX_QUANTILES(total_ms, 100)[OFFSET(95)] AS INT64) AS p95_response_ms,
    SAFE_DIVIDE(COUNTIF(had_error), COUNT(*))               AS error_rate,
    COUNTIF(tts_enabled)                                    AS tts_turns,
    SAFE_DIVIDE(COUNTIF(tts_enabled), COUNT(*))             AS tts_usage_pct,
    COUNTIF(input_modality = 'audio')                       AS audio_turns,
    SAFE_DIVIDE(COUNTIF(input_modality = 'audio'), COUNT(*)) AS audio_input_pct,
    SAFE_DIVIDE(SUM(rv_results_count), COUNT(*))            AS avg_rv_results_per_turn,
    COUNTIF(lead_submitted)                                 AS leads_submitted,
    -- Safety block rates (per layer)
    SAFE_DIVIDE(
      COUNTIF(model_armor_flagged OR gemini_safety_blocked OR input_filter_blocked OR output_filter_blocked OR llm_self_blocked),
      COUNT(*)
    )                                                       AS safety_block_rate,
    SAFE_DIVIDE(COUNTIF(model_armor_flagged), COUNT(*))     AS model_armor_block_rate,
    SAFE_DIVIDE(COUNTIF(gemini_safety_blocked), COUNT(*))   AS gemini_safety_block_rate,
    SAFE_DIVIDE(COUNTIF(input_filter_blocked), COUNT(*))    AS input_filter_block_rate,
    SAFE_DIVIDE(COUNTIF(output_filter_blocked), COUNT(*))   AS output_filter_block_rate,
    SAFE_DIVIDE(COUNTIF(llm_self_blocked), COUNT(*))        AS llm_self_blocked_rate,
  FROM `martech-integrations-dev.rv_shopping_agent_analytics.turns`
  GROUP BY date
),

daily_feedback AS (
  SELECT
    DATE(timestamp)                                         AS date,
    COUNT(*)                                                AS feedback_count,
    COUNTIF(rating = 'positive')                            AS positive_count,
  FROM `martech-integrations-dev.rv_shopping_agent_analytics.feedback`
  GROUP BY date
)

SELECT
  t.date,
  t.unique_users,
  t.unique_sessions,
  t.total_turns,
  t.avg_response_ms,
  t.p50_response_ms,
  t.p95_response_ms,
  t.error_rate,
  SAFE_DIVIDE(COALESCE(f.feedback_count, 0), t.total_turns)    AS feedback_rate,
  SAFE_DIVIDE(COALESCE(f.positive_count, 0), COALESCE(f.feedback_count, 1)) AS positive_feedback_pct,
  t.tts_usage_pct,
  t.audio_input_pct,
  t.avg_rv_results_per_turn,
  t.leads_submitted,
  t.safety_block_rate,
  t.model_armor_block_rate,
  t.gemini_safety_block_rate,
  t.input_filter_block_rate,
  t.output_filter_block_rate,
  t.llm_self_blocked_rate,
FROM daily_turns t
LEFT JOIN daily_feedback f ON t.date = f.date
ORDER BY t.date DESC
