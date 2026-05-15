--row count
SELECT COUNT(*) AS total_rows
FROM raw.nyc_payroll;

--null value check
SELECT
    COUNT(*) FILTER (WHERE NULLIF(TRIM(fiscal_year), '')           IS NULL) AS fiscal_year_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(agency_name), '')           IS NULL) AS agency_name_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(last_name), '')             IS NULL) AS last_name_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(first_name), '')            IS NULL) AS first_name_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(mid_init), '')              IS NULL) AS mid_init_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(agency_start_date), '')     IS NULL) AS agency_start_date_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(work_location_borough), '') IS NULL) AS work_location_borough_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(title_description), '')     IS NULL) AS title_description_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(leave_status_as_of_june30),'') IS NULL) AS leave_status_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(base_salary), '')           IS NULL) AS base_salary_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(pay_basis), '')             IS NULL) AS pay_basis_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(regular_hours), '')         IS NULL) AS regular_hours_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(regular_gross_paid), '')    IS NULL) AS regular_gross_paid_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(ot_hours), '')              IS NULL) AS ot_hours_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(total_ot_paid), '')         IS NULL) AS total_ot_paid_nulls,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(total_other_pay), '')       IS NULL) AS total_other_pay_nulls
FROM raw.nyc_payroll;

--duplicaitons check
SELECT
    fiscal_year,
    agency_name,
    last_name,
    first_name,
    mid_init,
    agency_start_date,
    COUNT(*) AS duplicate_count
FROM raw.nyc_payroll
GROUP BY
    fiscal_year,
    agency_name,
    last_name,
    first_name,
    mid_init,
    agency_start_date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

--numeric check
SELECT
    MIN(base_salary::NUMERIC)        AS min_salary,
    MAX(base_salary::NUMERIC)        AS max_salary,
    AVG(base_salary::NUMERIC)        AS avg_salary,
    MIN(regular_hours::NUMERIC)      AS min_hours,
    MAX(regular_hours::NUMERIC)      AS max_hours
FROM raw.nyc_payroll
WHERE NULLIF(TRIM(base_salary), '') IS NOT NULL
  AND NULLIF(TRIM(regular_hours), '') IS NOT NULL;

--fiscal year distribution check
SELECT fiscal_year, COUNT(*) AS total_rows
FROM raw.nyc_payroll
GROUP BY fiscal_year
ORDER BY fiscal_year;

