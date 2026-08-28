DROP VIEW IF EXISTS core.vw_facility_priority_profile;

CREATE VIEW core.vw_facility_priority_profile AS
WITH parameters AS (
    SELECT
        parameter_date AS analysis_as_of_date
    FROM core.analysis_parameters
    WHERE parameter_name = 'analysis_as_of_date'
),
profile AS (
    SELECT
        p.source_id,
        p.registry_id,
        p.air_name,
        p.real_violation_count,
        p.violation_date_count,
        p.first_violation_date,
        p.latest_violation_date,
        p.violation_span_days,
        p.has_recurrence,
        p.has_long_term_persistence,
        COALESCE(
            f.dated_enforcement_count,
            0
        ) AS dated_enforcement_count,
        COALESCE(
            f.enforcement_events_with_later_violation,
            0
        ) AS enforcement_events_with_later_violation,
        COALESCE(
            f.enforcement_events_without_later_violation,
            0
        ) AS enforcement_events_without_later_violation,
        COALESCE(
            f.later_violation_rate_pct,
            0
        ) AS later_violation_rate_pct,
        f.median_days_to_next_violation,
        f.p75_days_to_next_violation,
        f.first_enforcement_date,
        f.latest_enforcement_date,
        f.latest_post_enforcement_violation_date,
        CASE
            WHEN COALESCE(
                f.enforcement_events_with_later_violation,
                0
            ) > 0
            THEN TRUE
            ELSE FALSE
        END AS has_post_enforcement_recurrence,
        parameters.analysis_as_of_date,
        CASE
            WHEN p.latest_violation_date <= parameters.analysis_as_of_date
            THEN parameters.analysis_as_of_date
                 - p.latest_violation_date
            ELSE NULL
        END AS days_since_latest_violation
    FROM core.vw_persistence_metrics p
    CROSS JOIN parameters
    LEFT JOIN core.vw_facility_followup_profile f
        ON f.source_id = p.source_id
)
SELECT
    profile.*,
    (
        CASE
            WHEN has_long_term_persistence
            THEN 1
            ELSE 0
        END
        +
        CASE
            WHEN has_post_enforcement_recurrence
            THEN 1
            ELSE 0
        END
        +
        CASE
            WHEN latest_violation_date <= analysis_as_of_date
             AND latest_violation_date
                 >= analysis_as_of_date - INTERVAL '1 year'
            THEN 1
            ELSE 0
        END
    ) AS strong_signal_count,
    CASE
        WHEN has_long_term_persistence
         AND has_post_enforcement_recurrence
         AND latest_violation_date <= analysis_as_of_date
         AND latest_violation_date
             >= analysis_as_of_date - INTERVAL '1 year'
        THEN 'PRIORITY_1'
        WHEN (
            CASE
                WHEN has_long_term_persistence
                THEN 1
                ELSE 0
            END
            +
            CASE
                WHEN has_post_enforcement_recurrence
                THEN 1
                ELSE 0
            END
            +
            CASE
                WHEN latest_violation_date <= analysis_as_of_date
                 AND latest_violation_date
                     >= analysis_as_of_date - INTERVAL '1 year'
                THEN 1
                ELSE 0
            END
        ) = 2
        THEN 'PRIORITY_2'
        WHEN (
            CASE
                WHEN has_long_term_persistence
                THEN 1
                ELSE 0
            END
            +
            CASE
                WHEN has_post_enforcement_recurrence
                THEN 1
                ELSE 0
            END
            +
            CASE
                WHEN latest_violation_date <= analysis_as_of_date
                 AND latest_violation_date
                     >= analysis_as_of_date - INTERVAL '1 year'
                THEN 1
                ELSE 0
            END
        ) = 1
        THEN 'PRIORITY_3'
        ELSE 'PRIORITY_4'
    END AS priority_tier
FROM profile;