CREATE SCHEMA IF NOT EXISTS stg;

CREATE TABLE IF NOT EXISTS stg.nyc_payroll (
    fiscal_year               SMALLINT,
    agency_name               VARCHAR(100),
    last_name                 VARCHAR(50),
    first_name                VARCHAR(50),
    mid_init                  CHAR(1),
    agency_start_date         DATE,
    work_location_borough     VARCHAR(50),
    title_description         VARCHAR(100),
    leave_status_as_of_june30 VARCHAR(50),
    base_salary               NUMERIC(12,2),
    pay_basis                 VARCHAR(20),
    regular_hours             NUMERIC(8,2),
    regular_gross_paid        NUMERIC(12,2),
    ot_hours                  NUMERIC(8,2),
    total_ot_paid             NUMERIC(12,2),
    total_other_pay           NUMERIC(12,2)
);