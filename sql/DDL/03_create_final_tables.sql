CREATE SCHEMA IF NOT EXISTS final;

CREATE TABLE IF NOT EXISTS final.dim_employee (
    employee_id         SERIAL PRIMARY KEY,
    first_name          VARCHAR(50),
    last_name           VARCHAR(50),
    full_name           VARCHAR(100),
    mid_init            CHAR(1),
    agency_start_date   DATE,
    start_year          SMALLINT,
    tenure_years        SMALLINT
);

CREATE TABLE IF NOT EXISTS final.dim_agency (
    agency_id           SERIAL PRIMARY KEY,
    agency_name         VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS final.dim_location (
    location_id             SERIAL PRIMARY KEY,
    work_location_borough   VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS final.dim_title (
    title_id            SERIAL PRIMARY KEY,
    title_description   VARCHAR(100),
    pay_basis           VARCHAR(20)
);


CREATE TABLE IF NOT EXISTS final.fact_payroll (
    payroll_id          SERIAL PRIMARY KEY,
    fiscal_year         SMALLINT NOT NULL,
    employee_id         INT NOT NULL REFERENCES final.dim_employee(employee_id),
    agency_id           INT NOT NULL REFERENCES final.dim_agency(agency_id),
    location_id         INT NOT NULL REFERENCES final.dim_location(location_id),
    title_id            INT NOT NULL REFERENCES final.dim_title(title_id),
    leave_status        VARCHAR(50),
    base_salary         NUMERIC(12,2),
    regular_hours       NUMERIC(8,2),
    regular_gross_paid  NUMERIC(12,2),
    ot_hours            NUMERIC(8,2),
    total_ot_paid       NUMERIC(12,2),
    total_other_pay     NUMERIC(12,2),
    total_compensation  NUMERIC(14,2),
    is_overtime         CHAR(1)
);

CREATE INDEX IF NOT EXISTS idx_fact_payroll_fiscal_year  ON final.fact_payroll(fiscal_year);
CREATE INDEX IF NOT EXISTS idx_fact_payroll_employee_id  ON final.fact_payroll(employee_id);
CREATE INDEX IF NOT EXISTS idx_fact_payroll_agency_id    ON final.fact_payroll(agency_id);
CREATE INDEX IF NOT EXISTS idx_fact_payroll_location_id  ON final.fact_payroll(location_id);
CREATE INDEX IF NOT EXISTS idx_fact_payroll_title_id     ON final.fact_payroll(title_id);
CREATE INDEX IF NOT EXISTS idx_dim_employee_full_name    ON final.dim_employee(full_name);
CREATE INDEX IF NOT EXISTS idx_dim_agency_name           ON final.dim_agency(agency_name);