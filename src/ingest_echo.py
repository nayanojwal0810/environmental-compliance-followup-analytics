import csv
import hashlib
from datetime import datetime, timezone
from pathlib import Path

import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_FILE = PROJECT_ROOT / "data" / "raw" / "echo" / "PIPELINE_CAA_00_COMPLETE.csv"
OUTPUT_DIR = PROJECT_ROOT / "outputs" / "tables"
MANIFEST_FILE = PROJECT_ROOT / "data" / "extraction_manifest.csv"
INGESTION_SUMMARY_FILE = OUTPUT_DIR / "ingestion_summary.csv"
COLUMN_PROFILE_FILE = OUTPUT_DIR / "column_profile.csv"

REQUIRED_COLUMNS = [
    "SORT_ORDER",
    "SORT_DATE",
    "SOURCE_ID",
    "REGISTRY_ID",
    "AIR_NAME",
    "PIPELINE_FLAG",
    "OFFICIAL_FLAG",
    "EVAL_FLAG",
    "EVAL_SORT_ORDER",
    "EVAL_ACTIVITY_ID",
    "EVAL_TYPE_DESC",
    "EVAL_LEAD_AGENCY",
    "EVAL_DATE",
    "VIOL_FLAG",
    "VIOL_SORT_ORDER",
    "FOUND_VIOLATION",
    "VIOL_ACTIVITY_ID",
    "VIOL_TYPE",
    "VIOL_TYPE_SORT",
    "VIOL_LEAD_AGENCY",
    "VIOL_PROGRAMS",
    "VIOL_POLLUTANT_CODES",
    "VIOL_POLLUTANT_DESCS",
    "VIOL_START_DATE",
    "VIOL_END_DATE_DATE",
    "VIOL_END_DATE",
    "EA_FLAG",
    "EA_SORT_ORDER",
    "EA_ACTIVITY_ID",
    "EA_FEA_ACTIVITY_ID",
    "EA_TYPE",
    "EA_DATE",
    "FEA_ISSUE_DATE_FLAG",
    "EA_PENALTY_AMT",
    "EA_COMP_ACTION_COST"
]

IDENTIFIER_COLUMNS = [
    "SOURCE_ID",
    "REGISTRY_ID",
    "EVAL_ACTIVITY_ID",
    "VIOL_ACTIVITY_ID",
    "EA_ACTIVITY_ID",
    "EA_FEA_ACTIVITY_ID"
]

DATE_COLUMNS = [
    "SORT_DATE",
    "EVAL_DATE",
    "VIOL_START_DATE",
    "VIOL_END_DATE_DATE",
    "VIOL_END_DATE",
    "EA_DATE"
]

NUMERIC_COLUMNS = [
    "SORT_ORDER",
    "EVAL_SORT_ORDER",
    "VIOL_SORT_ORDER",
    "VIOL_TYPE_SORT",
    "EA_SORT_ORDER",
    "EA_PENALTY_AMT",
    "EA_COMP_ACTION_COST"
]

PLACEHOLDER_VALUES = {
    "-9999",
    "",
    "nan",
    "None"
}

def calculate_sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as file:
        for chunk in iter(
            lambda: file.read(1024 * 1024),
            b""
        ):
            digest.update(chunk)
    return digest.hexdigest()

def load_source():
    return pd.read_csv(
        RAW_FILE,
        low_memory=False,
        dtype={
            column: "string"
            for column in IDENTIFIER_COLUMNS
        }
    )

def validate_columns(df):
    missing_columns = [
        column
        for column in REQUIRED_COLUMNS
        if column not in df.columns
    ]
    unexpected_columns = [
        column
        for column in df.columns
        if column not in REQUIRED_COLUMNS
    ]
    if missing_columns:
        raise ValueError(
            f"Missing required columns: {missing_columns}"
        )
    if unexpected_columns:
        print(
            f"Unexpected columns: {unexpected_columns}"
        )

def standardize_identifiers(df):
    for column in IDENTIFIER_COLUMNS:
        df[column] = (
            df[column]
            .astype("string")
            .str.strip()
        )
        df[column] = df[column].replace(
            list(PLACEHOLDER_VALUES),
            pd.NA
        )
    return df

def standardize_dates(df):
    for column in DATE_COLUMNS:
        df[column] = pd.to_datetime(
            df[column],
            errors="coerce",
            format="%m/%d/%Y"
        )
    return df

def standardize_numeric_columns(df):
    for column in NUMERIC_COLUMNS:
        df[column] = pd.to_numeric(
            df[column],
            errors="coerce"
        )
    return df

def build_column_profile(df):
    return pd.DataFrame({
        "column_name": df.columns,
        "data_type": [
            str(df[column].dtype)
            for column in df.columns
        ],
        "row_count": len(df),
        "null_count": [
            int(df[column].isna().sum())
            for column in df.columns
        ],
        "null_rate": [
            float(df[column].isna().mean())
            for column in df.columns
        ],
        "unique_count": [
            int(df[column].nunique(dropna=True))
            for column in df.columns
        ]
    })

def is_valid_identifier(series):
    return series.notna()

def count_generated_violation_ids(series):
    valid_ids = series[is_valid_identifier(series)]
    generated_mask = valid_ids.str.startswith(
        ("9906", "9913"),
        na=False
    )
    return int(generated_mask.sum())

def count_real_violation_ids(series):
    valid_ids = series[is_valid_identifier(series)]
    generated_mask = valid_ids.str.startswith(
        ("9906", "9913"),
        na=False
    )
    return int((~generated_mask).sum())

def build_ingestion_summary(df, source_hash):
    valid_violation_ids = df.loc[
        is_valid_identifier(
            df["VIOL_ACTIVITY_ID"]
        ),
        "VIOL_ACTIVITY_ID"
    ]
    valid_enforcement_ids = df.loc[
        is_valid_identifier(
            df["EA_ACTIVITY_ID"]
        ),
        "EA_ACTIVITY_ID"
    ]
    valid_evaluation_ids = df.loc[
        is_valid_identifier(
            df["EVAL_ACTIVITY_ID"]
        ),
        "EVAL_ACTIVITY_ID"
    ]
    summary = {
        "source_file": str(
            RAW_FILE.relative_to(
                PROJECT_ROOT
            )
        ).replace(
            "\\",
            "/"
        ),
        "ingestion_timestamp": datetime.now(
            timezone.utc
        ).isoformat(),
        "row_count": len(df),
        "column_count": len(df.columns),
        "source_file_size_bytes": RAW_FILE.stat().st_size,
        "source_sha256": source_hash,
        "duplicate_full_rows": int(
            df.duplicated().sum()
        ),
        "unique_facilities": int(
            df["REGISTRY_ID"].nunique(
                dropna=True
            )
        ),
        "valid_evaluation_rows": int(
            is_valid_identifier(
                df["EVAL_ACTIVITY_ID"]
            ).sum()
        ),
        "valid_violation_rows": int(
            is_valid_identifier(
                df["VIOL_ACTIVITY_ID"]
            ).sum()
        ),
        "valid_enforcement_rows": int(
            is_valid_identifier(
                df["EA_ACTIVITY_ID"]
            ).sum()
        ),
        "rows_with_evaluation_date": int(
            df["EVAL_DATE"].notna().sum()
        ),
        "rows_with_violation_date": int(
            df["VIOL_START_DATE"].notna().sum()
        ),
        "rows_with_enforcement_date": int(
            df["EA_DATE"].notna().sum()
        ),
        "rows_with_penalty": int(
            df["EA_PENALTY_AMT"].notna().sum()
        ),
        "unique_evaluation_ids": int(
            valid_evaluation_ids.nunique()
        ),
        "unique_violation_ids": int(
            valid_violation_ids.nunique()
        ),
        "unique_enforcement_ids": int(
            valid_enforcement_ids.nunique()
        ),
        "real_violation_id_rows": count_real_violation_ids(
            df["VIOL_ACTIVITY_ID"]
        ),
        "generated_violation_id_rows": count_generated_violation_ids(
            df["VIOL_ACTIVITY_ID"]
        )
    }
    return pd.DataFrame([summary])

def write_manifest_row(source_hash, row_count):
    file_exists = (
        MANIFEST_FILE.exists()
        and MANIFEST_FILE.stat().st_size > 0
    )
    with MANIFEST_FILE.open(
        "a",
        newline="",
        encoding="utf-8"
    ) as file:
        writer = csv.writer(file)
        if not file_exists:
            writer.writerow([
                "source_name",
                "source_file",
                "ingestion_timestamp",
                "row_count",
                "file_size_bytes",
                "sha256",
                "notes"
            ])
        writer.writerow([
            "EPA ECHO CAA Pipeline",
            str(
                RAW_FILE.relative_to(
                    PROJECT_ROOT
                )
            ).replace(
                "\\",
                "/"
            ),
            datetime.now(
                timezone.utc
            ).isoformat(),
            row_count,
            RAW_FILE.stat().st_size,
            source_hash,
            "Source CSV preserved unchanged; identifiers standardized as text"
        ])

def main():
    if not RAW_FILE.exists():
        raise FileNotFoundError(
            f"Source file not found: {RAW_FILE}"
        )
    OUTPUT_DIR.mkdir(
        parents=True,
        exist_ok=True
    )
    source_hash = calculate_sha256(
        RAW_FILE
    )
    df = load_source()
    validate_columns(df)
    original_row_count = len(df)
    df = standardize_identifiers(df)
    df = standardize_dates(df)
    df = standardize_numeric_columns(df)
    if len(df) != original_row_count:
        raise ValueError(
            "Row count changed during ingestion."
        )
    column_profile = build_column_profile(
        df
    )
    ingestion_summary = build_ingestion_summary(
        df,
        source_hash
    )
    column_profile.to_csv(
        COLUMN_PROFILE_FILE,
        index=False
    )
    ingestion_summary.to_csv(
        INGESTION_SUMMARY_FILE,
        index=False
    )
    write_manifest_row(
        source_hash,
        len(df)
    )
    print(
        f"Source rows: {len(df)}"
    )
    print(
        f"Source columns: {len(df.columns)}"
    )
    print(
        f"Source SHA-256: {source_hash}"
    )
    print(
        f"Duplicate full rows: {df.duplicated().sum()}"
    )
    print(
        f"Unique facilities: {df['REGISTRY_ID'].nunique(dropna=True)}"
    )
    print(
        f"Valid evaluation rows: {df['EVAL_ACTIVITY_ID'].notna().sum()}"
    )
    print(
        f"Valid violation rows: {df['VIOL_ACTIVITY_ID'].notna().sum()}"
    )
    print(
        f"Valid enforcement rows: {df['EA_ACTIVITY_ID'].notna().sum()}"
    )
    print(
        f"Rows with evaluation date: {df['EVAL_DATE'].notna().sum()}"
    )
    print(
        f"Rows with violation date: {df['VIOL_START_DATE'].notna().sum()}"
    )
    print(
        f"Rows with enforcement date: {df['EA_DATE'].notna().sum()}"
    )
    print(
        f"Rows with penalty: {df['EA_PENALTY_AMT'].notna().sum()}"
    )
    print(
        f"Real violation-ID rows: {count_real_violation_ids(df['VIOL_ACTIVITY_ID'])}"
    )
    print(
        f"Generated violation-ID rows: {count_generated_violation_ids(df['VIOL_ACTIVITY_ID'])}"
    )
    print(
        f"Column profile: {COLUMN_PROFILE_FILE}"
    )
    print(
        f"Ingestion summary: {INGESTION_SUMMARY_FILE}"
    )
    print(
        f"Manifest: {MANIFEST_FILE}"
    )

if __name__ == "__main__":
    main()