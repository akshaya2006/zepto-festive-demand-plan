import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

rows = fetch_rows("""SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no""")

def clean_values(rows, sku_id, first_week, last_week):
    return [r["units_sold"] for r in rows
            if r["sku_id"] == sku_id
            and first_week <= r["week_no"] <= last_week
            and r["stockout_days"] == 0]

def mean_of(values):
    return sum(values) / len(values) if values else None

sku_ids = []
sku_categories = {}
for row in rows:
    if row["sku_id"] not in sku_categories:
        sku_ids.append(row["sku_id"])
        sku_categories[row["sku_id"]] = row["category"]

sql_baselines = fetch_rows("""SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0
GROUP BY sku_id""")
sql_baselines = {r["sku_id"]: r["b"] for r in sql_baselines}
failures = 0
lines = []
for sku_id in sorted(sku_ids):
    values = clean_values(rows, sku_id, 77, 88)
    py_baseline = round(mean_of(values), 2)
    sql_baseline = sql_baselines[sku_id]
    if py_baseline == sql_baseline:
        result = "OK"
    else:
        result = "MISMATCH"
        failures += 1
    lines.append(f"SKU {sku_id} | clean weeks {len(values)} | baseline {py_baseline:.2f} | SQL {sql_baseline:.2f} | {result}")

season_counts = {}
for row in rows:
    season = row["season"]
    if season not in season_counts:
        season_counts[season] = {"total": 0, "affected": 0}
    season_counts[season]["total"] += 1
    if row["stockout_days"] > 0:
        season_counts[season]["affected"] += 1
for season in sorted(season_counts):
    counts = season_counts[season]
    incidence = round(counts["affected"] * 100.0 / counts["total"], 2)
    expected = {"Festive": 22.5, "Regular": 6.01}[season]
    if incidence == expected:
        pass
    else:
        failures += 1
    lines.append(f"{season} | stock-out incidence {incidence}%")

category_uplifts = {}
for sku_id in sku_ids:
    pre_values = clean_values(rows, sku_id, 25, 36)
    festive_values = clean_values(rows, sku_id, 37, 40)
    if pre_values and festive_values:
        uplift = mean_of(festive_values) / mean_of(pre_values)
        category = sku_categories[sku_id]
        if category not in category_uplifts:
            category_uplifts[category] = []
        category_uplifts[category].append(uplift)
python_uplifts = {}
for category, uplifts in category_uplifts.items():
    python_uplifts[category] = sum(uplifts) / len(uplifts)
sql_uplifts = fetch_rows("""WITH bp AS (
    SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0 GROUP BY sku_id
), fp AS (
    SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0 GROUP BY sku_id
)
SELECT s.category, AVG(fp.a / bp.a) AS u
FROM skus s JOIN bp ON s.sku_id = bp.sku_id
JOIN fp ON s.sku_id = fp.sku_id GROUP BY s.category""")
sql_uplifts = {r["category"]: r["u"] for r in sql_uplifts}
for category in sorted(python_uplifts):
    py_uplift = python_uplifts[category]
    sql_uplift = sql_uplifts[category]
    if abs(py_uplift - sql_uplift) < 0.0001:
        result = "OK"
    else:
        result = "MISMATCH"
        failures += 1
    lines.append(f"{category} | uplift {py_uplift:.4f} | SQL {sql_uplift:.4f} | {result}")

if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")
print("\n".join(lines))
