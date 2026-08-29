CREATE TABLE IF NOT EXISTS core.violation_program (
    violation_id TEXT NOT NULL,
    program_code TEXT NOT NULL,
    PRIMARY KEY (
        violation_id,
        program_code
    ),
    CONSTRAINT fk_violation_program_violation
        FOREIGN KEY (violation_id)
        REFERENCES core.violation (violation_id)
);