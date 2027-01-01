-- 3. 80/20 Pareto Root Cause Analysis (RCA) by issue category
WITH category_breaches AS (
    SELECT
        issue_category,
        COUNT(*) AS total_tickets,
        SUM(is_sla_breached) AS breached_tickets,
        ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS category_breach_rate
    FROM vw_cleaned_tickets
    GROUP BY issue_category
),
pareto_calc AS (
    SELECT
        issue_category,
        total_tickets,
        breached_tickets,
        category_breach_rate,
        ROUND(100.0 * breached_tickets / SUM(breached_tickets) OVER (), 2) AS share_of_all_breaches_pct,
        ROUND(
            100.0 * SUM(breached_tickets) OVER (
                ORDER BY breached_tickets DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / SUM(breached_tickets) OVER (), 2
        ) AS cumulative_breach_share_pct
    FROM category_breaches
)
SELECT
    issue_category,
    total_tickets,
    breached_tickets,
    category_breach_rate,
    share_of_all_breaches_pct,
    cumulative_breach_share_pct,
    CASE WHEN cumulative_breach_share_pct <= 80.0 THEN 'Top 80% Driver' ELSE 'Tail' END AS pareto_group
FROM pareto_calc
ORDER BY breached_tickets DESC;
