CREATE TABLE IF NOT EXISTS flyway_schema_history (
    installed_rank INT PRIMARY KEY,
    version VARCHAR(50),
    description VARCHAR(200),
    type VARCHAR(20),
    script VARCHAR(1000),
    checksum INT,
    installed_by VARCHAR(100),
    installed_on TIMESTAMP DEFAULT now(),
    execution_time INT,
    success BOOLEAN
);

INSERT INTO flyway_schema_history (installed_rank, version, description, type, script, installed_by, execution_time, success)
VALUES 
    (1, '1', 'init', 'SQL', 'V1__init.sql', 'bloodlink_user', 10, true),
    (2, '2', 'seed nbts blood banks', 'SQL', 'V2__seed_nbts_blood_banks.sql', 'bloodlink_user', 10, true)
ON CONFLICT (installed_rank) DO NOTHING;
