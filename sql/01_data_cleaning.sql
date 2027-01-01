-- 1. Standardize raw tickets and compute SLA targets & breach flags
CREATE OR REPLACE VIEW vw_cleaned_tickets AS
SELECT
    ticket_id,
    created_at,
    first_response_at,
    resolved_at,
    TRIM(LOWER(channel)) AS channel,
    TRIM(issue_category) AS issue_category,
    UPPER(priority) AS priority,
    agent_id,
    region,
    qa_audit_score,
    -- Extract time features for shift/peak analysis
    EXTRACT(HOUR FROM created_at) AS created_hour_utc,
    TO_CHAR(created_at, 'Day') AS day_of_week,
    -- First Response Time (FRT) in minutes
    EXTRACT(EPOCH FROM (first_response_at - created_at)) / 60.0 AS frt_minutes,
    -- Resolution Time (MTTR) in hours
    EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600.0 AS resolution_hours,
    -- SLA target thresholds by priority (hours)
    CASE UPPER(priority)
        WHEN 'CRITICAL' THEN 4
        WHEN 'HIGH'     THEN 8
        WHEN 'MEDIUM'   THEN 24
        ELSE 48
    END AS sla_target_hours,
    -- Binary SLA breach flag
    CASE
        WHEN EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600.0 >
             CASE UPPER(priority)
                 WHEN 'CRITICAL' THEN 4
                 WHEN 'HIGH'     THEN 8
                 WHEN 'MEDIUM'   THEN 24
                 ELSE 48
             END
        THEN 1 ELSE 0
    END AS is_sla_breached
FROM raw_tickets
WHERE created_at IS NOT NULL
  AND resolved_at >= created_at;
