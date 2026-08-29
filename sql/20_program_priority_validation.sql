COPY (
    SELECT
        p.source_id,
        p.priority_tier,
        c.program_profile
    FROM core.vw_facility_priority_profile p
    JOIN core.vw_source_program_concentration c
        ON c.source_id = p.source_id
    ORDER BY
        p.source_id
) TO 'D:/environmental-compliance-followup-analytics/outputs/tables/program_priority_validation.csv'
WITH (
    FORMAT csv,
    HEADER true
);