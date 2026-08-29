DROP VIEW IF EXISTS core.vw_program_profile;

CREATE VIEW core.vw_program_profile AS
WITH program_summary AS (
    SELECT
        vp.program_code,
        COUNT(DISTINCT vp.violation_id) AS violation_count,
        COUNT(DISTINCT v.source_id) AS source_count,
        COUNT(DISTINCT v.violation_start_date) AS violation_date_count
    FROM core.violation_program vp
    JOIN core.violation v
        ON v.violation_id = vp.violation_id
    WHERE v.generated_id = FALSE
      AND v.violation_start_date IS NOT NULL
    GROUP BY
        vp.program_code
)
SELECT
    program_code,
    violation_count,
    source_count,
    violation_date_count,
    ROUND(
        100.0 * violation_count
        / NULLIF(
            SUM(violation_count) OVER (),
            0
        ),
        2
    ) AS share_of_program_assignments_pct
FROM program_summary
ORDER BY violation_count DESC;