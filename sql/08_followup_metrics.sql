CREATE OR REPLACE VIEW core.vw_followup_metrics AS
WITH enforcement_by_violation AS (
    SELECT
        ve.violation_id,
        COUNT(DISTINCT ve.enforcement_id) AS enforcement_count,
        COUNT(DISTINCT e.enforcement_id) FILTER (
            WHERE e.enforcement_date IS NOT NULL
        ) AS dated_enforcement_count,
        MIN(e.enforcement_date) AS first_enforcement_date
    FROM core.violation_enforcement ve
    JOIN core.enforcement e
        ON e.enforcement_id = ve.enforcement_id
    GROUP BY
        ve.violation_id
)
SELECT
    v.violation_id,
    v.source_id,
    v.violation_start_date,
    CASE
        WHEN ebv.violation_id IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS has_enforcement,
    COALESCE(
        ebv.enforcement_count,
        0
    ) AS enforcement_count,
    COALESCE(
        ebv.dated_enforcement_count,
        0
    ) AS dated_enforcement_count,
    ebv.first_enforcement_date,
    CASE
        WHEN ebv.violation_id IS NULL
        THEN 'NO_LINKED_ENFORCEMENT'
        WHEN ebv.dated_enforcement_count = 0
        THEN 'LINKED_ENFORCEMENT_DATE_MISSING'
        WHEN ebv.first_enforcement_date < v.violation_start_date
        THEN 'LINKED_BEFORE_VIOLATION'
        WHEN ebv.first_enforcement_date = v.violation_start_date
        THEN 'SAME_DAY_FOLLOWUP'
        ELSE 'LATER_FOLLOWUP'
    END AS followup_timing_category,
    CASE
        WHEN ebv.first_enforcement_date > v.violation_start_date
        THEN ebv.first_enforcement_date
             - v.violation_start_date
        ELSE NULL
    END AS days_to_first_followup
FROM core.violation v
LEFT JOIN enforcement_by_violation ebv
    ON ebv.violation_id = v.violation_id
WHERE v.generated_id = FALSE
  AND v.violation_start_date IS NOT NULL;