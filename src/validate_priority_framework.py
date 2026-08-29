from pathlib import Path
import pandas as pd
from scipy.stats import kruskal, mannwhitneyu, chi2_contingency


DATA_PATH = Path("outputs/tables/final_facility_analytics.csv")
RESULTS_PATH = Path("outputs/tables/priority_validation_summary.csv")


def load_data(path: Path) -> pd.DataFrame:
    if not path.exists():
        raise FileNotFoundError(f"Input file not found: {path}")

    df = pd.read_csv(path)

    required_columns = {
        "source_id",
        "priority_tier",
        "real_violation_count",
        "violation_date_count",
        "dated_enforcement_count",
        "later_violation_rate_pct",
        "program_profile",
    }

    missing = required_columns.difference(df.columns)

    if missing:
        raise ValueError(
            f"Missing required columns: {sorted(missing)}"
        )

    return df


def validate_basic_integrity(df: pd.DataFrame) -> None:
    if len(df) != 18840:
        raise ValueError(
            f"Unexpected row count: {len(df)}"
        )

    if df["source_id"].nunique() != len(df):
        raise ValueError("Duplicate SOURCE_ID values detected.")

    expected_tiers = {
        "PRIORITY_1",
        "PRIORITY_2",
        "PRIORITY_3",
        "PRIORITY_4",
    }

    actual_tiers = set(df["priority_tier"].dropna().unique())

    if actual_tiers != expected_tiers:
        raise ValueError(
            f"Unexpected priority tiers: {sorted(actual_tiers)}"
        )


def kruskal_test(
    df: pd.DataFrame,
    metric: str,
) -> tuple[float, float, float]:
    groups = [
        group[metric].dropna()
        for _, group in df.groupby(
            "priority_tier",
            sort=True,
        )
    ]

    h_stat, p_value = kruskal(*groups)

    n = len(df)
    k = len(groups)

    epsilon_squared = (
        h_stat - k + 1
    ) / (n - k)

    return h_stat, p_value, epsilon_squared


def adjacent_mann_whitney(
    df: pd.DataFrame,
    metric: str,
) -> list[dict]:
    pairs = [
        ("PRIORITY_1", "PRIORITY_2"),
        ("PRIORITY_2", "PRIORITY_3"),
        ("PRIORITY_3", "PRIORITY_4"),
    ]

    results = []

    for tier_a, tier_b in pairs:
        group_a = df.loc[
            df["priority_tier"] == tier_a,
            metric,
        ].dropna()

        group_b = df.loc[
            df["priority_tier"] == tier_b,
            metric,
        ].dropna()

        result = mannwhitneyu(
            group_a,
            group_b,
            alternative="two-sided",
        )

        results.append(
            {
                "metric": metric,
                "tier_a": tier_a,
                "tier_b": tier_b,
                "n_a": len(group_a),
                "n_b": len(group_b),
                "u_statistic": result.statistic,
                "p_value": result.pvalue,
                "median_a": group_a.median(),
                "median_b": group_b.median(),
            }
        )

    return results


def program_priority_test(
    df: pd.DataFrame,
) -> tuple[float, float, int, float]:
    table = pd.crosstab(
        df["priority_tier"],
        df["program_profile"],
    )

    chi2, p_value, dof, _ = chi2_contingency(table)

    n = table.to_numpy().sum()
    rows, columns = table.shape

    cramers_v = (
        chi2
        / (n * min(rows - 1, columns - 1))
    ) ** 0.5

    return chi2, p_value, dof, cramers_v


def main() -> None:
    df = load_data(DATA_PATH)

    validate_basic_integrity(df)

    print("=== BASIC VALIDATION ===")
    print("Rows:", len(df))
    print("Unique sources:", df["source_id"].nunique())
    print("Duplicate sources:", df["source_id"].duplicated().sum())
    print()

    print("=== PRIORITY DISTRIBUTION ===")
    print(
        df["priority_tier"]
        .value_counts()
        .sort_index()
        .to_string()
    )
    print()

    validation_rows = []

    print("=== KRUSKAL-WALLIS TESTS ===")

    metrics = [
        "real_violation_count",
        "violation_date_count",
        "dated_enforcement_count",
    ]

    for metric in metrics:
        h_stat, p_value, epsilon_squared = kruskal_test(
            df,
            metric,
        )

        print(
            metric,
            "| H:",
            round(h_stat, 4),
            "| p-value:",
            p_value,
            "| epsilon-squared:",
            round(epsilon_squared, 4),
        )

        validation_rows.append(
            {
                "test": "kruskal_wallis",
                "metric": metric,
                "h_statistic": h_stat,
                "p_value": p_value,
                "effect_size": epsilon_squared,
            }
        )

    print()

    print("=== ADJACENT-TIER TESTS ===")

    for result in adjacent_mann_whitney(
        df,
        "violation_date_count",
    ):
        print(
            result["tier_a"],
            "vs",
            result["tier_b"],
            "| p-value:",
            result["p_value"],
            "| median:",
            result["median_a"],
            "vs",
            result["median_b"],
        )

        validation_rows.append(
            {
                "test": "mann_whitney_adjacent",
                "metric": result["metric"],
                "tier_a": result["tier_a"],
                "tier_b": result["tier_b"],
                "p_value": result["p_value"],
                "effect_size": None,
            }
        )

    print()

    print("=== PROGRAM PROFILE TEST ===")

    chi2, p_value, dof, cramers_v = program_priority_test(
        df
    )

    print("Chi-square:", round(chi2, 4))
    print("Degrees of freedom:", dof)
    print("p-value:", p_value)
    print("Cramer's V:", round(cramers_v, 4))

    validation_rows.append(
        {
            "test": "chi_square",
            "metric": "program_profile",
            "h_statistic": chi2,
            "p_value": p_value,
            "effect_size": cramers_v,
        }
    )

    RESULTS_PATH.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    pd.DataFrame(validation_rows).to_csv(
        RESULTS_PATH,
        index=False,
    )

    print()
    print("Validation summary:", RESULTS_PATH)


if __name__ == "__main__":
    main()