-- Garmin financial analysis: 14 business questions (SQL Server)
-- Run 01_create_and_load.sql and 03_simulated_budget.sql first.
-- Run one query at a time: select it with the mouse, then press F5.
-- All data is real reported data, except fact_budget in Q12, which is SIMULATED.
-- Amounts are in thousands of US dollars.

USE GarminFPA;
GO

-- Q01. How much did each segment sell and earn each year?
-- Concepts: JOIN, GROUP BY, ORDER BY
SELECT p.fiscal_year,
       s.segment_name,
       SUM(f.net_sales) AS net_sales,
       SUM(f.operating_income) AS operating_income,
       CAST(100.0 * SUM(f.operating_income) / SUM(f.net_sales) AS DECIMAL(5,1)) AS operating_margin_pct
FROM fact_segment_quarter AS f
JOIN dim_period AS p ON p.period_id = f.period_id
JOIN dim_segment AS s ON s.segment_id = f.segment_id
WHERE p.fiscal_year <= 2025            -- full years only
GROUP BY p.fiscal_year, s.segment_name
ORDER BY p.fiscal_year, net_sales DESC;

-- Q02. Which segments passed $1 billion in annual sales, and when?
-- Concepts: HAVING (a filter on the total, after GROUP BY)
SELECT s.segment_name,
       p.fiscal_year,
       SUM(f.net_sales) AS net_sales
FROM fact_segment_quarter AS f
JOIN dim_period AS p ON p.period_id = f.period_id
JOIN dim_segment AS s ON s.segment_id = f.segment_id
WHERE p.fiscal_year <= 2025
GROUP BY s.segment_name, p.fiscal_year
HAVING SUM(f.net_sales) > 1000000      -- thousands, so this is $1 billion
ORDER BY s.segment_name, p.fiscal_year;

-- Q03. In which quarters was the operating margin above 25%?
-- Concepts: WHERE on a calculated ratio. The 25% limit is our own choice.
SELECT p.period_label,
       CAST(100.0 * c.operating_income / c.net_sales AS DECIMAL(5,1)) AS operating_margin_pct
FROM fact_company_quarter AS c
JOIN dim_period AS p ON p.period_id = c.period_id
WHERE 100.0 * c.operating_income / c.net_sales > 25
ORDER BY p.period_id;

-- Q04. Which quarters had sales above the average quarter?
-- Concepts: subquery in SELECT, subquery in WHERE
SELECT p.period_label,
       c.net_sales,
       c.net_sales - (SELECT AVG(net_sales) FROM fact_company_quarter) AS above_average_by
FROM fact_company_quarter AS c
JOIN dim_period AS p ON p.period_id = c.period_id
WHERE c.net_sales > (SELECT AVG(net_sales) FROM fact_company_quarter)
ORDER BY p.period_id;

-- Q05. How stable is each segment's annual operating margin?
-- Concepts: subquery in FROM (first a yearly table, then a summary of it)
SELECT y.segment_name,
       CAST(AVG(y.margin_pct) AS DECIMAL(5,1)) AS average_margin_pct,
       CAST(MIN(y.margin_pct) AS DECIMAL(5,1)) AS worst_year_pct,
       CAST(MAX(y.margin_pct) AS DECIMAL(5,1)) AS best_year_pct
FROM (
    SELECT s.segment_name,
           f.fiscal_year,
           100.0 * f.operating_income / f.net_sales AS margin_pct
    FROM fact_segment_year AS f
    JOIN dim_segment AS s ON s.segment_id = f.segment_id
) AS y
GROUP BY y.segment_name
ORDER BY average_margin_pct DESC;

-- Q06. Did operating expenses grow faster than sales, compared with the same quarter last year?
-- Concepts: SELF JOIN. period_id is year + quarter, so 20253 - 10 = 20243.
SELECT p.period_label,
       CAST(100.0 * (cur.net_sales - prev.net_sales) / prev.net_sales AS DECIMAL(5,1)) AS sales_growth_pct,
       CAST(100.0 * (cur.research_development - prev.research_development)
            / prev.research_development AS DECIMAL(5,1)) AS rd_growth_pct,
       CAST(100.0 * (cur.sga_incl_advertising - prev.sga_incl_advertising)
            / prev.sga_incl_advertising AS DECIMAL(5,1)) AS sga_growth_pct
FROM fact_company_quarter AS cur
JOIN fact_company_quarter AS prev ON prev.period_id = cur.period_id - 10
JOIN dim_period AS p ON p.period_id = cur.period_id
ORDER BY cur.period_id;

-- Q07. In which quarters did the operating margin fall, and what happened in the next quarter?
-- Concepts: LAG, LEAD. Quarters are seasonal, so compare with Q06 before drawing conclusions.
SELECT m.period_label,
       CAST(m.previous_margin AS DECIMAL(5,1)) AS previous_quarter_pct,
       CAST(m.margin_pct AS DECIMAL(5,1)) AS this_quarter_pct,
       CAST(m.next_margin AS DECIMAL(5,1)) AS next_quarter_pct
FROM (
    SELECT p.period_id,
           p.period_label,
           100.0 * c.operating_income / c.net_sales AS margin_pct,
           LAG(100.0 * c.operating_income / c.net_sales) OVER (ORDER BY p.period_id) AS previous_margin,
           LEAD(100.0 * c.operating_income / c.net_sales) OVER (ORDER BY p.period_id) AS next_margin
    FROM fact_company_quarter AS c
    JOIN dim_period AS p ON p.period_id = c.period_id
) AS m
WHERE m.margin_pct < m.previous_margin
ORDER BY m.period_id;

-- Q08. How do the segments rank by operating income each year?
-- Concepts: RANK, DENSE_RANK, ROW_NUMBER, PARTITION BY
-- The three functions differ only when there is a tie. There is no tie here.
SELECT f.fiscal_year,
       s.segment_name,
       f.operating_income,
       RANK()       OVER (PARTITION BY f.fiscal_year ORDER BY f.operating_income DESC) AS rank_no,
       DENSE_RANK() OVER (PARTITION BY f.fiscal_year ORDER BY f.operating_income DESC) AS dense_rank_no,
       ROW_NUMBER() OVER (PARTITION BY f.fiscal_year ORDER BY f.operating_income DESC) AS row_no
FROM fact_segment_year AS f
JOIN dim_segment AS s ON s.segment_id = f.segment_id
ORDER BY f.fiscal_year, rank_no;

-- Q09. What are year-to-date sales, and what is the trend without seasonality?
-- Concepts: SUM with OVER (running total), LAG (4-quarter moving average)
-- The average is empty in the first three quarters, which have no full year behind them.
SELECT p.period_label,
       c.net_sales,
       SUM(c.net_sales) OVER (PARTITION BY p.fiscal_year ORDER BY p.period_id) AS ytd_sales,
       CAST((c.net_sales
             + LAG(c.net_sales, 1) OVER (ORDER BY p.period_id)
             + LAG(c.net_sales, 2) OVER (ORDER BY p.period_id)
             + LAG(c.net_sales, 3) OVER (ORDER BY p.period_id)) / 4.0 AS DECIMAL(18,0)) AS moving_average_4q
FROM fact_company_quarter AS c
JOIN dim_period AS p ON p.period_id = c.period_id
ORDER BY p.period_id;

-- Q10. How far is each segment's latest margin from its best and worst quarter?
-- Concepts: MAX, MIN and COUNT with OVER
SELECT q.segment_name,
       CAST(q.margin_pct AS DECIMAL(5,1)) AS latest_margin_pct,
       CAST(q.best_margin AS DECIMAL(5,1)) AS best_margin_pct,
       CAST(q.worst_margin AS DECIMAL(5,1)) AS worst_margin_pct,
       q.quarters_checked
FROM (
    SELECT s.segment_name,
           f.period_id,
           100.0 * f.operating_income / f.net_sales AS margin_pct,
           MAX(100.0 * f.operating_income / f.net_sales) OVER (PARTITION BY f.segment_id) AS best_margin,
           MIN(100.0 * f.operating_income / f.net_sales) OVER (PARTITION BY f.segment_id) AS worst_margin,
           COUNT(*) OVER (PARTITION BY f.segment_id) AS quarters_checked
    FROM fact_segment_quarter AS f
    JOIN dim_segment AS s ON s.segment_id = f.segment_id
) AS q
WHERE q.period_id = (SELECT MAX(period_id) FROM fact_segment_quarter)
ORDER BY latest_margin_pct DESC;

-- Q11. How did each segment change from 2021 to 2025?
-- Concepts: SELF JOIN of two different years
SELECT s.segment_name,
       old.net_sales AS sales_2021,
       new.net_sales AS sales_2025,
       CAST(100.0 * old.operating_income / old.net_sales AS DECIMAL(5,1)) AS margin_2021_pct,
       CAST(100.0 * new.operating_income / new.net_sales AS DECIMAL(5,1)) AS margin_2025_pct
FROM fact_segment_year AS old
JOIN fact_segment_year AS new ON new.segment_id = old.segment_id
JOIN dim_segment AS s ON s.segment_id = old.segment_id
WHERE old.fiscal_year = 2021 AND new.fiscal_year = 2025
ORDER BY sales_2025 DESC;

-- Q12. Which segments beat or missed the budget in the first nine months of 2026?
-- Concepts: JOIN of actual and budget on two keys
-- fact_budget is SIMULATED. See 03_simulated_budget.sql for the assumptions.
SELECT s.segment_name,
       SUM(a.net_sales) AS actual_sales,
       SUM(b.net_sales) AS budget_sales,
       SUM(a.net_sales) - SUM(b.net_sales) AS sales_variance,
       CAST(100.0 * (SUM(a.net_sales) - SUM(b.net_sales)) / SUM(b.net_sales) AS DECIMAL(5,1)) AS sales_variance_pct,
       SUM(a.operating_income) - SUM(b.operating_income) AS operating_income_variance
FROM fact_segment_quarter AS a
JOIN fact_budget AS b ON b.period_id = a.period_id AND b.segment_id = a.segment_id
JOIN dim_segment AS s ON s.segment_id = a.segment_id
WHERE a.period_id BETWEEN 20261 AND 20263
GROUP BY s.segment_name
ORDER BY sales_variance DESC;

-- Q13. Does profit turn into cash, and what is happening to inventory?
-- Concepts: LAG with an offset of 4 (same quarter last year)
SELECT p.period_label,
       c.operating_income,
       c.operating_cash_flow,
       CAST(100.0 * c.operating_cash_flow / c.operating_income AS DECIMAL(6,1)) AS cash_to_profit_pct,
       c.inventories,
       CAST(100.0 * (c.inventories - LAG(c.inventories, 4) OVER (ORDER BY p.period_id))
            / LAG(c.inventories, 4) OVER (ORDER BY p.period_id) AS DECIMAL(6,1)) AS inventory_growth_yoy_pct
FROM fact_company_quarter AS c
JOIN dim_period AS p ON p.period_id = c.period_id
ORDER BY p.period_id;

-- Q14. Which segments need management attention in the latest quarter?
-- Concepts: SELF JOIN with OR
-- A segment is listed if it lost money, or if its sales fell from the same quarter last year.
SELECT s.segment_name,
       cur.operating_income,
       cur.net_sales AS sales_this_year,
       prev.net_sales AS sales_last_year
FROM fact_segment_quarter AS cur
JOIN fact_segment_quarter AS prev ON prev.segment_id = cur.segment_id
                                 AND prev.period_id = cur.period_id - 10
JOIN dim_segment AS s ON s.segment_id = cur.segment_id
WHERE cur.period_id = 20263
  AND (cur.operating_income < 0 OR cur.net_sales < prev.net_sales);
