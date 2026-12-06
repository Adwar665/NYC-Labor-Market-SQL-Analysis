/*
Project: NYC Labor Market SQL Analysis (2016-2026)
Dataset: FRED series NEWY636UR - New York-Newark-Jersey City, NY-NJ-PA (MSA)
SQL dialect: SQLite

Run this script after importing the source CSV into a table named `unemployment`.
The import used for this project has these columns:
  - observation_date
  - NEWY636UR1

The raw import includes a repeated header row. The cleaning step below removes
that row and converts blank unemployment values to NULL and numeric text to REAL.
*/

/* ============================================================
   1. REVIEW THE RAW IMPORT
   Expected imported row count for this project: 122, including one repeated
   header row. Inspect the source columns before continuing.
   ============================================================ */

SELECT COUNT(*) AS imported_rows
FROM unemployment;

SELECT
    observation_date,
    NEWY636UR1,
    typeof(NEWY636UR1) AS source_data_type
FROM unemployment
LIMIT 10;

/* ============================================================
   2. CLEAN THE DATA
   Create a clean table with 121 monthly records. The October 2025 rate is
   missing in the source and remains NULL; it is not converted to zero.
   ============================================================ */

DROP TABLE IF EXISTS unemployment_clean;

CREATE TABLE unemployment_clean AS
SELECT
    observation_date,
    CAST(NULLIF(TRIM(NEWY636UR1), '') AS REAL) AS unemployment_rate
FROM unemployment
WHERE LOWER(TRIM(observation_date)) <> 'observation_date';

/* ============================================================
   3. VALIDATE THE CLEANED DATA
   Expected: 121 rows, 120 numerical observations, 1 missing rate.
   ============================================================ */

SELECT
    COUNT(*) AS total_rows,
    COUNT(unemployment_rate) AS numerical_observations,
    COUNT(*) - COUNT(unemployment_rate) AS missing_observations
FROM unemployment_clean;

SELECT
    observation_date,
    unemployment_rate,
    typeof(unemployment_rate) AS cleaned_data_type
FROM unemployment_clean
LIMIT 10;

SELECT observation_date
FROM unemployment_clean
WHERE unemployment_rate IS NULL;

/* ============================================================
   4. OVERALL DESCRIPTIVE STATISTICS
   Expected: average 5.27, maximum 17.7, minimum 3.5.
   ============================================================ */

SELECT
    COUNT(*) AS total_rows,
    COUNT(unemployment_rate) AS numerical_observations,
    ROUND(AVG(unemployment_rate), 2) AS average_unemployment,
    MAX(unemployment_rate) AS highest_unemployment,
    MIN(unemployment_rate) AS lowest_unemployment
FROM unemployment_clean;

/* ============================================================
   5. ANNUAL UNEMPLOYMENT AVERAGES
   COUNT shows how many non-missing monthly values contribute to each year.
   ============================================================ */

SELECT
    SUBSTR(observation_date, 1, 4) AS year,
    ROUND(AVG(unemployment_rate), 2) AS annual_average,
    COUNT(unemployment_rate) AS observations
FROM unemployment_clean
GROUP BY SUBSTR(observation_date, 1, 4)
ORDER BY year;

/* ============================================================
   6. FIVE HIGHEST MONTHLY UNEMPLOYMENT RATES
   The date is used as a secondary sort key to make ties deterministic.
   ============================================================ */

SELECT
    observation_date,
    unemployment_rate
FROM unemployment_clean
WHERE unemployment_rate IS NOT NULL
ORDER BY unemployment_rate DESC, observation_date ASC
LIMIT 5;

/* ============================================================
   7. FIVE LOWEST MONTHLY UNEMPLOYMENT RATES
   The date is used as a secondary sort key to make ties deterministic.
   ============================================================ */

SELECT
    observation_date,
    unemployment_rate
FROM unemployment_clean
WHERE unemployment_rate IS NOT NULL
ORDER BY unemployment_rate ASC, observation_date ASC
LIMIT 5;

/* ============================================================
   8. YEAR-OVER-YEAR CHANGE IN ANNUAL AVERAGES
   LAG compares each year's average with the prior calendar year's average.
   ============================================================ */

WITH annual_rates AS (
    SELECT
        SUBSTR(observation_date, 1, 4) AS year,
        AVG(unemployment_rate) AS annual_average,
        COUNT(unemployment_rate) AS observations
    FROM unemployment_clean
    GROUP BY SUBSTR(observation_date, 1, 4)
)
SELECT
    year,
    ROUND(annual_average, 2) AS annual_average,
    observations,
    ROUND(LAG(annual_average) OVER (ORDER BY year), 2)
        AS previous_year_average,
    ROUND(
        annual_average - LAG(annual_average) OVER (ORDER BY year),
        2
    ) AS year_over_year_change
FROM annual_rates
ORDER BY year;

/* ============================================================
   9. MONTHLY YEAR-OVER-YEAR COMPARISON
   PARTITION BY calendar month compares January with January, February with
   February, and so on, across consecutive years.
   ============================================================ */

WITH monthly_comparison AS (
    SELECT
        observation_date,
        unemployment_rate,
        LAG(unemployment_rate) OVER (
            PARTITION BY STRFTIME('%m', observation_date)
            ORDER BY observation_date
        ) AS previous_year_rate
    FROM unemployment_clean
)
SELECT
    observation_date,
    unemployment_rate,
    ROUND(previous_year_rate, 2) AS previous_year_rate,
    ROUND(unemployment_rate - previous_year_rate, 2)
        AS year_over_year_change
FROM monthly_comparison
WHERE unemployment_rate IS NOT NULL
  AND previous_year_rate IS NOT NULL
ORDER BY observation_date;

/* ============================================================
   10. FIVE LARGEST MONTHLY YEAR-OVER-YEAR INCREASES
   Positive values indicate that unemployment was higher than the same month
   in the prior year. Changes are expressed in percentage points.
   ============================================================ */

WITH monthly_comparison AS (
    SELECT
        observation_date,
        unemployment_rate,
        LAG(unemployment_rate) OVER (
            PARTITION BY STRFTIME('%m', observation_date)
            ORDER BY observation_date
        ) AS previous_year_rate
    FROM unemployment_clean
)
SELECT
    observation_date,
    ROUND(previous_year_rate, 2) AS previous_year_rate,
    unemployment_rate,
    ROUND(unemployment_rate - previous_year_rate, 2)
        AS year_over_year_change
FROM monthly_comparison
WHERE unemployment_rate IS NOT NULL
  AND previous_year_rate IS NOT NULL
ORDER BY year_over_year_change DESC, observation_date ASC
LIMIT 5;

/* ============================================================
   11. FIVE LARGEST MONTHLY YEAR-OVER-YEAR DECREASES
   Negative values indicate that unemployment was lower than the same month
   in the prior year. Changes are expressed in percentage points.
   ============================================================ */

WITH monthly_comparison AS (
    SELECT
        observation_date,
        unemployment_rate,
        LAG(unemployment_rate) OVER (
            PARTITION BY STRFTIME('%m', observation_date)
            ORDER BY observation_date
        ) AS previous_year_rate
    FROM unemployment_clean
)
SELECT
    observation_date,
    ROUND(previous_year_rate, 2) AS previous_year_rate,
    unemployment_rate,
    ROUND(unemployment_rate - previous_year_rate, 2)
        AS year_over_year_change
FROM monthly_comparison
WHERE unemployment_rate IS NOT NULL
  AND previous_year_rate IS NOT NULL
ORDER BY year_over_year_change ASC, observation_date ASC
LIMIT 5;
