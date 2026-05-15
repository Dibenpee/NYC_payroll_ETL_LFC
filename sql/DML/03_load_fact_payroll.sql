
CREATE TEMP TABLE temp_validated AS
SELECT DISTINCT ON (
    fiscal_year,
    last_name,
    first_name,
    agency_start_date
)
    *
FROM stg.nyc_payroll
WHERE COALESCE(base_salary, 0)   >= 0
  AND COALESCE(regular_hours, 0) >= 0
  AND COALESCE(ot_hours, 0)      >= 0
  AND fiscal_year BETWEEN 2014 AND 2017
  AND last_name IS NOT NULL
ORDER BY
    fiscal_year,
    last_name,
    first_name,
    agency_start_date,
    fiscal_year DESC;


CREATE INDEX idx_temp_employee
    ON temp_validated(last_name, first_name, agency_start_date);

CREATE INDEX idx_temp_agency
    ON temp_validated(agency_name);

CREATE INDEX idx_temp_location
    ON temp_validated(work_location_borough);

CREATE INDEX idx_temp_title
    ON temp_validated(pay_basis, title_description);


INSERT INTO final.fact_payroll (
    fiscal_year,
    employee_id,
    agency_id,
    location_id,
    title_id,
    leave_status,
    base_salary,
    regular_hours,
    regular_gross_paid,
    ot_hours,
    total_ot_paid,
    total_other_pay,
    total_compensation,
    is_overtime
)
SELECT
    v.fiscal_year,
    e.employee_id,
    a.agency_id,
    l.location_id,
    t.title_id,
    v.leave_status_as_of_june30     AS leave_status,
    v.base_salary,
    v.regular_hours,
    v.regular_gross_paid,
    v.ot_hours,
    v.total_ot_paid,
    v.total_other_pay,
    (
        COALESCE(v.regular_gross_paid, 0) +
        COALESCE(v.total_ot_paid, 0) +
        COALESCE(v.total_other_pay, 0)
    )::NUMERIC(14,2)                AS total_compensation,
    CASE
        WHEN COALESCE(v.ot_hours, 0) > 0 THEN 'Y'
        ELSE 'N'
    END                             AS is_overtime
FROM temp_validated v
JOIN final.dim_employee e
    ON  e.last_name         = v.last_name
    AND e.first_name        = v.first_name
    AND e.agency_start_date = v.agency_start_date
JOIN final.dim_agency a
    ON  a.agency_name       = v.agency_name
JOIN final.dim_location l
    ON  l.work_location_borough = v.work_location_borough
JOIN final.dim_title t
    ON  t.pay_basis         = v.pay_basis
    AND (
        t.title_description = v.title_description
        OR (t.title_description IS NULL AND v.title_description IS NULL)
    );


DROP TABLE IF EXISTS temp_validated;