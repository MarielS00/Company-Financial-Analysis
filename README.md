# Garmin: financial performance and budget control

An FP&A portfolio project on a real public company. It checks how Garmin's sales, expenses, margins and cash developed from 2021 to Q3 2026, compares results with a simulated budget, and turns the numbers into recommendations for management.

**Main finding:** in the first nine months of 2026 sales grew 12.5% and operating profit grew 31.5%. Most of the gain against budget came from better margins, not from higher sales. Part of it is one-time tariff refunds, and inventory is growing faster than sales.

[Read the management report (PDF)](Reports/Management_Report.pdf)

![Executive summary page of the Power BI dashboard](Screenshots/dashboard_1_executive_summary.jpg)

## The company

Garmin Ltd. (NYSE: GRMN) sells GPS and wearable products in five segments: Fitness, Outdoor, Aviation, Marine and Auto OEM. Sales in 2025 were $7.2 billion.

## Business questions

1. How did the company perform against previous years, and is growth steady?
2. Which expenses grow faster than sales?
3. How do the gross and operating margins change, and is profitability eroding?
4. Which segments bring the most profit?
5. How do profit, expenses and cash flow connect?
6. Where are we above or below budget, and why?
7. What should management do?

## Key insights

- **Profit grew faster than sales.** From 2023 to 2025 sales grew 38.6% and operating profit 71.8%.
- **Fitness passed Outdoor in 2025** and now earns the most operating profit. Its margin rose from 9.4% in 2022 to 30.8%, partly a recovery from 23.4% in 2021.
- **The 2026 budget beat is about margin.** $230 million of the $305 million operating profit variance comes from margin and $75 million from sales.
- **Inventory needs attention.** It rose 19.3% in a year, against 12.2% sales growth in the quarter.
- **Auto OEM still loses money**, although its loss is smaller than budgeted.

## Recommendations

- Plan 2027 on an operating margin of about 27.9%, without tariff refunds.
- Review inventory by segment and age before the next purchase plan.
- Set a break-even plan with a decision date for Auto OEM.
- Forecast Fitness with three scenarios, because its margin is hard to predict.

## Real and simulated data

| Data | Type | Where |
| --- | --- | --- |
| Results by company, segment and region | **Real**, from Garmin's earnings releases | `Data/actual/` |
| Competitor results | **Real**, from their published results | `Excel/`, sheet Peers |
| Yearly budget totals | **Real** guidance that Garmin published each February | `Excel/`, sheet Assumptions |
| Budget by segment and quarter | **Simulated**, our own split of the guidance | `Data/simulated/` |

Garmin does not publish an internal budget. Every file and page that uses the simulated budget says so.

Every real figure in `Data/actual/` has a `source_id` that leads to the original document in [dim_source.csv](Data/actual/dim_source.csv). The data was checked: segments and regions add up to the company total in every quarter. See [Data/README.md](Data/README.md).

## Dashboard

Screenshots from Power BI Desktop, with fiscal year 2026 (Q1 to Q3) selected.

**Revenue Analysis**

![Revenue analysis page](Screenshots/dashboard_2_revenue_analysis.jpg)

**Expense Analysis**

![Expense analysis page](Screenshots/dashboard_3_expense_analysis.jpg)

**Profitability Analysis**

![Profitability analysis page](Screenshots/dashboard_4_profitability_analysis.jpg)

**Budget vs Actual** (the budget is simulated)

![Budget vs actual page](Screenshots/dashboard_5_budget_vs_actual.jpg)

**Operating margin by segment, from the Excel model**

![Operating margin by segment](Screenshots/excel_segment_margins.png)

## Tools

| Folder | What is inside |
| --- | --- |
| `SQL/` | Database setup and 14 queries for SQL Server, each tied to a business question. JOIN, self join, HAVING, subqueries, LAG and LEAD, ranking, running totals. Also my own query on sales by region |
| `Excel/` | Budget vs actual model with variance analysis, sales and margin effects, trends, pivot tables and peer comparison |
| `PowerBI/` | Five-page report with 41 DAX measures. Open `Garmin_FPA.pbip` in Power BI Desktop. The measures are explained in [DAX_measures.md](PowerBI/DAX_measures.md) |
| `Reports/` | Management report in Word and PDF |

## How to run

1. In SQL Server Management Studio, run `01_create_and_load.sql`, then `03_simulated_budget.sql`, then the queries in `02_analysis_queries.sql` one at a time. `04_my_queries.sql` can be run after the first file.
2. In Excel, change the yellow cells in the Budget_vs_Actual sheet to choose the year and quarter.
3. In Power BI Desktop, open the `.pbip` file and select Refresh. The data is stored inside the project, so no connection is needed.

## How AI was used

I approved the company from a shortlist of five and the work plan, worked through the logic of most of the SQL queries, and drew business conclusions that are used in the management report. I also did a pivot table analysis of the Marine segment in Excel and had the DAX measures simplified to functions I know and can explain. I wrote the sales by region query in `SQL/04_my_queries.sql` myself, and an AI assistant reviewed it. I used the assistant (Claude) to find the data, write the rest of the code and draft the documents.

*This is an educational project. It is not affiliated with Garmin and is not investment advice.*
