# Priority Framework Validation

## Purpose

The priority framework was tested to determine whether its four tiers show meaningful separation in observed compliance history.

The analysis uses the fixed as-of date of **2026-08-28**.

## Priority Distribution

| Priority     |    Sources |
| ------------ | ---------: |
| `PRIORITY_1` |      1,038 |
| `PRIORITY_2` |      3,873 |
| `PRIORITY_3` |      3,721 |
| `PRIORITY_4` |     10,208 |
| **Total**    | **18,840** |

## Overall Statistical Validation

Kruskal-Wallis tests were used because the underlying count measures are discrete and strongly skewed.

| Metric                  | H statistic | Epsilon-squared |
| ----------------------- | ----------: | --------------: |
| Real violation count    |  12,324.839 |          0.6542 |
| Violation date count    |  12,856.672 |          0.6824 |
| Dated enforcement count |   6,676.649 |          0.3543 |

All three tests were statistically significant.

The effect sizes indicate strong differences in the observed distributions across priority tiers.

## Adjacent-Tier Validation

Mann-Whitney U tests were used for adjacent priority tiers.

Bonferroni-adjusted significance threshold:

**α = 0.00833**

| Comparison                   | Median violation dates |
| ---------------------------- | ---------------------: |
| `PRIORITY_1` vs `PRIORITY_2` |                 4 vs 3 |
| `PRIORITY_2` vs `PRIORITY_3` |                 3 vs 2 |
| `PRIORITY_3` vs `PRIORITY_4` |                 2 vs 1 |

All adjacent comparisons remained statistically significant after adjustment.

## Program Profile Association

A chi-square test was used to evaluate the association between priority tier and program profile.

* Chi-square: 2,668.0333
* Degrees of freedom: 6
* Cramer's V: 0.2661

The result indicates a meaningful association between program breadth and priority tier.

## Interpretation

The results support strong historical separation between the priority groups across multiple observed compliance measures.

The validation supports the framework as a **historical follow-up prioritization method**.

It does not establish:

* predictive accuracy;
* future violation probability;
* causal enforcement effectiveness.
