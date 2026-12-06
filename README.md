# NYC Labor Market SQL Analysis (2016–2026)

## Project overview

This project uses SQL to examine monthly unemployment trends in the **New York–Newark–Jersey City, NY–NJ–PA metropolitan statistical area**. The analysis focuses on the period from **September 2016 through September 2026** and uses SQLite to clean the source data, calculate summary statistics, compare annual averages, and evaluate month-by-month changes over time.

The project is designed to demonstrate practical SQL skills applied to an economic dataset.

## Data source

- **Series:** Unemployment Rate in New York-Newark-Jersey City, NY-NJ-PA (MSA)
- **FRED series ID:** `NEWY636UR`
- **Original source:** U.S. Bureau of Labor Statistics (BLS), published through the Federal Reserve Bank of St. Louis FRED database
- **Frequency:** Monthly
- **Units:** Percent; smoothed seasonally adjusted
- **Period analyzed:** September 2016–September 2026
- **Source link:** https://fred.stlouisfed.org/series/NEWY636UR

The CSV used in this analysis contains 121 monthly records. One unemployment-rate value (October 2025) is missing, leaving 120 numerical observations. The raw SQLite import also contained a repeated header row; the cleaning query removes that row.

## Tools and SQL skills

- **SQLite** for querying and data preparation
- **SQL** for filtering, sorting, aggregation, and comparisons
- `CAST()`, `TRIM()`, and `NULLIF()` for data cleaning and type conversion
- `COUNT()`, `AVG()`, `MIN()`, and `MAX()` for descriptive statistics
- `GROUP BY` and `SUBSTR()` for annual summaries
- Common Table Expressions (`WITH`) for organizing multi-step queries
- Window functions (`LAG()`, `PARTITION BY`, and `OVER`) for year-over-year comparisons
- `STRFTIME()` for grouping monthly observations by calendar month

## Repository contents

```text
NYC-Labor-Market-SQL-Analysis/
├── README.md
└── NYC_Labor_Market_Analysis.sql
```

The SQL script is organized into numbered sections, from raw-data inspection and cleaning through descriptive statistics and year-over-year analysis.

## How to reproduce the analysis

1. Download the `NEWY636UR` CSV file from the [FRED series page](https://fred.stlouisfed.org/series/NEWY636UR).
2. Open [SQLite Online](https://sqliteonline.com/) and import the CSV as a table named `unemployment`.
3. Confirm that the imported table contains `observation_date` and the unemployment-rate column. In the SQLite import used for this project, that rate column was named `NEWY636UR1`. If SQLite assigns it a different name (for example, `NEWY636UR`), update that column reference in the cleaning query in the SQL script.
4. Open `NYC_Labor_Market_Analysis.sql` and run the numbered sections in order. The script creates a cleaned table named `unemployment_clean` and then runs the analysis queries.

## Key findings

### Overall results

- **Average unemployment rate:** 5.27%
- **Highest monthly rate:** 17.7% in May 2020
- **Lowest monthly rate:** 3.5%, recorded from May through August 2019
- **Cleaned dataset:** 121 monthly records, including 120 numerical observations and one missing rate

### Annual averages

| Year | Average unemployment rate | Numerical observations |
|---:|---:|---:|
| 2016 | 4.75% | 4 |
| 2017 | 4.42% | 12 |
| 2018 | 3.96% | 12 |
| 2019 | 3.63% | 12 |
| 2020 | 10.40% | 12 |
| 2021 | 7.67% | 12 |
| 2022 | 4.40% | 12 |
| 2023 | 4.28% | 12 |
| 2024 | 4.46% | 12 |
| 2025 | 4.78% | 11 |
| 2026 | 4.63% | 9 |

### Largest monthly year-over-year increases

| Month | Prior-year rate | Current rate | Change (percentage points) |
|---|---:|---:|---:|
| May 2020 | 3.5% | 17.7% | +14.2 |
| June 2020 | 3.5% | 14.8% | +11.3 |
| April 2020 | 3.6% | 14.6% | +11.0 |
| July 2020 | 3.5% | 14.5% | +11.0 |
| August 2020 | 3.5% | 12.5% | +9.0 |

### Largest monthly year-over-year decreases

| Month | Prior-year rate | Current rate | Change (percentage points) |
|---|---:|---:|---:|
| May 2021 | 17.7% | 8.4% | -9.3 |
| July 2021 | 14.5% | 7.7% | -6.8 |
| June 2021 | 14.8% | 8.1% | -6.7 |
| April 2021 | 14.6% | 8.6% | -6.0 |
| August 2021 | 12.5% | 7.3% | -5.2 |

## Interpretation

The data show a sharp rise in unemployment during 2020, followed by substantial year-over-year declines in several months of 2021. The largest monthly year-over-year increase occurred in May 2020 (+14.2 percentage points), while the largest decrease occurred in May 2021 (-9.3 percentage points).

These are descriptive findings from one metropolitan unemployment series. They identify changes over time but do not, by themselves, establish the causes of those changes.

## Data limitations

- **Partial years:** 2016 contains only September–December (4 observations); 2026 contains January–September (9 observations). Their annual averages are not full-calendar-year averages.
- **Missing value:** October 2025 has no unemployment-rate value; the missing observation is retained as `NULL`, not converted to zero. The 2025 average therefore uses 11 observations.
- **Comparability:** Annual year-over-year comparisons involving 2016 or 2026 should be interpreted cautiously because those years are partial. The monthly comparisons use the same calendar month in the prior year.
- **Revisions:** FRED notes that the underlying series can be revised. Results may differ if the source data are downloaded again at a later date.
- **Scope:** The analysis covers one metropolitan area and one labor-market indicator; it should not be generalized to every labor-market outcome or geographic area.

## Notes

- Unemployment-rate levels are expressed as percentages (for example, `17.7` represents 17.7%).
- Year-over-year differences are expressed in **percentage points**, not percentage growth rates.
- The dataset used for this project ends in September 2026. Check the FRED series page for newer observations before updating or extending the analysis.
