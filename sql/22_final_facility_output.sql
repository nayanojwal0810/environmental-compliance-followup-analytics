DROP VIEW IF EXISTS core.vw_final_facility_output;

CREATE VIEW core.vw_final_facility_output AS
SELECT
    p.source_id,
    p.registry_id,
    p.air_name,

    p.analysis_as_of_date,

    p.priority_tier,
    p.strong_signal_count,
    p.has_long_term_persistence,
    p.has_post_enforcement_recurrence,

    p.real_violation_count,
    p.violation_date_count,
    p.violation_span_days,
    p.first_violation_date,
    p.latest_violation_date,
    p.days_since_latest_violation,

    p.dated_enforcement_count,
    p.enforcement_events_with_later_violation,
    p.enforcement_events_without_later_violation,
    p.later_violation_rate_pct,
    p.first_enforcement_date,
    p.latest_enforcement_date,
    p.latest_post_enforcement_violation_date,
    p.median_days_to_next_violation,

    c.distinct_program_count,
    pc.program_profile,
    pc.dominant_program_code,
    pc.dominant_program_violation_count,
    pc.total_program_assignments,
    pc.dominant_program_share_pct,

    b.meets_p90_violation_volume,
    b.meets_p90_violation_date_count,
    b.meets_p90_enforcement_volume

FROM core.vw_facility_priority_profile p
LEFT JOIN core.vw_source_program_diversity c
    ON c.source_id = p.source_id
LEFT JOIN core.vw_source_program_concentration pc
    ON pc.source_id = p.source_id
LEFT JOIN core.vw_facility_benchmarking b
    ON b.source_id = p.source_id;