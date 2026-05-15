INSERT INTO stg.nyc_payroll (
    fiscal_year,
    agency_name,
    last_name,
    first_name,
    mid_init,
    agency_start_date,
    work_location_borough,
    title_description,
    leave_status_as_of_june30,
    base_salary,
    pay_basis,
    regular_hours,
    regular_gross_paid,
    ot_hours,
    total_ot_paid,
    total_other_pay
)
SELECT
    CAST(TRIM(fiscal_year) AS SMALLINT),

    CAST(NULLIF(TRIM(agency_name), '') AS VARCHAR(100)),

    CAST(NULLIF(TRIM(last_name), '') AS VARCHAR(50)),

    -- first name: 936 nulls
    CAST(NULLIF(TRIM(first_name), '') AS VARCHAR(50)),

    -- mid init: 890,008 nulls
    CAST(NULLIF(TRIM(mid_init), '') AS CHAR(1)),

    CAST(NULLIF(TRIM(agency_start_date), '') AS DATE),

    -- work location borough: 29 nulls
    CAST(NULLIF(TRIM(work_location_borough), '') AS VARCHAR(50)),

    -- title description: 506,214 nulls
    CAST(NULLIF(TRIM(title_description), '') AS VARCHAR(100)),

    CAST(NULLIF(TRIM(leave_status_as_of_june30), '') AS VARCHAR(50)),

    CAST(NULLIF(REPLACE(REPLACE(TRIM(base_salary), '$', ''), ',', ''), '') AS NUMERIC(12,2)),

    CAST(NULLIF(TRIM(pay_basis), '') AS VARCHAR(20)),

    CAST(NULLIF(REPLACE(REPLACE(TRIM(regular_hours), '$', ''), ',', ''), '') AS NUMERIC(8,2)),

    CAST(NULLIF(REPLACE(REPLACE(TRIM(regular_gross_paid), '$', ''), ',', ''), '') AS NUMERIC(12,2)),
    CAST(NULLIF(REPLACE(REPLACE(TRIM(ot_hours), '$', ''), ',', ''), '') AS NUMERIC(8,2)),
    CAST(NULLIF(REPLACE(REPLACE(TRIM(total_ot_paid), '$', ''), ',', ''), '') AS NUMERIC(12,2)),
    CAST(NULLIF(REPLACE(REPLACE(TRIM(total_other_pay), '$', ''), ',', ''), '') AS NUMERIC(12,2))

FROM raw.nyc_payroll
WHERE NULLIF(TRIM(fiscal_year), '') IS NOT NULL;