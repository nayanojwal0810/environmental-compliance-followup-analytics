DROP VIEW IF EXISTS core.vw_violation_program_profile;

CREATE VIEW core.vw_violation_program_profile AS
WITH source_programs AS (
    SELECT
        v.source_id,
        v.violation_programs,
        COUNT(*) AS violation_count,
        COUNT(DISTINCT v.violation_id) AS distinct_violations
    FROM core.violation v
    WHERE v.generated_id = FALSE
      AND v.violation_start_date IS NOT NULL
      AND v.violation_programs IS NOT NULL
      AND v.violation_programs <> ''
    GROUP BY
        v.source_id,
        v.violation_programs
),
source_summary AS (
    SELECT
        source_id,
        COUNT(*) AS distinct_program_groups,
        SUM(distinct_violations) AS violations_with_program,
        MAX(distinct_violations) AS violations_in_top_program
    FROM source_programs
    GROUP BY source_id
)
SELECT
    p.source_id,
    s.air_name,
    s.registry_id,
    p.distinct_program_groups,
    p.violations_with_program,
    p.violations_in_top_program,
    ROUND(
        100.0
        * p.violations_in_top_program
        / NULLIF(p.violations_with_program, 0),
        2
    ) AS top_program_share_pct,
    CASE
        WHEN p.distinct_program_groups = 1
        THEN 'SINGLE_PROGRAM'
        WHEN p.distinct_program_groups BETWEEN 2 AND 3
        THEN 'MULTIPLE_PROGRAMS'
        ELSE 'DIVERSIFIED_PROGRAMS'
    END AS program_profile
FROM source_summary p
JOIN core.caa_source s
    ON s.source_id = p.source_id;