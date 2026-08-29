# Methodology

## Objective

The project analyzes Clean Air Act compliance history to identify CAA sources that may need closer follow-up.

The analysis focuses on three signals:

* long-term persistence;
* post-enforcement recurrence;
* recent violation activity.

The output is a historical follow-up prioritization framework, not an official regulatory risk score.

## Data and Analytical Grain

The source is the EPA ECHO Clean Air Act Pipeline dataset.

The PostgreSQL model separates:

* CAA sources;
* evaluations;
* violations;
* enforcement actions;
* relationship tables.

`SOURCE_ID` is the primary CAA source key. Raw pipeline rows are not treated as event counts because the same activity can appear across multiple relationships.

Entity counts therefore use distinct business identifiers.

## Data Quality Rules

The raw file is loaded into PostgreSQL staging before analytical modeling.

Key handling decisions:

* Generated violation IDs are retained but excluded from date-based longitudinal analysis when a valid violation date is unavailable.
* Missing dates and penalties are preserved; no values are imputed.
* Enforcement relationships are retained even when timing does not form a simple chronological sequence.
* Three violations are dated after the analysis reference date of **2026-08-28**. They remain in the dataset but do not qualify as recent violations.
* Many-to-many relationships are resolved through bridge tables to prevent double-counting.

## Persistence Analysis

Longitudinal analysis uses real violations with valid `VIOL_START_DATE`.

A source is **recurrent** when real violations occur on at least two distinct dates.

A source is **long-term persistent** when its real violation activity spans more than 365 days.

Violation-date count is used alongside violation count because multiple violations can occur on the same date.

## Enforcement Follow-up

Enforcement activity is analyzed at the **CAA source + enforcement action** level.

For each dated source-enforcement relationship, the analysis identifies the first later real violation for the same source.

Follow-up is classified as:

* no linked enforcement;
* linked enforcement date missing;
* linked before violation;
* same-day follow-up;
* later follow-up.

A later violation is treated as an observed historical outcome, not proof that an enforcement action failed.

## Program Context

`VIOL_PROGRAMS` can contain multiple program codes in one field.

The values are therefore normalized into individual program codes through a violation-program bridge.

This supports analysis of:

* program breadth;
* dominant program;
* program concentration;
* single-program, multi-program, and diversified sources.

Program context is used to explain the compliance pattern and is not included in the core priority formula.

## Priority Framework

The priority framework uses three core signals:

1. **Long-term persistence**
2. **Post-enforcement recurrence**
3. **Violation within one year of the analysis as-of date**

Using the fixed analysis date of **2026-08-28**:

| Priority     | Rule                          |
| ------------ | ----------------------------- |
| `PRIORITY_1` | All three signals are present |
| `PRIORITY_2` | Two signals are present       |
| `PRIORITY_3` | One signal is present         |
| `PRIORITY_4` | No signals are present        |

Supporting context includes recurrence intensity, program profile, dominant program, and P90 benchmark indicators.

## Validation

The final analytical dataset contains **18,840 CAA sources**, with one row per `SOURCE_ID` and no duplicate source rows.

The priority framework was validated using non-parametric statistical tests because the main metrics are discrete and strongly skewed.

Kruskal-Wallis results:

| Metric                  | H statistic | Epsilon-squared |
| ----------------------- | ----------: | --------------: |
| Real violation count    |  12,324.839 |          0.6542 |
| Violation date count    |  12,856.672 |          0.6824 |
| Dated enforcement count |   6,676.649 |          0.3543 |

All tests were statistically significant.

Adjacent tiers were compared using Mann-Whitney U tests with Bonferroni adjustment. All adjacent comparisons remained statistically significant at the adjusted threshold of = 0.00833.

Program profile and priority tier were also associated:

* Chi-square = 2,668.0333
* Degrees of freedom = 6
* Cramer's V = 0.2661

These results support strong historical separation between the priority groups.

## Interpretation Boundaries

This framework is designed for **historical follow-up prioritization**.

It is not:

* an official EPA risk score;
* a probability of future violation;
* a predictive model;
* a causal estimate of enforcement effectiveness.

The results depend on the available ECHO data, reporting practices, linkage structure, and the fixed analysis as-of date.
