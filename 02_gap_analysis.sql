-- ============================================================
-- 02_gap_analysis.sql
-- Identify Data Gaps & Root Causes
-- Author: Purav Soni | Fall 2024
-- ============================================================

-- ── 1. Classify all discrepancy types ────────────────────────
SELECT
    batch_id,
    product_id,
    product_name,
    quantity_deducted,
    quantity_shipped,
    qa_status,
    qty_discrepancy,
    CASE
        WHEN qa_status = 'HOLD'
            THEN 'QA Hold — Pending Release'
        WHEN shipment_id IS NULL AND qa_status != 'HOLD'
            THEN 'Shipment Record Missing'
        WHEN ABS(qty_discrepancy) > 2
            THEN 'Quantity Mismatch (>2 units)'
        WHEN days_inventory_to_ship > 3
            THEN 'Entry Lag — Late System Update'
        ELSE 'OK'
    END                                             AS gap_type
FROM integrated_operations
WHERE shipment_id IS NULL
   OR ABS(qty_discrepancy) > 2
   OR qa_status = 'HOLD'
   OR days_inventory_to_ship > 3;

-- ── 2. Gap type frequency summary ────────────────────────────
WITH classified AS (
    SELECT
        CASE
            WHEN qa_status = 'HOLD'                              THEN 'QA Hold'
            WHEN shipment_id IS NULL AND qa_status != 'HOLD'     THEN 'Shipment Missing'
            WHEN ABS(qty_discrepancy) > 2                        THEN 'Quantity Mismatch'
            WHEN days_inventory_to_ship > 3                      THEN 'Entry Lag'
            ELSE 'OK'
        END AS gap_type
    FROM integrated_operations
)
SELECT
    gap_type,
    COUNT(*)                                        AS occurrences,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct_of_total
FROM classified
GROUP BY gap_type
ORDER BY occurrences DESC;

-- ============================================================
-- 03_reconciliation.sql
-- Final Reconciled View for Operations Reporting
-- Author: Purav Soni | Fall 2024
-- ============================================================

-- ── Final reconciliation status view ─────────────────────────
CREATE VIEW reconciliation_report AS
SELECT
    batch_id,
    product_id,
    product_name,
    inventory_date,
    shipment_date,
    warehouse_location,
    destination_state,
    quantity_deducted,
    quantity_shipped,
    qty_discrepancy,
    qa_status,
    failure_reason,
    carrier,
    CASE
        WHEN qa_status = 'HOLD'                              THEN 'QA Hold — Investigate'
        WHEN shipment_id IS NULL                             THEN 'Shipment Record Missing'
        WHEN ABS(qty_discrepancy) > 2                        THEN 'Quantity Mismatch — Verify'
        WHEN days_inventory_to_ship > 3                      THEN 'Entry Lag — Update SOP'
        ELSE 'Reconciled OK'
    END                                                      AS reconciliation_status,
    CASE
        WHEN qa_status = 'HOLD'                              THEN 'High'
        WHEN shipment_id IS NULL OR ABS(qty_discrepancy) > 2 THEN 'Medium'
        WHEN days_inventory_to_ship > 3                      THEN 'Low'
        ELSE 'None'
    END                                                      AS priority_flag
FROM integrated_operations;

-- ── Summary for management dashboard ─────────────────────────
SELECT
    reconciliation_status,
    priority_flag,
    COUNT(*)                                                 AS record_count,
    SUM(ABS(qty_discrepancy))                                AS total_units_discrepancy
FROM reconciliation_report
GROUP BY reconciliation_status, priority_flag
ORDER BY
    FIELD(priority_flag, 'High', 'Medium', 'Low', 'None');
