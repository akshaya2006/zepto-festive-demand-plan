-- Hold-back check: clean baseline weeks 73-84 vs all actual weeks 85-88
WITH baseline AS (
    SELECT sku_id, AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84 AND stockout_days = 0
    GROUP BY sku_id
), actual AS (
    SELECT sku_id, AVG(units_sold) AS actual_units
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
), sku_gaps AS (
    SELECT s.sku_id, s.category,
           (a.actual_units - b.baseline_units) * 100.0 / b.baseline_units AS gap_pct
    FROM baseline b JOIN actual a ON b.sku_id = a.sku_id
    JOIN skus s ON b.sku_id = s.sku_id
)
SELECT category, COUNT(*) AS sku_count, ROUND(AVG(gap_pct), 2) AS avg_gap_pct
FROM sku_gaps GROUP BY category ORDER BY category;
