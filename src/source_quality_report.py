import pandas as pd
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_FILE = PROJECT_ROOT / "data" / "raw" / "echo" / "PIPELINE_CAA_00_COMPLETE.csv"
OUTPUT_DIR = PROJECT_ROOT / "outputs" / "tables"
OUTPUT_FILE = OUTPUT_DIR / "source_quality_summary.csv"

def main():
    if not RAW_FILE.exists():
        raise FileNotFoundError(
            f"Source file not found: {RAW_FILE}"
        )
    OUTPUT_DIR.mkdir(
        parents=True,
        exist_ok=True
    )
    df = pd.read_csv(
        RAW_FILE,
        low_memory=False,
        dtype={
            "SOURCE_ID": "string",
            "REGISTRY_ID": "string",
            "EVAL_ACTIVITY_ID": "string",
            "VIOL_ACTIVITY_ID": "string",
            "EA_ACTIVITY_ID": "string",
            "EA_FEA_ACTIVITY_ID": "string"
        }
    )

    quality = {
        "total_rows": len(df),
        "total_columns": len(df.columns),
        "unique_facilities": df["REGISTRY_ID"].nunique(
            dropna=True
        ),
        "pipeline_flag_y": int(
            (df["PIPELINE_FLAG"] == "Y").sum()
        ),
        "pipeline_flag_n": int(
            (df["PIPELINE_FLAG"] == "N").sum()
        ),
        "official_flag_y": int(
            (df["OFFICIAL_FLAG"] == "Y").sum()
        ),
        "official_flag_n": int(
            (df["OFFICIAL_FLAG"] == "N").sum()
        ),
        "evaluation_flag_y": int(
            (df["EVAL_FLAG"] == "Y").sum()
        ),
        "evaluation_flag_n": int(
            (df["EVAL_FLAG"] == "N").sum()
        ),
        "violation_flag_y": int(
            (df["VIOL_FLAG"] == "Y").sum()
        ),
        "enforcement_flag_y": int(
            (df["EA_FLAG"] == "Y").sum()
        ),
        "real_violation_id_rows": int(
            df["VIOL_ACTIVITY_ID"]
            .notna()
            .groupby(
                df["VIOL_ACTIVITY_ID"]
                .str.startswith(
                    ("9906", "9913"),
                    na=False
                )
            )
            .sum()
            .get(False, 0)
        ),
        "generated_violation_id_rows": int(
            df["VIOL_ACTIVITY_ID"]
            .str.startswith(
                ("9906", "9913"),
                na=False
            )
            .sum()
        ),
        "missing_evaluation_date": int(
            df["EVAL_DATE"].isna().sum()
        ),
        "missing_violation_date": int(
            df["VIOL_START_DATE"].isna().sum()
        ),
        "missing_enforcement_date": int(
            df["EA_DATE"].isna().sum()
        ),
        "missing_penalty": int(
            df["EA_PENALTY_AMT"].isna().sum()
        ),
        "duplicate_full_rows": int(
            df.duplicated().sum()
        ),
        "unique_violation_ids": int(
            df.loc[
                df["VIOL_ACTIVITY_ID"].notna()
                & df["VIOL_ACTIVITY_ID"].ne("-9999"),
                "VIOL_ACTIVITY_ID"
            ].nunique()
        ),
        "unique_enforcement_ids": int(
            df.loc[
                df["EA_ACTIVITY_ID"].notna()
                & df["EA_ACTIVITY_ID"].ne("-9999"),
                "EA_ACTIVITY_ID"
            ].nunique()
        )
    }

    pd.DataFrame(
        [quality]
    ).to_csv(
        OUTPUT_FILE,
        index=False
    )

    print(
        f"Quality report: {OUTPUT_FILE}"
    )
    print(
        f"Rows: {quality['total_rows']}"
    )
    print(
        f"Columns: {quality['total_columns']}"
    )
    print(
        f"Unique facilities: {quality['unique_facilities']}"
    )
    print(
        f"Duplicate full rows: {quality['duplicate_full_rows']}"
    )
    print(
        f"Real violation-ID rows: {quality['real_violation_id_rows']}"
    )
    print(
        f"Generated violation-ID rows: {quality['generated_violation_id_rows']}"
    )
    print(
        f"Missing enforcement dates: {quality['missing_enforcement_date']}"
    )
    print(
        f"Missing penalties: {quality['missing_penalty']}"
    )

if __name__ == "__main__":
    main()