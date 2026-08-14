USE customer_support_sla;

CREATE TABLE IF NOT EXISTS customers (
  customer_id VARCHAR(10) PRIMARY KEY,
  customer_name VARCHAR(100) NOT NULL,
  segment VARCHAR(20) NOT NULL,
  state VARCHAR(10) NOT NULL,
  signup_date DATE NOT NULL,
  preferred_channel VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS agents (
  agent_id VARCHAR(10) PRIMARY KEY,
  agent_name VARCHAR(100) NOT NULL,
  team VARCHAR(50) NOT NULL,
  location VARCHAR(50) NOT NULL,
  hire_date DATE NOT NULL,
  experience_level VARCHAR(20) NOT NULL,
  active BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS sla_targets (
  priority VARCHAR(20) PRIMARY KEY,
  response_target_hours DECIMAL(6,2) NOT NULL,
  resolution_target_hours DECIMAL(6,2) NOT NULL,
  definition VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS tickets (
  ticket_id VARCHAR(10) PRIMARY KEY,
  customer_id VARCHAR(10) NOT NULL,
  agent_id VARCHAR(10) NOT NULL,
  created_at DATETIME NOT NULL,
  first_response_at DATETIME NOT NULL,
  resolved_at DATETIME NULL,
  status VARCHAR(20) NOT NULL,
  priority VARCHAR(20) NOT NULL,
  category VARCHAR(50) NOT NULL,
  channel VARCHAR(20) NOT NULL,
  reopened BOOLEAN NOT NULL,
  escalated BOOLEAN NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (agent_id) REFERENCES agents(agent_id),
  FOREIGN KEY (priority) REFERENCES sla_targets(priority)
);

CREATE TABLE IF NOT EXISTS satisfaction (
  survey_id VARCHAR(10) PRIMARY KEY,
  ticket_id VARCHAR(10) NOT NULL UNIQUE,
  csat_score TINYINT NOT NULL CHECK (csat_score BETWEEN 1 AND 5),
  feedback_category VARCHAR(100) NOT NULL,
  survey_date DATETIME NOT NULL,
  FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id)
);
