-- SIMULATED BUDGET. Garmin does not publish an internal budget.
-- The yearly totals are real: they are the guidance Garmin published each February.
--   2025: sales $6.80 billion, gross margin 58.7%, operating margin 25.0%
--   2026: sales $7.90 billion, gross margin 58.5%, operating margin 25.5%
-- The split by segment and quarter is our assumption: every segment and quarter keeps its
-- share of last year's sales, and all margins move by the same number of points so that
-- the total matches the guidance.
-- Amounts are in thousands of US dollars. Run 01_create_and_load.sql first.

USE GarminFPA;
GO

DROP TABLE IF EXISTS fact_budget;

CREATE TABLE fact_budget (
    period_id INT NOT NULL REFERENCES dim_period(period_id),
    segment_id INT NOT NULL REFERENCES dim_segment(segment_id),
    net_sales DECIMAL(18,0) NOT NULL,
    gross_profit DECIMAL(18,0) NOT NULL,
    operating_income DECIMAL(18,0) NOT NULL,
    data_type VARCHAR(10) NOT NULL,
    PRIMARY KEY (period_id, segment_id)
);

-- Q4 2026 is not loaded: it has no actual results yet, so it is not in dim_period.
INSERT INTO fact_budget (period_id, segment_id, net_sales, gross_profit, operating_income, data_type) VALUES
(20251, 1, 370288, 210350, 72414, 'SIMULATED'),
(20251, 2, 395450, 262116, 114253, 'SIMULATED'),
(20251, 3, 234181, 175609, 55564, 'SIMULATED'),
(20251, 4, 352841, 193558, 93591, 'SIMULATED'),
(20251, 5, 139277, 24529, -18254, 'SIMULATED'),
(20252, 1, 462632, 264822, 114755, 'SIMULATED'),
(20252, 2, 475016, 306901, 144934, 'SIMULATED'),
(20252, 3, 235691, 174248, 53779, 'SIMULATED'),
(20252, 4, 294761, 159582, 63752, 'SIMULATED'),
(20252, 5, 158949, 26209, -12974, 'SIMULATED'),
(20253, 1, 500950, 305940, 158001, 'SIMULATED'),
(20253, 2, 568620, 387326, 223768, 'SIMULATED'),
(20253, 3, 220980, 166443, 47122, 'SIMULATED'),
(20253, 4, 240000, 132204, 40109, 'SIMULATED'),
(20253, 5, 182188, 35639, -1950, 'SIMULATED'),
(20254, 1, 582393, 333265, 170049, 'SIMULATED'),
(20254, 2, 679657, 454346, 269268, 'SIMULATED'),
(20254, 3, 255800, 192620, 68817, 'SIMULATED'),
(20254, 4, 271334, 156201, 53778, 'SIMULATED'),
(20254, 5, 178991, 29690, -10776, 'SIMULATED'),
(20261, 1, 419474, 239004, 83083, 'SIMULATED'),
(20261, 2, 478105, 306891, 138543, 'SIMULATED'),
(20261, 3, 243268, 182475, 51768, 'SIMULATED'),
(20261, 4, 348293, 199698, 93343, 'SIMULATED'),
(20261, 5, 184624, 32294, -10426, 'SIMULATED'),
(20262, 1, 660112, 396000, 212888, 'SIMULATED'),
(20262, 2, 534650, 352430, 170042, 'SIMULATED'),
(20262, 3, 271891, 201562, 68040, 'SIMULATED'),
(20262, 4, 326294, 178387, 67323, 'SIMULATED'),
(20262, 5, 185524, 30189, -11109, 'SIMULATED'),
(20263, 1, 655302, 394026, 208513, 'SIMULATED'),
(20263, 2, 542546, 358211, 182934, 'SIMULATED'),
(20263, 3, 262164, 196392, 65227, 'SIMULATED'),
(20263, 4, 291123, 160918, 52714, 'SIMULATED'),
(20263, 5, 179730, 26758, -18909, 'SIMULATED');

SELECT COUNT(*) AS fact_budget_rows FROM fact_budget;   -- expected 35
