-- 2. Daily SLA breach trends with 7-day rolling average & WoW delta
WITH daily_metrics AS (
    SELECT
        DATE(created_at) AS ticket_date,
        COUNT(*) AS total_tickets,
        SUM(is_sla_breached) AS breached_tickets,
        ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS breach_rate_pct,
        ROUND(AVG(frt_minutes), 1) AS avg_frt_mins,
        ROUND(AVG(qa_audit_score), 2) AS avg_qa_score
    FROM vw_cleaned_tickets
    GROUP BY DATE(created_at)
)
SELECT
    ticket_date,
    total_tickets,
    breached_tickets,
    breach_rate_pct,
    ROUND(
        AVG(breach_rate_pct) OVER (
            ORDER BY ticket_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_7d_breach_pct,
    LAG(breach_rate_pct, 7) OVER (ORDER BY ticket_date) AS breach_rate_last_week,
    avg_frt_mins,
    avg_qa_score
FROM daily_metrics
ORDER BY ticket_date DESC;
