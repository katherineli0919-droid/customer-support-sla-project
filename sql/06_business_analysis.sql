-- USE customer_support_sla;

-- Analysis 1: Overall support performance

SELECT
    COUNT(*) AS total_tickets,
    SUM(is_resolved) AS resolved_tickets,
    SUM(has_survey) AS surveyed_tickets,
    ROUND(AVG(response_hours), 2) AS avg_response_hours,
    ROUND(AVG(resolution_hours), 2) AS avg_resolution_hours,
    ROUND(AVG(response_sla_met) * 100, 1) AS response_sla_rate_pct,
    ROUND(AVG(resolution_sla_met) * 100, 1) AS resolution_sla_rate_pct,
    ROUND(AVG(csat_score), 2) AS avg_csat
FROM vw_ticket_sla_analysis;

-- Analysis 2: Monthly ticket volume trend
SELECT
    DATE_FORMAT(created_at, '%Y-%m') AS ticket_month,
   count(*) AS total_tickets
FROM vw_ticket_sla_analysis
GROUP BY ticket_month
ORDER BY ticket_month;
SELECT COUNT(*) AS total_check
FROM vw_ticket_sla_analysis;

-- Analysis 3: SLA performance by priority
SELECT
    priority,
    COUNT(*) AS total_tickets,
    ROUND(AVG(response_hours), 2) AS avg_response_hours,
    ROUND(AVG(response_sla_met) * 100, 1) AS response_sla_rate_pct,
    ROUND(AVG(resolution_hours), 2) AS avg_resolution_hours,
    ROUND(AVG(resolution_sla_met) * 100, 1) AS resolution_sla_rate_pct
FROM vw_ticket_sla_analysis
GROUP BY priority
ORDER BY FIELD(priority, 'Urgent', 'High', 'Medium', 'Low');

-- Analysis 4: Performance by ticket category
SELECT
    category,
    COUNT(*) AS total_tickets,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM vw_ticket_sla_analysis), 1) AS ticket_share_pct,
    ROUND(AVG(response_hours), 2) AS avg_response_hours,
    ROUND(AVG(response_sla_met) * 100, 1) AS response_sla_rate_pct,
    ROUND(AVG(csat_score), 2) AS avg_csat
FROM vw_ticket_sla_analysis
GROUP BY category
ORDER BY total_tickets DESC;

-- Analysis 5: Agent performance and ranking
SELECT
    agent_id,
    agent_name,
    team,
    COUNT(*) AS total_tickets,
    SUM(is_resolved) AS resolved_tickets,
    SUM(has_survey) AS surveyed_tickets,
    ROUND(AVG(response_sla_met) * 100, 1) AS response_sla_rate_pct,
    ROUND(AVG(resolution_sla_met) * 100, 1) AS resolution_sla_rate_pct,
    ROUND(AVG(csat_score), 2) AS avg_csat,
    RANK() OVER (
        ORDER BY AVG(resolution_sla_met) DESC
    ) AS resolution_sla_rank
FROM vw_ticket_sla_analysis
GROUP BY agent_id, agent_name, team
ORDER BY resolution_sla_rank, agent_name;

-- Analysis 6: Relationship between SLA performance and CSAT
SELECT
    CASE
        WHEN response_sla_met = 1 AND resolution_sla_met = 1
            THEN 'Both SLA Met'
        WHEN response_sla_met = 0 AND resolution_sla_met = 1
            THEN 'Response SLA Missed'
        WHEN response_sla_met = 1 AND resolution_sla_met = 0
            THEN 'Resolution SLA Missed'
        ELSE 'Both SLA Missed'
    END AS sla_outcome,
    COUNT(*) AS surveyed_tickets,
    ROUND(AVG(csat_score), 2) AS avg_csat,
    ROUND(AVG(csat_score >= 4) * 100, 1) AS positive_csat_rate_pct
FROM vw_ticket_sla_analysis
WHERE has_survey = 1
  AND resolution_sla_met IS NOT NULL
GROUP BY sla_outcome
ORDER BY avg_csat DESC;

SELECT *
FROM vw_ticket_sla_analysis
ORDER BY ticket_id;