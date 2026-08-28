CREATE SCHEMA IF NOT EXISTS core;

CREATE TABLE core.caa_source (
    source_id TEXT PRIMARY KEY,
    registry_id TEXT,
    air_name TEXT NOT NULL
);

CREATE TABLE core.evaluation (
    evaluation_id TEXT PRIMARY KEY,
    evaluation_type TEXT,
    lead_agency TEXT,
    evaluation_date DATE
);

CREATE TABLE core.evaluation_source (
    evaluation_id TEXT NOT NULL,
    source_id TEXT NOT NULL,
    PRIMARY KEY (
        evaluation_id,
        source_id
    ),
    CONSTRAINT fk_evaluation_source_evaluation
        FOREIGN KEY (evaluation_id)
        REFERENCES core.evaluation (evaluation_id),
    CONSTRAINT fk_evaluation_source_source
        FOREIGN KEY (source_id)
        REFERENCES core.caa_source (source_id)
);

CREATE TABLE core.violation (
    violation_id TEXT PRIMARY KEY,
    source_id TEXT NOT NULL,
    violation_type TEXT,
    lead_agency TEXT,
    violation_programs TEXT,
    pollutant_codes TEXT,
    pollutant_descriptions TEXT,
    violation_start_date DATE,
    violation_end_date_date DATE,
    violation_end_date TEXT,
    generated_id BOOLEAN NOT NULL,
    CONSTRAINT fk_violation_source
        FOREIGN KEY (source_id)
        REFERENCES core.caa_source (source_id)
);

CREATE TABLE core.enforcement (
    enforcement_id TEXT PRIMARY KEY,
    enforcement_fea_id TEXT,
    enforcement_type TEXT,
    enforcement_date DATE,
    penalty_amount NUMERIC(18,2),
    compliance_action_cost NUMERIC(18,2)
);

CREATE TABLE core.evaluation_violation (
    evaluation_id TEXT NOT NULL,
    violation_id TEXT NOT NULL,
    PRIMARY KEY (
        evaluation_id,
        violation_id
    ),
    CONSTRAINT fk_evaluation_violation_evaluation
        FOREIGN KEY (evaluation_id)
        REFERENCES core.evaluation (evaluation_id),
    CONSTRAINT fk_evaluation_violation_violation
        FOREIGN KEY (violation_id)
        REFERENCES core.violation (violation_id)
);

CREATE TABLE core.violation_enforcement (
    violation_id TEXT NOT NULL,
    enforcement_id TEXT NOT NULL,
    PRIMARY KEY (
        violation_id,
        enforcement_id
    ),
    CONSTRAINT fk_violation_enforcement_violation
        FOREIGN KEY (violation_id)
        REFERENCES core.violation (violation_id),
    CONSTRAINT fk_violation_enforcement_enforcement
        FOREIGN KEY (enforcement_id)
        REFERENCES core.enforcement (enforcement_id)
);