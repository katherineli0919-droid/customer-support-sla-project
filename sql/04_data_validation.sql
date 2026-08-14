-- 04_data_validation.sql
-- Validation SQL checks for customer_support_sla (no data modifications)

-- 1) Count records in each table
SELECT 'customers' AS table_name, COUNT(*) AS cnt FROM customers;
SELECT 'agents' AS table_name, COUNT(*) AS cnt FROM agents;
SELECT 'sla_targets' AS table_name, COUNT(*) AS cnt FROM sla_targets;
SELECT 'tickets' AS table_name, COUNT(*) AS cnt FROM tickets;
SELECT 'satisfaction' AS table_name, COUNT(*) AS cnt FROM satisfaction;

-- 2) Check for tickets referencing non-existent customers (invalid customer_id)
SELECT COUNT(*) AS tickets_with_invalid_customer_id
FROM tickets t
LEFT JOIN customers c ON t.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
-- Optional sample listing (uncomment to inspect records):
-- SELECT t.ticket_id, t.customer_id FROM tickets t LEFT JOIN customers c ON t.customer_id = c.customer_id WHERE c.customer_id IS NULL LIMIT 100;

-- 3) Check for tickets referencing non-existent agents (invalid agent_id)
SELECT COUNT(*) AS tickets_with_invalid_agent_id
FROM tickets t
LEFT JOIN agents a ON t.agent_id = a.agent_id
WHERE a.agent_id IS NULL;
-- Optional sample listing:
-- SELECT t.ticket_id, t.agent_id FROM tickets t LEFT JOIN agents a ON t.agent_id = a.agent_id WHERE a.agent_id IS NULL LIMIT 100;

-- 4) Check for tickets referencing non-existent SLA priorities (invalid priority)
SELECT COUNT(*) AS tickets_with_invalid_priority
FROM tickets t
LEFT JOIN sla_targets s ON t.priority = s.priority
WHERE s.priority IS NULL;
-- Optional sample listing:
-- SELECT t.ticket_id, t.priority FROM tickets t LEFT JOIN sla_targets s ON t.priority = s.priority WHERE s.priority IS NULL LIMIT 100;

-- 5) Check for satisfaction entries referencing non-existent tickets (invalid ticket_id)
SELECT COUNT(*) AS satisfaction_with_invalid_ticket_id
FROM satisfaction s
LEFT JOIN tickets t ON s.ticket_id = t.ticket_id
WHERE t.ticket_id IS NULL;
-- Optional sample listing:
-- SELECT s.survey_id, s.ticket_id FROM satisfaction s LEFT JOIN tickets t ON s.ticket_id = t.ticket_id WHERE t.ticket_id IS NULL LIMIT 100;

-- 6) Check primary key duplicates for each table
SELECT customer_id AS pk_value, COUNT(*) AS cnt FROM customers GROUP BY customer_id HAVING COUNT(*) > 1;
SELECT agent_id AS pk_value, COUNT(*) AS cnt FROM agents GROUP BY agent_id HAVING COUNT(*) > 1;
SELECT priority AS pk_value, COUNT(*) AS cnt FROM sla_targets GROUP BY priority HAVING COUNT(*) > 1;
SELECT ticket_id AS pk_value, COUNT(*) AS cnt FROM tickets GROUP BY ticket_id HAVING COUNT(*) > 1;
SELECT survey_id AS pk_value, COUNT(*) AS cnt FROM satisfaction GROUP BY survey_id HAVING COUNT(*) > 1;

-- 7) Check tickets where created_at is later than first_response_at (created_at > first_response_at)
SELECT COUNT(*) AS tickets_created_after_first_response FROM tickets WHERE created_at > first_response_at;
-- Optional sample listing:
-- SELECT ticket_id, created_at, first_response_at FROM tickets WHERE created_at > first_response_at LIMIT 100;

-- 8) Check tickets where resolved_at is earlier than created_at (resolved_at < created_at)
SELECT COUNT(*) AS tickets_resolved_before_created FROM tickets WHERE resolved_at IS NOT NULL AND resolved_at < created_at;
-- Optional sample listing:
-- SELECT ticket_id, resolved_at, created_at FROM tickets WHERE resolved_at IS NOT NULL AND resolved_at < created_at LIMIT 100;

-- 9) Check satisfaction.csat_score not between 1 and 5 (or NULL)
SELECT COUNT(*) AS invalid_csats FROM satisfaction WHERE csat_score IS NULL OR csat_score NOT BETWEEN 1 AND 5;
-- Optional sample listing:
-- SELECT survey_id, ticket_id, csat_score FROM satisfaction WHERE csat_score IS NULL OR csat_score NOT BETWEEN 1 AND 5 LIMIT 100;
