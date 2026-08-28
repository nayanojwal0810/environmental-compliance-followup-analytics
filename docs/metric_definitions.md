# Metric Definitions

## Core Metrics

**CAA Source**
A unique Clean Air Act `SOURCE_ID`.

**Violation**
A unique `VIOL_ACTIVITY_ID`. Generated IDs are retained and flagged separately.

**Enforcement Action**
A unique `EA_ACTIVITY_ID`.

**Evaluation**
A unique `EVAL_ACTIVITY_ID`.

**Real Violation**
A violation with a non-generated activity ID.

**Violation Count**
Number of distinct violation IDs linked to a CAA source.

**Violation Date Count**
Number of distinct dates on which real violations were recorded for the source.

**First Violation Date**
Earliest valid violation start date for the source.

**Latest Violation Date**
Latest valid violation start date for the source.

## Persistence Metrics

**Recurrence**
A source with real violations recorded on at least two distinct dates.

**Long-Term Persistence**
A source with real violations on at least two distinct dates spanning more than 365 days.

**Recurrence Intensity**
Number of distinct violation dates for the source.

## As-of Date

**Analysis As-of Date**
The fixed reference date for current-state metrics is 2026-08-28.

Recency metrics are evaluated against this date rather than the database clock.

Violation records dated after 2026-08-28 are retained in the source data but do not qualify as recent as of the analysis date.

These records are not deleted because they remain part of the source dataset.

## Follow-up Metrics

**Enforcement Coverage**
Percentage of real violations linked to at least one enforcement action.

**Follow-up Timing Category**
Classification of a real violation based on its first linked enforcement date:

* No linked enforcement
* Linked enforcement date missing
* Linked before violation
* Same-day follow-up
* Later follow-up

**Days to First Follow-up**
Days between the violation start date and the first later enforcement date. Calculated only for later follow-up.

**Post-Enforcement Recurrence**
A dated enforcement event for a CAA source followed by a later real violation for the same source.

**Days to Next Violation**
Days between a dated enforcement event and the first later real violation for the same CAA source.

**Later Violation Rate**
Percentage of dated source-enforcement events followed by a later real violation.

## Priority Framework

The facility follow-up profile uses four evidence dimensions:

1. Long-term persistence
2. Post-enforcement recurrence
3. Recurrence intensity
4. Recency

These signals support analytical prioritization only. They are not an official EPA risk score and do not establish causal enforcement effectiveness.

## Data Rules

* Counts use distinct entity IDs, not raw pipeline rows.
* Generated violation IDs are retained but excluded from date-based longitudinal analysis when no valid violation date is available.
* Missing dates are excluded from timing calculations.
* Missing penalty values are not treated as zero.
* Enforcement actions linked to a violation are not assumed to have caused that violation or any later outcome.
* Source-level metrics use `SOURCE_ID` as the CAA source key.
