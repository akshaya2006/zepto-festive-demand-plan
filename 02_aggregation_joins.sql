-- (a) INNER JOIN, aggregation, GROUP BY, HAVING
SELECT s.category,
       SUM(ws.units_sold) AS total_units,
       SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;

-- (b) LEFT JOIN: count joined weekly-sales rows, preserving the no-history SKU
SELECT s.sku_id, s.sku_name, COUNT(ws.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY sku_weeks ASC, s.sku_id;

-- (c) Stock-out incidence by season, using two CTEs
WITH totals AS (
    SELECT c.season, COUNT(*) AS total_sku_weeks
    FROM weekly_sales ws JOIN calendar_weeks c ON ws.week_no = c.week_no
    GROUP BY c.season
), affected AS (
    SELECT c.season, COUNT(*) AS affected_sku_weeks
    FROM weekly_sales ws JOIN calendar_weeks c ON ws.week_no = c.week_no
    WHERE ws.stockout_days > 0
    GROUP BY c.season
)
SELECT t.season, t.total_sku_weeks, COALESCE(a.affected_sku_weeks, 0) AS affected_sku_weeks,
       ROUND(COALESCE(a.affected_sku_weeks, 0) * 100.0 / t.total_sku_weeks, 2) AS incidence_pct
FROM totals t LEFT JOIN affected a ON t.season = a.season
ORDER BY t.season;
