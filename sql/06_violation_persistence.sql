CREATE OR REPLACE VIEW core.vw_violation_persistence AS
WITH ordered_violations AS (
    SELECT
        v.source_id,
        v.violation_id,
        v.violation_start_date,
        LAG(v.violation_start_date)
            OVER (
                PARTITION BY v.source_id
                ORDER BY
                    v.violation_start_date,
                    v.violation_id
            ) AS previous_violation_date,
        LAG(v.violation_id)
            OVER (
                PARTITION BY v.source_id
                ORDER BY
                    v.violation_start_date,
                    v.violation_id
            ) AS previous_violation_id
    FROM core.violation v
    WHERE v.generated_id = FALSE
      AND v.violation_start_date IS NOT NULL
)
SELECT
    source_id,
    violation_id,
    violation_start_date,
    previous_violation_id,
    previous_violation_date,
    CASE
        WHEN previous_violation_id IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS is_repeat_violation,
    CASE
        WHEN previous_violation_date IS NOT NULL
        THEN violation_start_date - previous_violation_date
        ELSE NULL
    END AS days_since_previous_violation
FROM ordered_violations;