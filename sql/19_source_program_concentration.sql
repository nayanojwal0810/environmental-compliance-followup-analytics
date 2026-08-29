DROP VIEW IF EXISTS core.vw_source_program_concentration;

CREATE VIEW core.vw_source_program_concentration AS
WITH source_program_counts AS (
    SELECT
        v.source_id,
        vp.program_code,
        COUNT(DISTINCT v.violation_id) AS violation_count
    FROM core.violation v
    JOIN core.violation_program vp
        ON vp.violation_id = v.violation_id
    WHERE v.generated_id = FALSE
      AND v.violation_start_date IS NOT NULL
    GROUP BY
        v.source_id,
        vp.program_code
),
ranked_programs AS (
    SELECT
        source_id,
        program_code,
        violation_count,
        SUM(violation_count) OVER (
            PARTITION BY source_id
        ) AS total_program_assignments,
        ROW_NUMBER() OVER (
            PARTITION BY source_id
            ORDER BY
                violation_count DESC,
                program_code
        ) AS program_rank
    FROM source_program_counts
)
SELECT
    r.source_id,
    s.registry_id,
    s.air_name,
    r.program_code AS dominant_program_code,
    r.violation_count AS dominant_program_violation_count,
    r.total_program_assignments,
    ROUND(
        100.0
        * r.violation_count
        / NULLIF(r.total_program_assignments, 0),
        2
    ) AS dominant_program_share_pct,
    d.distinct_program_count,
    CASE
        WHEN d.distinct_program_count = 1
        THEN 'SINGLE_PROGRAM'
        WHEN d.distinct_program_count BETWEEN 2 AND 3
        THEN 'MULTIPLE_PROGRAMS'
        ELSE 'DIVERSIFIED_PROGRAMS'
    END AS program_profile
FROM ranked_programs r
JOIN core.caa_source s
    ON s.source_id = r.source_id
JOIN core.vw_source_program_diversity d
    ON d.source_id = r.source_id
WHERE r.program_rank = 1;