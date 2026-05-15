INSERT INTO final.dim_title (title_description, pay_basis)
SELECT DISTINCT
    title_description,
    pay_basis
FROM stg.nyc_payroll
WHERE pay_basis IS NOT NULL              
ORDER BY title_description;