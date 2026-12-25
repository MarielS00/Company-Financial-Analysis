# Data: Garmin Ltd. (NYSE: GRMN)

Everything in `actual/` is **real reported data**, transcribed from Garmin's earnings releases.

`simulated/fact_budget.csv` is a **simulated** budget. Its yearly totals follow the guidance Garmin published each February. The split by segment and quarter is our assumption: each keeps its share of last year's sales, and all margins move by the same number of points.

- **Units:** thousands of US dollars. Capital expenditures are stored as positive numbers.
- **Coverage:** quarterly Q1 2022 to Q3 2026 (19 quarters); annual 2021 to 2025.
- **Traceability:** every fact row has a `source_id` that points to a document link in `dim_source.csv`.

| File | Rows | One row per |
| --- | --- | --- |
| dim_period.csv | 19 | fiscal quarter |
| dim_segment.csv | 5 | business segment |
| dim_region.csv | 3 | geographic region |
| dim_source.csv | 18 | source document |
| fact_company_quarter.csv | 19 | quarter |
| fact_segment_quarter.csv | 95 | quarter and segment |
| fact_region_quarter.csv | 57 | quarter and region |
| fact_company_year.csv | 5 | fiscal year |
| fact_segment_year.csv | 25 | fiscal year and segment |

## Checks performed

- In every quarter and year, segments and regions add up exactly to the company total, and gross profit less operating expenses equals operating income.
- For 2022 to 2025, the four quarters add up to the reported year within $2 thousand (rounding), with one exception: 2025 capital expenditures differ by $51 thousand.

## Notes for analysis

- **Segments:** consumer auto was merged into Outdoor in January 2023. The 2021 and 2022 figures here are the recast ones, so they are comparable.
- **Extra week:** fiscal 2022 has 53 weeks, and Q4 2022 has 14.
- **Advertising:** reported on its own line through 2023, then inside SG&A. It is included in `sga_incl_advertising` for all periods.
- **Net income 2023:** includes a $181.4 million Swiss deferred tax benefit in Q4.
- **Tariff refunds 2026:** about $54 million reduced cost of goods sold in the first nine months.
- **Restatements:** where a quarter appears in two releases, figures come from the release named in `source_id`.
