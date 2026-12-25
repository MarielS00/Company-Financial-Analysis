-- Garmin financial analysis: database setup (SQL Server)
-- Creates the GarminFPA database, its tables, and loads real reported data.
-- Amounts are in thousands of US dollars. Sources are listed in dim_source.
-- Safe to run again: it rebuilds only the tables of this project.

IF DB_ID('GarminFPA') IS NULL
    CREATE DATABASE GarminFPA;
GO

USE GarminFPA;
GO

DROP TABLE IF EXISTS fact_budget;
DROP TABLE IF EXISTS fact_segment_year;
DROP TABLE IF EXISTS fact_company_year;
DROP TABLE IF EXISTS fact_region_quarter;
DROP TABLE IF EXISTS fact_segment_quarter;
DROP TABLE IF EXISTS fact_company_quarter;
DROP TABLE IF EXISTS dim_source;
DROP TABLE IF EXISTS dim_region;
DROP TABLE IF EXISTS dim_segment;
DROP TABLE IF EXISTS dim_period;
GO

CREATE TABLE dim_period (
    period_id INT NOT NULL PRIMARY KEY,
    fiscal_year INT NOT NULL,
    fiscal_quarter INT NOT NULL,
    period_label VARCHAR(10) NOT NULL,
    period_end_date DATE NOT NULL,
    weeks_in_period INT NOT NULL
);

INSERT INTO dim_period (period_id, fiscal_year, fiscal_quarter, period_label, period_end_date, weeks_in_period) VALUES
(20221, 2022, 1, 'Q1 2022', '20220326', 13),
(20222, 2022, 2, 'Q2 2022', '20220625', 13),
(20223, 2022, 3, 'Q3 2022', '20220924', 13),
(20224, 2022, 4, 'Q4 2022', '20221231', 14),
(20231, 2023, 1, 'Q1 2023', '20230401', 13),
(20232, 2023, 2, 'Q2 2023', '20230701', 13),
(20233, 2023, 3, 'Q3 2023', '20230930', 13),
(20234, 2023, 4, 'Q4 2023', '20231230', 13),
(20241, 2024, 1, 'Q1 2024', '20240330', 13),
(20242, 2024, 2, 'Q2 2024', '20240629', 13),
(20243, 2024, 3, 'Q3 2024', '20240928', 13),
(20244, 2024, 4, 'Q4 2024', '20241228', 13),
(20251, 2025, 1, 'Q1 2025', '20250329', 13),
(20252, 2025, 2, 'Q2 2025', '20250628', 13),
(20253, 2025, 3, 'Q3 2025', '20250927', 13),
(20254, 2025, 4, 'Q4 2025', '20251227', 13),
(20261, 2026, 1, 'Q1 2026', '20260328', 13),
(20262, 2026, 2, 'Q2 2026', '20260627', 13),
(20263, 2026, 3, 'Q3 2026', '20260926', 13);

CREATE TABLE dim_segment (
    segment_id INT NOT NULL PRIMARY KEY,
    segment_name VARCHAR(20) NOT NULL
);

INSERT INTO dim_segment (segment_id, segment_name) VALUES
(1, 'Fitness'),
(2, 'Outdoor'),
(3, 'Aviation'),
(4, 'Marine'),
(5, 'Auto OEM');

CREATE TABLE dim_region (
    region_id INT NOT NULL PRIMARY KEY,
    region_name VARCHAR(20) NOT NULL
);

INSERT INTO dim_region (region_id, region_name) VALUES
(1, 'Americas'),
(2, 'EMEA'),
(3, 'APAC');

CREATE TABLE dim_source (
    source_id INT NOT NULL PRIMARY KEY,
    document VARCHAR(100) NOT NULL,
    url VARCHAR(300) NOT NULL
);

INSERT INTO dim_source (source_id, document, url) VALUES
(1, 'Q1 2023 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017023016875/grmn-ex99_1.htm'),
(2, 'Q2 2023 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017023036763/grmn-ex99_1.htm'),
(3, 'Q3 2023 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017023057112/grmn-ex99_1.htm'),
(4, 'Q4 2023 earnings release', 'https://www8.garmin.com/aboutGarmin/invRelations/reports/2023_Q4_Earnings_Press_Release.pdf'),
(5, 'Q1 2025 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017025060551/grmn-ex99_1.htm'),
(6, 'Q2 2025 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017025099874/grmn-ex99_1.htm'),
(7, 'Q3 2025 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000119312525254600/grmn-ex99_1.htm'),
(8, 'Q4 2025 earnings release', 'https://www8.garmin.com/aboutGarmin/invRelations/reports/2025_Q4_Earnings_Press_Release.pdf'),
(9, 'Q1 2026 earnings release', 'https://www.sec.gov/Archives/edgar/data/0001121788/000119312526188907/grmn-ex99_1.htm'),
(10, 'Q2 2026 earnings release', 'https://www.sec.gov/Archives/edgar/data/0001121788/000119312526322113/grmn-ex99_1.htm'),
(11, 'Q3 2026 earnings release', 'https://www.sec.gov/Archives/edgar/data/0001121788/000119312526435066/grmn-ex99_1.htm'),
(12, 'Q4 2022 earnings release (2021-2022 recast in Appendix A)', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017023003567/grmn-ex99_1.htm'),
(13, 'Q1 2022 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017022006272/grmn-ex99_1.htm'),
(14, 'Q2 2022 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017022013147/grmn-ex99_1.htm'),
(15, 'Q3 2022 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017022020098/grmn-ex99_1.htm'),
(16, 'Q1 2024 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017024050880/grmn-ex99_1.htm'),
(17, 'Q2 2024 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017024088226/grmn-ex99_1.htm'),
(18, 'Q3 2024 earnings release', 'https://www.sec.gov/Archives/edgar/data/1121788/000095017024118579/grmn-ex99_1.htm');

CREATE TABLE fact_company_quarter (
    period_id INT NOT NULL PRIMARY KEY REFERENCES dim_period(period_id),
    net_sales DECIMAL(18,0) NOT NULL,
    cost_of_goods_sold DECIMAL(18,0) NOT NULL,
    gross_profit DECIMAL(18,0) NOT NULL,
    research_development DECIMAL(18,0) NOT NULL,
    sga_incl_advertising DECIMAL(18,0) NOT NULL,
    operating_income DECIMAL(18,0) NOT NULL,
    net_income DECIMAL(18,0) NOT NULL,
    operating_cash_flow DECIMAL(18,0) NOT NULL,
    capital_expenditures DECIMAL(18,0) NOT NULL,
    inventories DECIMAL(18,0) NOT NULL,
    source_id INT NOT NULL REFERENCES dim_source(source_id),
    inventory_source_id INT NOT NULL REFERENCES dim_source(source_id)
);

INSERT INTO fact_company_quarter (period_id, net_sales, cost_of_goods_sold, gross_profit, research_development, sga_incl_advertising, operating_income, net_income, operating_cash_flow, capital_expenditures, inventories, source_id, inventory_source_id) VALUES
(20221, 1172662, 510183, 662479, 209006, 224917, 228556, 211592, 185634, 59715, 1339530, 1, 13),
(20222, 1240833, 512007, 728826, 201518, 234568, 292740, 257873, 79842, 75084, 1454868, 2, 14),
(20223, 1140434, 469935, 670499, 208692, 222434, 239373, 210848, 154118, 50130, 1533271, 3, 15),
(20224, 1306356, 561386, 744970, 215712, 262083, 267175, 293272, 368665, 59358, 1515045, 4, 4),
(20231, 1147424, 494630, 652794, 221485, 234327, 196982, 202327, 279210, 46814, 1478997, 1, 1),
(20232, 1320795, 561353, 759442, 224394, 250693, 284355, 287939, 273702, 52533, 1402225, 2, 2),
(20233, 1277531, 548962, 728569, 221572, 236628, 270369, 257243, 357412, 45530, 1439894, 3, 3),
(20234, 1482501, 618352, 864149, 237245, 286450, 340454, 542125, 465941, 48648, 1345955, 4, 4),
(20241, 1381649, 579510, 802139, 242535, 261194, 298410, 275961, 435305, 33168, 1302230, 5, 16),
(20242, 1506671, 643780, 862891, 243151, 277713, 342027, 300630, 255321, 37157, 1319643, 6, 17),
(20243, 1586022, 634423, 951599, 249162, 264962, 437475, 399111, 257955, 38544, 1505536, 7, 18),
(20244, 1822560, 742634, 1079926, 258752, 305092, 516082, 435734, 483890, 84702, 1473978, 8, 8),
(20251, 1535099, 650554, 884545, 268120, 283601, 332824, 332769, 420788, 40062, 1581952, 5, 5),
(20252, 1814564, 747552, 1067012, 276663, 318054, 472295, 400822, 173171, 45677, 1788020, 6, 6),
(20253, 1770901, 724414, 1046487, 286464, 303220, 456803, 401615, 485616, 60483, 1887930, 7, 7),
(20254, 2124955, 866695, 1258260, 294984, 349122, 614154, 528681, 553785, 124173, 1772257, 8, 8),
(20261, 1753489, 711200, 1042289, 295818, 314806, 431665, 405078, 535988, 66617, 1850282, 9, 9),
(20262, 2022092, 760070, 1262022, 303940, 342574, 615508, 541920, 403556, 127778, 1966061, 10, 10),
(20263, 1986076, 728308, 1257768, 312916, 333204, 611648, 541661, 393855, 100587, 2251741, 11, 11);

CREATE TABLE fact_segment_quarter (
    period_id INT NOT NULL REFERENCES dim_period(period_id),
    segment_id INT NOT NULL REFERENCES dim_segment(segment_id),
    net_sales DECIMAL(18,0) NOT NULL,
    gross_profit DECIMAL(18,0) NOT NULL,
    operating_income DECIMAL(18,0) NOT NULL,
    source_id INT NOT NULL REFERENCES dim_source(source_id),
    PRIMARY KEY (period_id, segment_id)
);

INSERT INTO fact_segment_quarter (period_id, segment_id, net_sales, gross_profit, operating_income, source_id) VALUES
(20221, 1, 220896, 106189, 580, 1),
(20221, 2, 449734, 278455, 152810, 1),
(20221, 3, 174766, 127543, 40127, 1),
(20221, 4, 254069, 128581, 58882, 1),
(20221, 5, 73197, 21711, -23843, 1),
(20222, 1, 272095, 134016, 23462, 2),
(20222, 2, 462243, 290508, 163371, 2),
(20222, 3, 204739, 147931, 61745, 2),
(20222, 4, 242794, 137406, 68619, 2),
(20222, 5, 58962, 18965, -24457, 2),
(20223, 1, 279875, 147716, 40850, 3),
(20223, 2, 406832, 250412, 122947, 3),
(20223, 3, 188043, 137732, 48487, 3),
(20223, 4, 196506, 110747, 44950, 3),
(20223, 5, 69178, 23892, -17861, 3),
(20224, 1, 336553, 164496, 39844, 4),
(20224, 2, 451465, 280031, 134152, 4),
(20224, 3, 225251, 159858, 62829, 4),
(20224, 4, 210614, 114723, 42853, 4),
(20224, 5, 82473, 25862, -12503, 4),
(20231, 1, 244721, 120910, 10578, 1),
(20231, 2, 328662, 204948, 76743, 1),
(20231, 3, 213582, 154454, 57695, 1),
(20231, 4, 278975, 149631, 71908, 1),
(20231, 5, 81484, 22851, -19942, 1),
(20232, 1, 334863, 173163, 54458, 2),
(20232, 2, 448114, 280078, 138255, 2),
(20232, 3, 217454, 160957, 62766, 2),
(20232, 4, 215802, 120344, 46377, 2),
(20232, 5, 104562, 24900, -17501, 2),
(20233, 1, 352976, 190685, 74614, 3),
(20233, 2, 433997, 270774, 136401, 3),
(20233, 3, 198160, 148364, 49269, 3),
(20233, 4, 182248, 95186, 23850, 3),
(20233, 5, 110150, 23560, -13765, 3),
(20234, 1, 412076, 232147, 92550, 4),
(20234, 2, 486378, 317061, 163855, 4),
(20234, 3, 217134, 162214, 56671, 4),
(20234, 4, 239886, 126099, 37294, 4),
(20234, 5, 127027, 26628, -9916, 4),
(20241, 1, 342892, 194802, 68133, 5),
(20241, 2, 366193, 242739, 106950, 5),
(20241, 3, 216855, 162626, 52134, 5),
(20241, 4, 326736, 179252, 87692, 5),
(20241, 5, 128973, 22720, -16499, 5),
(20242, 1, 428404, 245248, 107610, 6),
(20242, 2, 439872, 284214, 135592, 6),
(20242, 3, 218253, 161366, 50485, 6),
(20242, 4, 272953, 147787, 59892, 6),
(20242, 5, 147189, 24276, -11552, 6),
(20243, 1, 463887, 283325, 147768, 7),
(20243, 2, 526551, 358693, 208866, 7),
(20243, 3, 204631, 154138, 44278, 7),
(20243, 4, 222244, 122433, 37839, 7),
(20243, 5, 168709, 33010, -1276, 7),
(20244, 1, 539305, 308632, 159161, 8),
(20244, 2, 629373, 420759, 251322, 8),
(20244, 3, 236875, 178379, 64469, 8),
(20244, 4, 251259, 144655, 50588, 8),
(20244, 5, 165748, 27501, -9458, 8),
(20251, 1, 384722, 220142, 77712, 5),
(20251, 2, 438496, 282536, 128788, 5),
(20251, 3, 223114, 167902, 48356, 5),
(20251, 4, 319438, 183933, 86865, 5),
(20251, 5, 169329, 30032, -8897, 5),
(20252, 1, 605425, 364670, 197630, 6),
(20252, 2, 490357, 324429, 157881, 6),
(20252, 3, 249366, 185472, 63383, 6),
(20252, 4, 299262, 164338, 62921, 6),
(20252, 5, 170154, 28103, -9520, 6),
(20253, 1, 601013, 362849, 193600, 7),
(20253, 2, 497598, 329749, 169734, 7),
(20253, 3, 240445, 180708, 60768, 7),
(20253, 4, 267005, 148238, 49396, 7),
(20253, 5, 164840, 24943, -16695, 7),
(20254, 1, 765839, 454923, 256938, 8),
(20254, 2, 627611, 414517, 233949, 8),
(20254, 3, 274236, 207426, 84720, 8),
(20254, 4, 296911, 153398, 52069, 8),
(20254, 5, 160358, 27996, -13522, 8),
(20261, 1, 546822, 338522, 157620, 9),
(20261, 2, 417530, 277943, 118791, 9),
(20261, 3, 263841, 197309, 70934, 9),
(20261, 4, 355016, 197376, 90757, 9),
(20261, 5, 170280, 31139, -6437, 9),
(20262, 1, 756823, 480723, 277039, 10),
(20262, 2, 482740, 332319, 163583, 10),
(20262, 3, 268749, 201971, 72166, 10),
(20262, 4, 341369, 208964, 99848, 10),
(20262, 5, 172411, 38045, 2872, 10),
(20263, 1, 694328, 434456, 230634, 11),
(20263, 2, 597301, 406731, 233043, 11),
(20263, 3, 252657, 196421, 65835, 11),
(20263, 4, 309878, 198442, 93994, 11),
(20263, 5, 131912, 21718, -11858, 11);

CREATE TABLE fact_region_quarter (
    period_id INT NOT NULL REFERENCES dim_period(period_id),
    region_id INT NOT NULL REFERENCES dim_region(region_id),
    net_sales DECIMAL(18,0) NOT NULL,
    source_id INT NOT NULL REFERENCES dim_source(source_id),
    PRIMARY KEY (period_id, region_id)
);

INSERT INTO fact_region_quarter (period_id, region_id, net_sales, source_id) VALUES
(20221, 1, 570634, 1),
(20221, 2, 397477, 1),
(20221, 3, 204551, 1),
(20222, 1, 646172, 2),
(20222, 2, 412550, 2),
(20222, 3, 182111, 2),
(20223, 1, 563310, 3),
(20223, 2, 382865, 3),
(20223, 3, 194259, 3),
(20224, 1, 648912, 4),
(20224, 2, 440747, 4),
(20224, 3, 216697, 4),
(20231, 1, 611704, 1),
(20231, 2, 355853, 1),
(20231, 3, 179867, 1),
(20232, 1, 641848, 2),
(20232, 2, 457550, 2),
(20232, 3, 221397, 2),
(20233, 1, 628157, 3),
(20233, 2, 439123, 3),
(20233, 3, 210251, 3),
(20234, 1, 732648, 4),
(20234, 2, 523439, 4),
(20234, 3, 226414, 4),
(20241, 1, 716116, 5),
(20241, 2, 463384, 5),
(20241, 3, 202149, 5),
(20242, 1, 740577, 6),
(20242, 2, 542016, 6),
(20242, 3, 224078, 6),
(20243, 1, 724572, 7),
(20243, 2, 612658, 7),
(20243, 3, 248792, 7),
(20244, 1, 854816, 8),
(20244, 2, 701252, 8),
(20244, 3, 266492, 8),
(20251, 1, 745733, 5),
(20251, 2, 568953, 5),
(20251, 3, 220413, 5),
(20252, 1, 878014, 6),
(20252, 2, 677402, 6),
(20252, 3, 259148, 6),
(20253, 1, 795624, 7),
(20253, 2, 692557, 7),
(20253, 3, 282720, 7),
(20254, 1, 1034565, 8),
(20254, 2, 802668, 8),
(20254, 3, 287722, 8),
(20261, 1, 821629, 9),
(20261, 2, 656844, 9),
(20261, 3, 275016, 9),
(20262, 1, 979390, 10),
(20262, 2, 766069, 10),
(20262, 3, 276633, 10),
(20263, 1, 913081, 11),
(20263, 2, 778021, 11),
(20263, 3, 294974, 11);

CREATE TABLE fact_company_year (
    fiscal_year INT NOT NULL PRIMARY KEY,
    period_end_date DATE NOT NULL,
    weeks_in_year INT NOT NULL,
    net_sales DECIMAL(18,0) NOT NULL,
    gross_profit DECIMAL(18,0) NOT NULL,
    research_development DECIMAL(18,0) NOT NULL,
    sga_incl_advertising DECIMAL(18,0) NOT NULL,
    operating_income DECIMAL(18,0) NOT NULL,
    net_income DECIMAL(18,0) NOT NULL,
    operating_cash_flow DECIMAL(18,0) NOT NULL,
    capital_expenditures DECIMAL(18,0) NOT NULL,
    inventories DECIMAL(18,0) NOT NULL,
    source_id INT NOT NULL REFERENCES dim_source(source_id)
);

INSERT INTO fact_company_year (fiscal_year, period_end_date, weeks_in_year, net_sales, gross_profit, research_development, sga_incl_advertising, operating_income, net_income, operating_cash_flow, capital_expenditures, inventories, source_id) VALUES
(2021, '20211225', 52, 4982795, 2890459, 778750, 893089, 1218620, 1082200, 1012427, 307645, 1227609, 12),
(2022, '20221231', 53, 4860286, 2806775, 834927, 944003, 1027845, 973585, 788259, 244286, 1515045, 4),
(2023, '20231230', 52, 5228252, 3004955, 904696, 1008099, 1092160, 1289636, 1376265, 193524, 1345955, 4),
(2024, '20241228', 52, 6296903, 3696555, 993601, 1108960, 1593994, 1411436, 1432471, 193571, 1473978, 8),
(2025, '20251227', 52, 7245519, 4256303, 1126231, 1253996, 1876076, 1663887, 1633359, 270446, 1772257, 8);

CREATE TABLE fact_segment_year (
    fiscal_year INT NOT NULL REFERENCES fact_company_year(fiscal_year),
    segment_id INT NOT NULL REFERENCES dim_segment(segment_id),
    net_sales DECIMAL(18,0) NOT NULL,
    gross_profit DECIMAL(18,0) NOT NULL,
    operating_income DECIMAL(18,0) NOT NULL,
    source_id INT NOT NULL REFERENCES dim_source(source_id),
    PRIMARY KEY (fiscal_year, segment_id)
);

INSERT INTO fact_segment_year (fiscal_year, segment_id, net_sales, gross_profit, operating_income, source_id) VALUES
(2021, 1, 1533788, 813325, 359201, 12),
(2021, 2, 1606664, 988662, 524469, 12),
(2021, 3, 712468, 519821, 193188, 12),
(2021, 4, 875151, 495310, 249781, 12),
(2021, 5, 254724, 73341, -108019, 12),
(2022, 1, 1109419, 552417, 104738, 4),
(2022, 2, 1770275, 1099408, 573281, 4),
(2022, 3, 792799, 573063, 213186, 4),
(2022, 4, 903983, 491457, 215304, 4),
(2022, 5, 283810, 90430, -78664, 4),
(2023, 1, 1344637, 716906, 232201, 4),
(2023, 2, 1697151, 1072861, 515254, 4),
(2023, 3, 846329, 625988, 226400, 4),
(2023, 4, 916911, 491261, 179429, 4),
(2023, 5, 423224, 97939, -61124, 4),
(2024, 1, 1774487, 1032007, 482672, 8),
(2024, 2, 1961990, 1306405, 702730, 8),
(2024, 3, 876614, 656509, 211367, 8),
(2024, 4, 1073192, 594127, 236010, 8),
(2024, 5, 610620, 107507, -38785, 8),
(2025, 1, 2357000, 1402585, 725881, 8),
(2025, 2, 2054061, 1351230, 690352, 8),
(2025, 3, 987161, 741507, 257227, 8),
(2025, 4, 1182615, 649907, 251250, 8),
(2025, 5, 664682, 111074, -48634, 8);
GO

-- Load check: the expected number of rows is written next to each query
SELECT COUNT(*) AS dim_period_rows FROM dim_period;   -- expected 19
SELECT COUNT(*) AS dim_segment_rows FROM dim_segment;   -- expected 5
SELECT COUNT(*) AS dim_region_rows FROM dim_region;   -- expected 3
SELECT COUNT(*) AS dim_source_rows FROM dim_source;   -- expected 18
SELECT COUNT(*) AS fact_company_quarter_rows FROM fact_company_quarter;   -- expected 19
SELECT COUNT(*) AS fact_segment_quarter_rows FROM fact_segment_quarter;   -- expected 95
SELECT COUNT(*) AS fact_region_quarter_rows FROM fact_region_quarter;   -- expected 57
SELECT COUNT(*) AS fact_company_year_rows FROM fact_company_year;   -- expected 5
SELECT COUNT(*) AS fact_segment_year_rows FROM fact_segment_year;   -- expected 25
