INSERT INTO final.dim_location (work_location_borough)
SELECT DISTINCT work_location_borough
FROM stg.nyc_payroll
WHERE work_location_borough IS NOT NULL
ORDER BY work_location_borough;
