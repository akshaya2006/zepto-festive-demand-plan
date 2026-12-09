-- Before index: run the EXPLAIN statement and retain its plan as a comment.
-- Expected: SCAN weekly_sales
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- After index: run the same EXPLAIN statement and retain its plan as a comment.
-- Expected: SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

-- sku_id is frequently used to filter weekly_sales and is selective enough to
-- locate matching SKU rows through the index instead of scanning the whole table.

-- Recorded plan before index: [(2, 0, 0, 'SCAN weekly_sales')]
-- Recorded plan after index: [(3, 0, 0, 'SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)')]
