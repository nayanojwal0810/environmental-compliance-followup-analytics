CREATE OR REPLACE VIEW core.vw_persistence_metrics AS
SELECT
    v.source_id,
    s.registry_id,
    s.air_name,
    COUNT(*) AS real_violation_count,
    COUNT(DISTINCT v.violation_start_date) AS violation_date_count,
    MIN(v.violation_start_date) AS first_violation_date,
    MAX(v.violation_start_date) AS latest_violation_date,
    MAX(v.violation_start_date)
        - MIN(v.violation_start_date) AS violation_span_days,
    CASE
        WHEN COUNT(DISTINCT v.violation_start_date) >= 2
        THEN TRUE
        ELSE FALSE
    END AS has_recurrence,
    CASE
        WHEN COUNT(DISTINCT v.violation_start_date) >= 2
         AND MAX(v.violation_start_date)
             - MIN(v.violation_start_date) > 365
        THEN TRUE
        ELSE FALSE
    END AS has_long_term_persistence
FROM core.violation v
JOIN core.caa_source s
    ON s.source_id = v.source_id
WHERE v.generated_id = FALSE
  AND v.violation_start_date IS NOT NULL
GROUP BY
    v.source_id,
    s.registry_id,
    s.air_name;