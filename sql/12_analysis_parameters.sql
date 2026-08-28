CREATE TABLE IF NOT EXISTS core.analysis_parameters (
    parameter_name TEXT PRIMARY KEY,
    parameter_date DATE NOT NULL,
    description TEXT NOT NULL
);

INSERT INTO core.analysis_parameters (
    parameter_name,
    parameter_date,
    description
)
VALUES (
    'analysis_as_of_date',
    DATE '2026-08-28',
    'Fixed as-of date for reproducible current-state analysis'
)
ON CONFLICT (parameter_name)
DO UPDATE SET
    parameter_date = EXCLUDED.parameter_date,
    description = EXCLUDED.description;

SELECT *
FROM core.analysis_parameters;