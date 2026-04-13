-- ============================================================
-- 01_data_integration.sql
-- Multi-Source Data Integration: Inventory + QA + Shipments
-- Author: Purav Soni | Fall 2024
-- ============================================================

-- ── 1. Preview all three source tables ───────────────────────
SELECT 'inventory_log'    AS source, COUNT(*) AS rows FROM inventory_log
UNION ALL
SELECT 'qa_records'       AS source, COUNT(*) AS rows FROM qa_records
UNION ALL
SELECT 'shipment_report'  AS source, COUNT(*) AS rows FROM shipment_report;

-- ── 2. Check join key coverage before merging ─────────────────
-- How many inventory batch_ids exist in shipments?
SELECT
    COUNT(DISTINCT i.batch_id)                          AS inventory_batches,
    COUNT(DISTINCT s.batch_id)                          AS shipment_batches,
    COUNT(DISTINCT CASE WHEN s.batch_id IS NOT NULL
        THEN i.batch_id END)                            AS matched_batches,
    COUNT(DISTINCT CASE WHEN s.batch_id IS NULL
        THEN i.batch_id END)                            AS unmatched_in_shipments
FROM inventory_log i
LEFT JOIN shipment_report s
    ON i.batch_id = s.batch_id AND i.product_id = s.product_id;

-- ── 3. Full integrated dataset ───────────────────────────────
CREATE TABLE integrated_operations AS
SELECT
    i.batch_id,
    i.log_date                                          AS inventory_date,
    i.product_id,
    i.product_name,
    i.warehouse_location,
    i.quantity_deducted,
    i.deducted_by,

    s.shipment_id,
    s.shipment_date,
    s.carrier,
    s.destination_state,
    s.quantity_shipped,
    s.shipment_status,

    q.inspection_date,
    q.inspector_id,
    q.qa_status,
    q.failure_reason,

    -- Derived fields
    DATEDIFF(s.shipment_date, i.log_date)               AS days_inventory_to_ship,
    (i.quantity_deducted - COALESCE(s.quantity_shipped, 0)) AS qty_discrepancy
FROM inventory_log i
LEFT JOIN shipment_report s
    ON i.batch_id = s.batch_id
    AND i.product_id = s.product_id
LEFT JOIN qa_records q
    ON i.batch_id = q.batch_id
    AND i.product_id = q.product_id;

SELECT COUNT(*) AS integrated_rows FROM integrated_operations;
