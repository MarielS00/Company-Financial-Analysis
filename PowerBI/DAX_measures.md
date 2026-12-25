# DAX measures

All calculations are measures, not calculated columns, so they respond to every filter. Copy of the definitions in `Garmin_FPA.SemanticModel/definition/tables/Key Measures.tmdl`.

The measures use only these functions: `ABS`, `CALCULATE`, `DIVIDE`, `IF`, `SUM`.

**How the previous year works:** the data tables hold last year's figure next to this year's figure in each row (columns that end in "Last Year"). The figure is found by `period_id`, which is the year followed by the quarter: 20263 minus 10 is 20253, the same quarter one year earlier. This keeps 2026, which has three quarters, comparable with the same three quarters of 2025. It is the same logic as the self join in `SQL/02_analysis_queries.sql`.

## Results

### Total Revenue

Net sales.

```dax
Total Revenue = SUM(SegmentResults[Net Sales])
```

### Gross Profit

Sales left after the cost of the products.

```dax
Gross Profit = SUM(SegmentResults[Gross Profit Amount])
```

### Operating Profit

Profit from the business before interest and tax.

```dax
Operating Profit = SUM(SegmentResults[Operating Income Amount])
```

### Net Income

Profit after interest and tax. Reported for the company only, not by segment.

```dax
Net Income = SUM(CompanyResults[Net Income Amount])
```

### Cost of Goods Sold

Direct cost of the products sold.

```dax
Cost of Goods Sold = [Total Revenue] - [Gross Profit]
```

### Operating Expenses

R&D plus SG&A.

```dax
Operating Expenses = [Gross Profit] - [Operating Profit]
```

### Total Expenses

All costs above operating profit.

```dax
Total Expenses = [Cost of Goods Sold] + [Operating Expenses]
```

### R&D Expense

Research and development. Company level.

```dax
R&D Expense = SUM(CompanyResults[Research and Development])
```

### SG&A Expense

Selling, general and administrative, including advertising. Company level.

```dax
SG&A Expense = SUM(CompanyResults[SGA])
```

### Region Revenue

Net sales by region. Use only with the Region table.

```dax
Region Revenue = SUM(RegionSales[Region Net Sales])
```

## Ratios

### Gross Margin %

Share of each sales dollar left after product cost.

```dax
Gross Margin % = DIVIDE([Gross Profit], [Total Revenue])
```

### Operating Margin %

Share of each sales dollar left after all operating costs.

```dax
Operating Margin % = DIVIDE([Operating Profit], [Total Revenue])
```

### Net Margin %

Share of each sales dollar left after everything.

```dax
Net Margin % = DIVIDE([Net Income], [Total Revenue])
```

### Expense to Revenue Ratio

Operating expenses for each dollar of sales. Lower is better.

```dax
Expense to Revenue Ratio = DIVIDE([Operating Expenses], [Total Revenue])
```

### R&D % of Revenue

R&D for each dollar of sales.

```dax
R&D % of Revenue = DIVIDE([R&D Expense], [Total Revenue])
```

### SG&A % of Revenue

SG&A for each dollar of sales.

```dax
SG&A % of Revenue = DIVIDE([SG&A Expense], [Total Revenue])
```

### Revenue Share %

Segment share of company sales. The company table is not linked to the segment table, so its total stays the same for every segment.

```dax
Revenue Share % = DIVIDE([Total Revenue], SUM(CompanyResults[Company Net Sales]))
```

## Comparisons

### Previous Year Revenue

Sales in the same quarters one year earlier.

```dax
Previous Year Revenue = SUM(SegmentResults[Net Sales Last Year])
```

### Previous Year Operating Profit

Operating profit in the same quarters one year earlier.

```dax
Previous Year Operating Profit = SUM(SegmentResults[Operating Income Last Year])
```

### Previous Year Operating Expenses

Operating expenses in the same quarters one year earlier.

```dax
Previous Year Operating Expenses = SUM(SegmentResults[Gross Profit Last Year]) - SUM(SegmentResults[Operating Income Last Year])
```

### Previous Year R&D

R&D in the same quarters one year earlier.

```dax
Previous Year R&D = SUM(CompanyResults[R&D Last Year])
```

### Previous Year SG&A

SG&A in the same quarters one year earlier.

```dax
Previous Year SG&A = SUM(CompanyResults[SG&A Last Year])
```

### Revenue YoY Growth

Sales growth against the same quarters last year. Select one year at a time. 2022 is empty because the data starts there.

```dax
Revenue YoY Growth = DIVIDE([Total Revenue] - [Previous Year Revenue], [Previous Year Revenue])
```

### Operating Expenses YoY Growth

Compare with Revenue YoY Growth. If it is higher, expenses are growing faster than sales.

```dax
Operating Expenses YoY Growth = DIVIDE([Operating Expenses] - [Previous Year Operating Expenses], [Previous Year Operating Expenses])
```

### R&D YoY Growth

R&D growth against the same quarters last year.

```dax
R&D YoY Growth = DIVIDE([R&D Expense] - [Previous Year R&D], [Previous Year R&D])
```

### SG&A YoY Growth

SG&A growth against the same quarters last year.

```dax
SG&A YoY Growth = DIVIDE([SG&A Expense] - [Previous Year SG&A], [Previous Year SG&A])
```

### Previous Year Operating Margin %

Operating margin in the same quarters one year earlier.

```dax
Previous Year Operating Margin % = DIVIDE([Previous Year Operating Profit], [Previous Year Revenue])
```

### Previous Quarter Revenue

Sales in the quarter before. Use it by quarter, not for a full year.

```dax
Previous Quarter Revenue = SUM(SegmentResults[Net Sales Last Quarter])
```

### Revenue QoQ Growth

Growth against the quarter before. Use it by quarter. Sales are seasonal, so read it together with YoY.

```dax
Revenue QoQ Growth = DIVIDE([Total Revenue] - [Previous Quarter Revenue], [Previous Quarter Revenue])
```

### YTD Revenue

Sales of Q1 to Q3 in the selected year. Q3 is the latest quarter reported for 2026, so all years are compared on the same nine months.

```dax
YTD Revenue = CALCULATE([Total Revenue], Period[Quarter] <= 3)
```

## Budget (simulated)

### Budget Revenue

SIMULATED. Budgeted net sales.

```dax
Budget Revenue = SUM(Budget[Budget Net Sales])
```

### Budget Operating Profit

SIMULATED. Budgeted operating profit.

```dax
Budget Operating Profit = SUM(Budget[Budget Operating Income Amount])
```

### Budget Variance

Actual sales minus simulated budget. Empty for years without a budget. Select 2025 or 2026.

```dax
Budget Variance = IF([Budget Revenue] > 0, [Total Revenue] - [Budget Revenue])
```

### Budget Variance %

Sales variance as a share of the simulated budget.

```dax
Budget Variance % = DIVIDE([Budget Variance], [Budget Revenue])
```

### Operating Profit Variance

Actual operating profit minus simulated budget. Empty for years without a budget.

```dax
Operating Profit Variance = IF([Budget Revenue] > 0, [Operating Profit] - [Budget Operating Profit])
```

### Operating Profit Variance %

ABS keeps the sign right when the budget is a loss, as in Auto OEM.

```dax
Operating Profit Variance % = DIVIDE([Operating Profit Variance], ABS([Budget Operating Profit]))
```

### Sales Result

Favorable when sales are at or above the simulated budget.

```dax
Sales Result = IF([Budget Revenue] > 0, IF([Budget Variance] >= 0, "Favorable", "Unfavorable"))
```

### Profit Result

Favorable when operating profit is at or above the simulated budget.

```dax
Profit Result = IF([Budget Revenue] > 0, IF([Operating Profit Variance] >= 0, "Favorable", "Unfavorable"))
```

## Cash

### Operating Cash Flow

Cash produced by the business.

```dax
Operating Cash Flow = SUM(CompanyResults[Operating Cash Flow Amount])
```

### Cash to Profit %

How much of operating profit became cash.

```dax
Cash to Profit % = DIVIDE([Operating Cash Flow], [Operating Profit])
```

### Inventory

Inventory at the end of the latest quarter of the year. It is a balance, so quarters are never added together. Select one year at a time.

```dax
Inventory = CALCULATE(SUM(CompanyResults[Inventories]), Period[Latest Quarter of Year] = "Yes")
```
