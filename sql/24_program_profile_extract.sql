COPY (
    SELECT
        program_code,
        violation_count,
        source_count,
        violation_date_count,
        share_of_program_assignments_pct
    FROM core.vw_program_profile
    ORDER BY violation_count DESC
) TO 'D:/environmental-compliance-followup-analytics/outputs/tables/program_profile_dashboard.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    ENCODING 'UTF8'
);