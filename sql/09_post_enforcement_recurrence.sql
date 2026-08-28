DROP VIEW IF EXISTS core.vw_post_enforcement_recurrence;

CREATE VIEW core.vw_post_enforcement_recurrence AS
WITH source_enforcement AS (
    SELECT DISTINCT
        v.source_id,
        ve.enforcement_id,
        e.enforcement_date
    FROM core.violation_enforcement ve
    JOIN core.violation v
        ON v.violation_id = ve.violation_id
    JOIN core.enforcement e
        ON e.enforcement_id = ve.enforcement_id
    WHERE v.generated_id = FALSE
      AND e.enforcement_date IS NOT NULL
),
candidate_next_violations AS (
    SELECT
        se.source_id,
        se.enforcement_id,
        se.enforcement_date,
        v.violation_id AS next_violation_id,
        v.violation_start_date AS next_violation_date,
        v.violation_type AS next_violation_type,
        v.violation_programs AS next_violation_programs,
        v.violation_start_date - se.enforcement_date AS days_to_next_violation,
        ROW_NUMBER() OVER (
            PARTITION BY
                se.source_id,
                se.enforcement_id
            ORDER BY
                v.violation_start_date,
                v.violation_id
        ) AS rn
    FROM source_enforcement se
    LEFT JOIN core.violation v
        ON v.source_id = se.source_id
       AND v.generated_id = FALSE
       AND v.violation_start_date IS NOT NULL
       AND v.violation_start_date > se.enforcement_date
)
SELECT
    source_id,
    enforcement_id,
    enforcement_date,
    next_violation_id,
    next_violation_date,
    next_violation_type,
    next_violation_programs,
    days_to_next_violation,
    CASE
        WHEN next_violation_id IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS has_later_violation
FROM candidate_next_violations
WHERE rn = 1;