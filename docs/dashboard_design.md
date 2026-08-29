# Dashboard Design

## Purpose

The dashboard helps compliance teams identify CAA sources that may need closer follow-up and understand the evidence behind each priority.

The dashboard uses the fixed analysis date of **2026-08-28**.

## Page 1 - Executive Overview

**Question:**
What does the current compliance history look like?

### Primary KPIs

* Total CAA sources
* Real violations
* Long-term persistent sources
* Priority 1 sources

### Supporting KPIs

* Dated enforcement events
* Later-violation rate

### Visuals

**Priority Distribution**
Shows the number of sources in each priority tier.

**Persistence and Recency**
Shows how long-term persistence overlaps with recent violation activity.

**Program Profile by Priority**
Shows the share of single-program, multi-program, and diversified sources across priority tiers.

**Key Findings**
A small narrative area containing the most important observed findings and business implications.

## Page 2 - Follow-up Prioritization

**Question:**
Which sources should be reviewed first, and what evidence supports that priority?

### Filters

* Priority tier
* Program profile
* Dominant program
* Latest violation date
* Long-term persistence
* Post-enforcement recurrence

### Main Output

A searchable source-level table containing:

* Priority tier
* Source name
* `SOURCE_ID`
* Real violations
* Violation dates
* Violation span
* Dated enforcement events
* Later-violation rate
* Latest violation date
* Program profile
* Dominant program

The table should make the evidence behind each priority visible without requiring another page.

## Page 3 - Compliance Drivers

**Question:**
What patterns are associated with persistent and recurring compliance activity?

### Visuals

**Top 10 Observed Violation Assignments**
Top 10 program codes by observed violation-program assignments.

**Violation Recurrence**
Distribution of distinct violation dates per source.

**Time to Next Observed Violation After Enforcement**
Distribution of time to the next observed violation following a dated enforcement event.

**What the Patterns Suggest**
A concise interpretation panel summarizing the main observed patterns and important analytical limitations.

Program breadth is presented on Page 1 through the Program Profile by Follow-up Priority visual.

## Interaction Design

Cross-filtering should allow users to select a priority tier, program, or profile and see the affected sources and supporting metrics.

The prioritization table should remain the main action-oriented view.

## Design Rules

* Keep the layout clean and consistent across pages.
* Use a restrained color palette with color reserved for priority or status.
* Use clear number formatting and readable labels.
* Avoid decorative visuals that do not answer a business question.
* Prefer bars, columns, cards, and tables over unnecessary pie charts.
* Keep titles action-oriented and understandable without technical knowledge.
* Every visual should support a specific decision or question.

## Interpretation

Priority indicates the strength of observed historical follow-up signals.

It is not an official regulatory risk score and should not be presented as a prediction of future compliance outcomes.

## Dashboard Source

Primary dataset:

`outputs/tables/final_facility_analytics.csv`

The dataset is generated from the PostgreSQL analytical layer and contains one row per CAA `SOURCE_ID`.
