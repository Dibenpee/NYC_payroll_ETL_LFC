INSERT INTO final.dim_agency (agency_name)
SELECT DISTINCT agency_name
FROM stg.nyc_payroll
WHERE agency_name IS NOT NULL            
ORDER BY agency_name;
