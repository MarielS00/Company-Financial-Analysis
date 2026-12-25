-- My own query on the GarminFPA database (SQL Server)
-- Run 01_create_and_load.sql first. Real reported data, in thousands of US dollars.

USE GarminFPA;
GO

-- How much did Garmin sell in each region in 2025, from the largest region to the smallest?
select dr.region_name, sum(frq.net_sales) as sales
from fact_region_quarter as frq inner join dim_region as dr
on frq.region_id = dr.region_id inner join dim_period as dp
on dp.period_id = frq.period_id
where dp.fiscal_year = 2025
group by dr.region_name
order by sales desc;

-- Conclusion: Americas is the most important region, with about 48% of 2025 sales.
