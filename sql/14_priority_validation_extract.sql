COPY (
    SELECT
        p.source_id,
        p.priority_tier,
        p.strong_signal_count,
        p.real_violation_count,
        p.violation_date_count,
        p.violation_span_days,
        p.dated_enforcement_count,
        p.enforcement_events_with_later_violation,
        p.later_violation_rate_pct,
        p.has_long_term_persistence,
        p.has_post_enforcement_recurrence,
        p.latest_violation_date,
        p.analysis_as_of_date
    FROM core.vw_facility_priority_profile p
    ORDER BY
        p.source_id
) TO 'D:/environmental-compliance-followup-analytics/outputs/tables/priority_validation.csv'
WITH (
    FORMAT csv,
    HEADER true
);