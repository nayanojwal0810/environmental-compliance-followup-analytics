DROP VIEW IF EXISTS core.vw_priority_program_diagnostic;

CREATE VIEW core.vw_priority_program_diagnostic AS
SELECT
    p.priority_tier,
    c.program_profile,
    c.dominant_program_code,
    COUNT(*) AS source_count,
    SUM(p.real_violation_count) AS real_violation_count,
    SUM(p.violation_date_count) AS violation_date_count,
    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY p.priority_tier
        ),
        2
    ) AS pct_within_priority
FROM core.vw_facility_priority_profile p
JOIN core.vw_source_program_concentration c
    ON c.source_id = p.source_id
GROUP BY
    p.priority_tier,
    c.program_profile,
    c.dominant_program_code;