-- Turns joined with feedback.
-- Primary query surface for per-turn analysis.
--
-- Joins on turn_id (ADK invocation_id) — a stable, framework-provided
-- identifier that is the same in both the turns and feedback tables.

SELECT
  t.*,
  f.rating              AS feedback_rating,
  f.score               AS feedback_score,
  f.text                AS feedback_text,
  f.timestamp           AS feedback_timestamp
FROM `martech-integrations-dev.rv_shopping_agent_analytics.turns` t
LEFT JOIN `martech-integrations-dev.rv_shopping_agent_analytics.feedback` f
  ON  t.session_id = f.session_id
  AND t.turn_id    = f.turn_id
