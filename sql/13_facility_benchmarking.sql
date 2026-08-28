DROP VIEW IF EXISTS core.vw_facility_benchmarking;

CREATE VIEW core.vw_facility_benchmarking AS
WITH facility_metrics AS (
    SELECT
        source_id,
        registry_id,
        air_name,
        real_violation_count,
        violation_date_count,
        violation_span_days,
        has_recurrence,
        has_long_term_persistence,
        dated_enforcement_count,
        enforcement_events_with_later_violation,
        later_violation_rate_pct,
        has_post_enforcement_recurrence,
        latest_violation_date,
        latest_enforcement_date
    FROM core.vw_facility_priority_profile
),
population_stats AS (
    SELECT
        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY real_violation_count
        ) AS median_real_violations,
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY real_violation_count
        ) AS p75_real_violations,
        PERCENTILE_CONT(0.90) WITHIN GROUP (
            ORDER BY real_violation_count
        ) AS p90_real_violations,
        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY violation_date_count
        ) AS median_violation_dates,
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY violation_date_count
        ) AS p75_violation_dates,
        PERCENTILE_CONT(0.90) WITHIN GROUP (
            ORDER BY violation_date_count
        ) AS p90_violation_dates,
        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY dated_enforcement_count
        ) AS median_enforcement_events,
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY dated_enforcement_count
        ) AS p75_enforcement_events,
        PERCENTILE_CONT(0.90) WITHIN GROUP (
            ORDER BY dated_enforcement_count
        ) AS p90_enforcement_events
    FROM facility_metrics
)
SELECT
    f.*,
    p.median_real_violations,
    p.p75_real_violations,
    p.p90_real_violations,
    p.median_violation_dates,
    p.p75_violation_dates,
    p.p90_violation_dates,
    p.median_enforcement_events,
    p.p75_enforcement_events,
    p.p90_enforcement_events,
    CASE
        WHEN f.real_violation_count >= p.p90_real_violations
        THEN TRUE
        ELSE FALSE
    END AS meets_p90_violation_volume,
    CASE
        WHEN f.violation_date_count >= p.p90_violation_dates
        THEN TRUE
        ELSE FALSE
    END AS meets_p90_violation_date_count,
    CASE
        WHEN f.dated_enforcement_count >= p.p90_enforcement_events
        THEN TRUE
        ELSE FALSE
    END AS meets_p90_enforcement_volume
FROM facility_metrics f
CROSS JOIN population_stats p;