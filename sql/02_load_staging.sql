TRUNCATE TABLE staging.caa_pipeline_raw;

COPY staging.caa_pipeline_raw (
    sort_order,
    sort_date,
    source_id,
    registry_id,
    air_name,
    pipeline_flag,
    official_flag,
    eval_flag,
    eval_sort_order,
    eval_activity_id,
    eval_type_desc,
    eval_lead_agency,
    eval_date,
    viol_flag,
    viol_sort_order,
    found_violation,
    viol_activity_id,
    viol_type,
    viol_type_sort,
    viol_lead_agency,
    viol_programs,
    viol_pollutant_codes,
    viol_pollutant_descs,
    viol_start_date,
    viol_end_date_date,
    viol_end_date,
    ea_flag,
    ea_sort_order,
    ea_activity_id,
    ea_fea_activity_id,
    ea_type,
    ea_date,
    fea_issue_date_flag,
    ea_penalty_amt,
    ea_comp_action_cost
)
FROM 'D:/environmental-compliance-followup-analytics/data/raw/echo/PIPELINE_CAA_00_COMPLETE.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ',',
    QUOTE '"',
    ENCODING 'UTF8'
);