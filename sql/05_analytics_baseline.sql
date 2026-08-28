CREATE OR REPLACE VIEW core.vw_facility_baseline AS
WITH violation_summary AS (
    SELECT
        v.source_id,
        COUNT(*) AS violation_count,
        COUNT(*) FILTER (
            WHERE v.generated_id = FALSE
        ) AS real_violation_count,
        COUNT(*) FILTER (
            WHERE v.generated_id = TRUE
        ) AS generated_violation_count,
        MIN(v.violation_start_date) AS first_violation_date,
        MAX(v.violation_start_date) AS latest_violation_date
    FROM core.violation v
    GROUP BY v.source_id
),
enforcement_summary AS (
    SELECT
        v.source_id,
        COUNT(DISTINCT ve.enforcement_id) AS enforcement_count
    FROM core.violation_enforcement ve
    JOIN core.violation v
        ON v.violation_id = ve.violation_id
    GROUP BY v.source_id
),
enforced_violation_summary AS (
    SELECT
        v.source_id,
        COUNT(DISTINCT v.violation_id) AS violations_with_enforcement
    FROM core.violation_enforcement ve
    JOIN core.violation v
        ON v.violation_id = ve.violation_id
    WHERE v.generated_id = FALSE
    GROUP BY v.source_id
),
evaluation_summary AS (
    SELECT
        v.source_id,
        COUNT(DISTINCT ev.violation_id) AS violations_with_evaluation
    FROM core.evaluation_violation ev
    JOIN core.violation v
        ON v.violation_id = ev.violation_id
    WHERE v.generated_id = FALSE
    GROUP BY v.source_id
)
SELECT
    s.source_id,
    s.registry_id,
    s.air_name,
    COALESCE(vs.violation_count, 0) AS violation_count,
    COALESCE(vs.real_violation_count, 0) AS real_violation_count,
    COALESCE(vs.generated_violation_count, 0) AS generated_violation_count,
    COALESCE(es.enforcement_count, 0) AS enforcement_count,
    COALESCE(evs.violations_with_enforcement, 0) AS violations_with_enforcement,
    COALESCE(evgs.violations_with_evaluation, 0) AS violations_with_evaluation,
    vs.first_violation_date,
    vs.latest_violation_date,
    CASE
        WHEN COALESCE(vs.real_violation_count, 0) > 0
        THEN ROUND(
            100.0
            * COALESCE(evs.violations_with_enforcement, 0)
            / vs.real_violation_count,
            2
        )
        ELSE NULL
    END AS enforcement_coverage_pct,
    CASE
        WHEN COALESCE(vs.real_violation_count, 0) > 0
        THEN ROUND(
            100.0
            * COALESCE(evgs.violations_with_evaluation, 0)
            / vs.real_violation_count,
            2
        )
        ELSE NULL
    END AS evaluation_coverage_pct
FROM core.caa_source s
LEFT JOIN violation_summary vs
    ON vs.source_id = s.source_id
LEFT JOIN enforcement_summary es
    ON es.source_id = s.source_id
LEFT JOIN enforced_violation_summary evs
    ON evs.source_id = s.source_id
LEFT JOIN evaluation_summary evgs
    ON evgs.source_id = s.source_id;

SELECT COUNT(*) AS baseline_rows
FROM core.vw_facility_baseline;