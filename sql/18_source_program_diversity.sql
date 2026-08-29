DROP VIEW IF EXISTS core.vw_source_program_diversity;

CREATE VIEW core.vw_source_program_diversity AS
SELECT
    vp_source.source_id,
    s.registry_id,
    s.air_name,
    COUNT(DISTINCT vp_source.program_code) AS distinct_program_count,
    COUNT(DISTINCT vp_source.violation_id) AS violations_with_program,
    MIN(v.violation_start_date) AS first_program_violation_date,
    MAX(v.violation_start_date) AS latest_program_violation_date
FROM (
    SELECT DISTINCT
        vp.violation_id,
        vp.program_code,
        v.source_id
    FROM core.violation_program vp
    JOIN core.violation v
        ON v.violation_id = vp.violation_id
    WHERE v.generated_id = FALSE
      AND v.violation_start_date IS NOT NULL
) AS vp_source
JOIN core.violation v
    ON v.violation_id = vp_source.violation_id
JOIN core.caa_source s
    ON s.source_id = vp_source.source_id
GROUP BY
    vp_source.source_id,
    s.registry_id,
    s.air_name;