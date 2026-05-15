
-- Total headcount per fiscal year
SELECT
    fiscal_year,
    COUNT(*) AS total_employees
FROM final.fact_payroll
GROUP BY fiscal_year
ORDER BY fiscal_year;

--  Average base salary per fiscal year
SELECT
    fiscal_year,
    ROUND(AVG(base_salary), 2)                          AS avg_base_salary,
    ROUND(MIN(base_salary), 2)                          AS min_base_salary,
    ROUND(MAX(base_salary), 2)                          AS max_base_salary
FROM final.fact_payroll
WHERE base_salary IS NOT NULL
GROUP BY fiscal_year
ORDER BY fiscal_year;


-- Overtime rate - percentage of employees who worked overtime
SELECT
    fiscal_year,
    COUNT(*)                                            AS total_employees,
    SUM(CASE WHEN is_overtime = 'Y' THEN 1 ELSE 0 END) AS overtime_employees,
    ROUND(
        SUM(CASE WHEN is_overtime = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    )                                                   AS overtime_pct
FROM final.fact_payroll
GROUP BY fiscal_year
ORDER BY fiscal_year;


--Top 10 highest paid employees overall
SELECT
    e.full_name,
    a.agency_name,
    f.fiscal_year,
    f.total_compensation
FROM final.fact_payroll f
JOIN final.dim_employee e ON e.employee_sk = f.employee_sk
JOIN final.dim_agency   a ON a.agency_sk   = f.agency_sk
ORDER BY f.total_compensation DESC
LIMIT 10;



--Average overtime hours trend per fiscal year
SELECT
    fiscal_year,
    ROUND(AVG(ot_hours), 2)                             AS avg_ot_hours,
    ROUND(SUM(total_ot_paid), 2)                        AS total_ot_cost
FROM final.fact_payroll
WHERE is_overtime = 'Y'
GROUP BY fiscal_year
ORDER BY fiscal_year;


--Tenure distribution trend
SELECT
    f.fiscal_year,
    CASE
        WHEN e.tenure_years BETWEEN 0  AND 5  THEN '0-5 years'
        WHEN e.tenure_years BETWEEN 6  AND 10 THEN '6-10 years'
        WHEN e.tenure_years BETWEEN 11 AND 20 THEN '11-20 years'
        WHEN e.tenure_years > 20              THEN '20+ years'
        ELSE 'Unknown'
    END                                                 AS tenure_band,
    COUNT(*)                                            AS employee_count
FROM final.fact_payroll f
JOIN final.dim_employee e ON e.employee_sk = f.employee_sk
GROUP BY f.fiscal_year, tenure_band
ORDER BY f.fiscal_year, tenure_band;



--Total compensation by agency - top 10 agencies
SELECT
    a.agency_name,
    f.fiscal_year,
    COUNT(*)                                            AS headcount,
    ROUND(SUM(f.total_compensation), 2)                 AS total_compensation,
    ROUND(AVG(f.base_salary), 2)                        AS avg_base_salary
FROM final.fact_payroll f
JOIN final.dim_agency a ON a.agency_sk = f.agency_sk
GROUP BY a.agency_name, f.fiscal_year
ORDER BY total_compensation DESC
LIMIT 10;



--  Average salary by job title - top 20 highest paying titles
SELECT
    t.title_description,
    t.pay_basis,
    COUNT(*)                                            AS employee_count,
    ROUND(AVG(f.base_salary), 2)                        AS avg_base_salary,
    ROUND(MAX(f.base_salary), 2)                        AS max_base_salary
FROM final.fact_payroll f
JOIN final.dim_title t ON t.title_sk = f.title_sk
WHERE t.title_description IS NOT NULL
GROUP BY t.title_description, t.pay_basis
ORDER BY avg_base_salary DESC
LIMIT 20;



-- Pay basis distribution
SELECT
    t.pay_basis,
    COUNT(*)                                            AS employee_count,
    ROUND(AVG(f.base_salary), 2)                        AS avg_base_salary,
    ROUND(SUM(f.total_compensation), 2)                 AS total_compensation
FROM final.fact_payroll f
JOIN final.dim_title t ON t.title_sk = f.title_sk
WHERE t.pay_basis IS NOT NULL
GROUP BY t.pay_basis
ORDER BY employee_count DESC;

