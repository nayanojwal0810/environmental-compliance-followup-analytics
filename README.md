# Environmental Compliance Follow-up Analytics

A SQL-first analytics project using EPA ECHO Clean Air Act data to identify CAA sources that may warrant closer historical follow-up.

**Tech:** PostgreSQL · Python · Pandas · SciPy · Power BI · Git/GitHub

## Business Problem

EPA ECHO compliance data contains repeated relationships across sources, violations, evaluations, and enforcement actions. Raw pipeline rows therefore cannot be treated as independent compliance events.

This project moves the analysis to the **CAA source level** and builds a transparent historical follow-up framework based on observable compliance signals.

## What Was Built

```text
EPA ECHO CAA Data
        ↓
Data Quality Checks
        ↓
PostgreSQL Analytical Model
        ↓
Persistence & Recurrence Analysis
        ↓
Post-Enforcement Follow-up
        ↓
Program Analysis
        ↓
Historical Priority Framework
        ↓
Statistical Validation
        ↓
Power BI Decision Dashboard
```

The final analytical dataset is maintained at **one row per `SOURCE_ID`**.

## Key Results

| Metric | Result |
|---|---:|
| Final CAA sources | **18,840** |
| Real violations | **44,988** |
| Long-term persistent sources | **6,371** |
| Priority 1 sources | **1,038** |
| Dated enforcement events | **38,759** |
| Later-violation rate | **61.4%** |

### Priority Distribution

| Priority | Sources |
|---|---:|
| Priority 1 | 1,038 |
| Priority 2 | 3,873 |
| Priority 3 | 3,721 |
| Priority 4 | 10,208 |
| **Total** | **18,840** |

### Post-Enforcement Recurrence

Among **5,752 sources** with measurable post-enforcement recurrence:

- Median time to next observed violation: **335.5 days**
- P75: **769.25 days**
- P90: **1,441.4 days**

These are observed historical results and are not predictive estimates.

## Analytical Approach

### Source-Level Modeling

The raw ECHO pipeline is loaded into PostgreSQL and modeled around CAA sources, evaluations, violations, enforcement actions, and their relationships.

`SOURCE_ID` is the primary source-level key. Distinct entity identifiers are used for analytical counts rather than raw pipeline row counts.

### Persistence & Recurrence

- **Recurrent:** real violations recorded on at least two distinct dates.
- **Long-term persistent:** real violation activity spanning more than 365 days.
- **Violation date count:** distinct dates with real violations, retained separately from raw violation count.

### Enforcement Follow-up

For dated source-enforcement relationships, the analysis identifies the first later real violation for the same source and derives follow-up timing and later-violation measures.

A later observed violation is treated as an observed historical outcome, not proof that an enforcement action failed.

### Program Context

Multi-value violation program fields are normalized through a violation-program bridge to support program breadth, dominant program, and program concentration analysis.

Program context is supporting evidence, not a direct component of the priority formula.

## Historical Follow-up Priority Framework

Three core signals determine the priority tier:

1. **Long-term persistence**
2. **Post-enforcement recurrence**
3. **Recent violation activity within one year of 2026-08-28**

| Priority | Definition |
|---|---|
| **Priority 1** | All 3 signals |
| **Priority 2** | 2 signals |
| **Priority 3** | 1 signal |
| **Priority 4** | No signals |

The framework is designed to focus historical follow-up attention while keeping the underlying evidence visible.

## Statistical Validation

The priority tiers were evaluated using non-parametric statistical methods because the main measures are discrete and strongly skewed.

| Metric | H statistic | Epsilon-squared |
|---|---:|---:|
| Real violation count | 12,324.839 | 0.6542 |
| Violation date count | 12,856.672 | 0.6824 |
| Dated enforcement count | 6,676.649 | 0.3543 |

Adjacent tiers were also tested using Mann-Whitney U tests with Bonferroni adjustment.

Program profile and priority tier:

- Chi-square = **2,668.0333**
- Degrees of freedom = **6**
- Cramer's V = **0.2661**

Detailed results: [`outputs/tables/priority_validation_report.md`](outputs/tables/priority_validation_report.md)

## Power BI Dashboard

The final Power BI report contains three pages:

### Executive Overview
Overall compliance KPIs, priority distribution, persistence and recency patterns, program profile, and key findings.

### Follow-up Prioritization
Source-level filters and an evidence table for reviewing higher-priority sources.

### Compliance Drivers
Program activity, violation recurrence, post-enforcement timing, and interpretation of the observed patterns.

**Power BI report:** [`FacilityAnalytics.pbix`](FacilityAnalytics.pbix)

## Dashboard Preview

Add the three final Power BI screenshots here:

- `outputs/images/page1_executive_overview.png`
- `outputs/images/page2_followup_prioritization.png`
- `outputs/images/page3_compliance_drivers.png`

## Data Quality

- Raw dataset: **66,728 rows, 35 columns**
- Unique raw `SOURCE_ID`s: **20,241**
- Duplicate full rows: **0**
- Missing dates and penalty values are preserved.
- Generated violation IDs are handled separately.
- Timing metrics require valid dates.
- Three violation records after the analysis as-of date are retained but excluded from recent-activity classification.

See [`docs/data_quality.md`](docs/data_quality.md).

## Limitations

This is a **historical follow-up prioritization framework**.

It is not:

- an official EPA regulatory risk score;
- a prediction of future violations; or
- a causal measure of enforcement effectiveness.

Results depend on ECHO coverage, reporting practices, linkage quality, available dates, and the fixed analysis date.

See [`docs/methodology.md`](docs/methodology.md).

## Repository Structure

```text
environmental-compliance-followup-analytics/
├── README.md
├── .gitignore
├── requirements.txt
├── FacilityAnalytics.pbix
├── data/
├── docs/
├── sql/
├── src/
└── outputs/
```

## Reproducibility

1. Obtain the EPA ECHO Clean Air Act Pipeline extract.
2. Run the data-quality and ingestion workflow.
3. Execute the numbered PostgreSQL scripts in sequence.
4. Run `src/validate_priority_framework.py`.
5. Generate the final source-level analytical extract.
6. Open `FacilityAnalytics.pbix` to review the dashboard.

## Documentation

- [`docs/data_quality.md`](docs/data_quality.md) — data-quality findings and handling decisions
- [`docs/metric_definitions.md`](docs/metric_definitions.md) — metric definitions and classification rules
- [`docs/methodology.md`](docs/methodology.md) — analytical methodology and priority framework
- [`docs/dashboard_design.md`](docs/dashboard_design.md) — dashboard structure and design decisions
- [`outputs/tables/priority_validation_report.md`](outputs/tables/priority_validation_report.md) — statistical validation

## Interpretation

> **Use observable historical evidence to focus follow-up review, make the reasoning behind each priority visible, and avoid claims that the available data cannot support.**
