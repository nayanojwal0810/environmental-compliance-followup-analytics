INSERT INTO core.evaluation (
    evaluation_id,
    evaluation_type,
    lead_agency,
    evaluation_date
)
SELECT
    eval_activity_id,
    MIN(eval_type_desc),
    MIN(eval_lead_agency),
    MIN(eval_date)
FROM staging.caa_pipeline_raw
WHERE eval_activity_id IS NOT NULL
  AND eval_activity_id <> '-9999'
GROUP BY eval_activity_id;

SELECT
    COUNT(*) AS evaluation_rows
FROM core.evaluation;