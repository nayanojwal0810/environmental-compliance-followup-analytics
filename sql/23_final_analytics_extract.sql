COPY (
    SELECT *
    FROM core.vw_final_facility_output
    ORDER BY priority_tier, source_id
) TO 'D:/environmental-compliance-followup-analytics/outputs/tables/final_facility_analytics.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    ENCODING 'UTF8'
);