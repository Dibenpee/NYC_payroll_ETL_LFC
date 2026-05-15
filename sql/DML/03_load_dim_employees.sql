--dimention tables
WITH deduped AS (
    SELECT
        first_name,
        last_name,
        mid_init,
        agency_start_date,
        fiscal_year,
        ROW_NUMBER() OVER (
            PARTITION BY
                last_name,
                first_name,
                agency_start_date
            ORDER BY fiscal_year DESC
        ) AS rn
    FROM stg.nyc_payroll
    WHERE last_name IS NOT NULL
),
validated AS (
    SELECT *
    FROM deduped
    WHERE rn = 1
      AND (fiscal_year - EXTRACT(YEAR FROM agency_start_date)::INT)
          BETWEEN 0 AND 50
)                                          
INSERT INTO final.dim_employee (
    first_name,
    last_name,
    full_name,
    mid_init,
    agency_start_date,
    start_year,
    tenure_years
)
SELECT
    first_name,
    last_name,
    CONCAT(
        COALESCE(first_name, ''),
        ' ',
        COALESCE(last_name, '')
    ) AS full_name,
    mid_init,
    agency_start_date,
    EXTRACT(YEAR FROM agency_start_date)::SMALLINT AS start_year,
    (fiscal_year - EXTRACT(YEAR FROM agency_start_date)::INT)::SMALLINT AS tenure_years
FROM validated;
