-- (a) Baseline-and-uplift plan. Export this result to sku_plan.csv without edits.
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0
    GROUP BY sku_id
), festive AS (
    SELECT sku_id, AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0
    GROUP BY sku_id
), sku_uplift AS (
    SELECT p.sku_id, f.festive_avg / p.pre_festive_avg AS sku_uplift
    FROM pre_festive p JOIN festive f ON p.sku_id = f.sku_id
), category_uplift AS (
    SELECT s.category, AVG(u.sku_uplift) AS category_uplift
    FROM sku_uplift u JOIN skus s ON u.sku_id = s.sku_id
    GROUP BY s.category
), current_baseline AS (
    SELECT sku_id, COUNT(*) AS clean_weeks, AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.sku_id, s.sku_name, s.category, b.clean_weeks,
       ROUND(b.baseline_units, 2) AS baseline_units,
       ROUND(c.category_uplift, 4) AS category_uplift,
       ROUND(b.baseline_units * c.category_uplift, 0) AS planned_weekly_units,
       o.committed_weekly_units
FROM current_baseline b
JOIN skus s ON b.sku_id = s.sku_id
JOIN category_uplift c ON s.category = c.category
JOIN committed_orders o ON s.sku_id = o.sku_id
ORDER BY s.sku_id;

-- (b) Export clean Focus-List rows for weeks 77-88 to focus_weeks.csv.
WITH festive_totals AS (
    SELECT s.sku_id, s.category, SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
), ranked AS (
    SELECT sku_id, category,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC) AS category_rank
    FROM festive_totals
), focus AS (SELECT sku_id FROM ranked WHERE category_rank <= 2)
SELECT ws.week_no, ws.sku_id, s.sku_name, s.category, ws.units_sold
FROM weekly_sales ws JOIN focus f ON ws.sku_id = f.sku_id
JOIN skus s ON ws.sku_id = s.sku_id
WHERE ws.week_no BETWEEN 77 AND 88 AND ws.stockout_days = 0
ORDER BY ws.sku_id, ws.week_no;

-- (c) Sensitivity: category uplift with every row included (no clean-week filters).
-- All-weeks uplifts are lower because stock-out weeks have suppressed recorded units.
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 GROUP BY sku_id
), festive AS (
    SELECT sku_id, AVG(units_sold) AS festive_avg
    FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 GROUP BY sku_id
), sku_uplift AS (
    SELECT p.sku_id, f.festive_avg / p.pre_festive_avg AS sku_uplift
    FROM pre_festive p JOIN festive f ON p.sku_id = f.sku_id
)
SELECT s.category, ROUND(AVG(u.sku_uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift u JOIN skus s ON u.sku_id = s.sku_id
GROUP BY s.category ORDER BY s.category;

-- Clean-week category uplifts vs all-weeks sensitivity (category order alphabetic):
-- Dry Fruits & Gifting: clean=2.0771; all-weeks=2.0073. Stock-out weeks reduce observed units, so unfiltered ratios are lower.
-- Pooja & Decor: clean=3.0651; all-weeks=2.8552. Stock-out weeks reduce observed units, so unfiltered ratios are lower.
-- Snacks & Beverages: clean=1.4270; all-weeks=1.3723. Stock-out weeks reduce observed units, so unfiltered ratios are lower.
-- Sweets & Mithai: clean=2.4028; all-weeks=2.2939. Stock-out weeks reduce observed units, so unfiltered ratios are lower.
