DROP VIEW IF EXISTS core.vw_facility_followup_profile;

CREATE VIEW core.vw_facility_followup_profile AS
SELECT
    p.source_id,
    s.air_name,
    COUNT(*) AS dated_enforcement_count,
    COUNT(*) FILTER (
        WHERE p.has_later_violation = TRUE
    ) AS enforcement_events_with_later_violation,
    COUNT(*) FILTER (
        WHERE p.has_later_violation = FALSE
    ) AS enforcement_events_without_later_violation,
    ROUND(
        100.0
        * COUNT(*) FILTER (
            WHERE p.has_later_violation = TRUE
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS later_violation_rate_pct,
    PERCENTILE_CONT(0.50) WITHIN GROUP (
        ORDER BY p.days_to_next_violation
    ) FILTER (
        WHERE p.has_later_violation = TRUE
    ) AS median_days_to_next_violation,
    PERCENTILE_CONT(0.75) WITHIN GROUP (
        ORDER BY p.days_to_next_violation
    ) FILTER (
        WHERE p.has_later_violation = TRUE
    ) AS p75_days_to_next_violation,
    MIN(p.enforcement_date) AS first_enforcement_date,
    MAX(p.enforcement_date) AS latest_enforcement_date,
    MAX(p.next_violation_date) AS latest_post_enforcement_violation_date
FROM core.vw_post_enforcement_recurrence p
JOIN core.caa_source s
    ON s.source_id = p.source_id
GROUP BY
    p.source_id,
    s.air_name;