# Data Quality

## Source

The project uses the EPA ECHO Clean Air Act Pipeline dataset.

Source file:

`PIPELINE_CAA_00_COMPLETE.csv`

The file contains 66,728 rows and 35 columns.

## Key Counts

- 20,241 unique CAA `SOURCE_ID`s
- 19,655 unique `REGISTRY_ID`s
- 52,291 unique violation IDs
- 40,731 unique enforcement IDs
- 18,830 unique evaluation IDs
- 14,943 unique FEA IDs
- 0 duplicate full rows

## Identifier Handling

The pipeline contains repeated violation and enforcement IDs because one activity can be linked to multiple records.

Raw rows are therefore not treated as event counts.

`SOURCE_ID` is used as the CAA source-level key.

`REGISTRY_ID` is retained as the broader registry identifier.

Violation IDs beginning with `9906` or `9913` are flagged as generated IDs.

## Facility Names

The same `REGISTRY_ID` can have multiple `AIR_NAME` values.

This occurred for 249 registry IDs.

Testing showed that each `SOURCE_ID` maps to one `REGISTRY_ID` and one `AIR_NAME` in this dataset.

For CAA-level analysis, `SOURCE_ID` is therefore the primary source identifier.

## Missing Data

Important missing fields include:

- Evaluation dates
- Violation start dates
- Enforcement dates
- Penalty amounts

Missing values are preserved.

No dates or penalties are imputed.

## Future-Dated Records

Three violation records have start dates after the analysis as-of date of 2026-08-28.

These records are retained but are not treated as recent violations in current-state analysis.

## Analytical Rules

- Counts use distinct entity IDs rather than raw pipeline rows.
- Generated violation IDs are retained but excluded from date-based longitudinal analysis when no valid violation date is available.
- Timing metrics require valid dates.
- Enforcement relationships are treated as observed source linkages.
- The analysis does not interpret a later violation as proof that an enforcement action failed.