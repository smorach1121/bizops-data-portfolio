-- Analytical KPI Model for Operational Efficiency Dashboard
-- Compatible with PostgreSQL / BigQuery (adjust percentile syntax per SQL dialect)

WITH stage_durations AS (
    SELECT
        ticket_id,
        team_name,
        stage_name,
        created_at,
        completed_at,
        EXTRACT(EPOCH FROM (completed_at - created_at)) / 3600.0 AS duration_hours,
        sla_target_hours,
        CASE
            WHEN EXTRACT(EPOCH FROM (completed_at - created_at)) / 3600.0 <= sla_target_hours
            THEN 1 ELSE 0
        END AS is_sla_met,
        unit_processing_cost
    FROM ops_ticket_stages
    WHERE completed_at IS NOT NULL
),

ticket_summary AS (
    SELECT
        ticket_id,
        team_name,
        SUM(duration_hours) AS total_cycle_time_hours,
        MIN(is_sla_met) AS ticket_sla_met,
        SUM(unit_processing_cost) AS total_cost
    FROM stage_durations
    GROUP BY ticket_id, team_name
)

SELECT
    team_name,
    COUNT(*) AS total_tickets,
    ROUND(AVG(ticket_sla_met) * 100.0, 2) AS sla_compliance_pct,
    ROUND(AVG(total_cycle_time_hours), 2) AS avg_cycle_time_hours,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY total_cycle_time_hours)::numeric, 2) AS p50_cycle_time_hours,
    ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY total_cycle_time_hours)::numeric, 2) AS p90_cycle_time_hours,
    ROUND(AVG(total_cost), 2) AS avg_cost_per_ticket
FROM ticket_summary
GROUP BY team_name
ORDER BY sla_compliance_pct ASC, p90_cycle_time_hours DESC;
