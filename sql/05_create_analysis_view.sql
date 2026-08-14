USE customer_support_sla;

CREATE OR REPLACE VIEW vw_ticket_sla_analysis AS
SELECT
  -- Ticket fields
  t.ticket_id,
  t.created_at,
  t.first_response_at,
  t.resolved_at,
  t.status,
  t.priority,
  t.category,
  t.channel,
  t.reopened,
  t.escalated,

  -- Customer fields
  c.customer_id,
  c.customer_name,
  c.segment,
  c.state,
  c.signup_date,
  c.preferred_channel,

  -- Agent fields
  a.agent_id,
  a.agent_name,
  a.team,
  a.location,
  a.hire_date,
  a.experience_level,
  a.active,

  -- SLA fields
  st.response_target_hours,
  st.resolution_target_hours,

  -- Satisfaction fields (may be NULL when no survey)
  s.survey_id,
  s.csat_score,
  s.feedback_category,
  s.survey_date,

  -- Calculated fields
  -- response_hours: hours between ticket creation and first response, rounded to 2 decimals
  ROUND(TIMESTAMPDIFF(SECOND, t.created_at, t.first_response_at) / 3600.0, 2) AS response_hours,

  -- resolution_hours: NULL if resolved_at IS NULL; otherwise hours between creation and resolution, rounded to 2 decimals
  CASE WHEN t.resolved_at IS NULL THEN NULL
       ELSE ROUND(TIMESTAMPDIFF(SECOND, t.created_at, t.resolved_at) / 3600.0, 2)
  END AS resolution_hours,

  -- response_sla_met: 1 when response_hours <= response_target_hours, else 0
  CASE WHEN ROUND(TIMESTAMPDIFF(SECOND, t.created_at, t.first_response_at) / 3600.0, 2) <= st.response_target_hours THEN 1 ELSE 0 END AS response_sla_met,

  -- resolution_sla_met: NULL when resolved_at IS NULL; otherwise 1 when resolution_hours <= resolution_target_hours, else 0
  CASE WHEN t.resolved_at IS NULL THEN NULL
       WHEN ROUND(TIMESTAMPDIFF(SECOND, t.created_at, t.resolved_at) / 3600.0, 2) <= st.resolution_target_hours THEN 1
       ELSE 0 END AS resolution_sla_met,

  -- is_resolved: 1 when resolved_at IS NOT NULL, else 0
  CASE WHEN t.resolved_at IS NOT NULL THEN 1 ELSE 0 END AS is_resolved,

  -- has_survey: 1 when a survey row exists for the ticket (survey_id IS NOT NULL), else 0
  CASE WHEN s.survey_id IS NOT NULL THEN 1 ELSE 0 END AS has_survey

FROM tickets t
  INNER JOIN customers c ON t.customer_id = c.customer_id
  INNER JOIN agents a ON t.agent_id = a.agent_id
  INNER JOIN sla_targets st ON t.priority = st.priority
  LEFT JOIN satisfaction s ON t.ticket_id = s.ticket_id;

-- Read-only validation query for the created view
SELECT
          COUNT(*) AS view_rows,
          COUNT(DISTINCT ticket_id) AS distinct_tickets,
          SUM(is_resolved) AS resolved_tickets,
          SUM(has_survey) AS surveyed_tickets,
          ROUND(AVG(response_sla_met) * 100, 1) AS response_sla_rate_pct,
          ROUND(AVG(resolution_sla_met) * 100, 1) AS resolution_sla_rate_pct,
          ROUND(AVG(csat_score), 2) AS average_csat
FROM vw_ticket_sla_analysis;
