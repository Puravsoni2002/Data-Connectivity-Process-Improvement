# 🔗 Data Connectivity & Process Improvement

> **Tools Used:** SQL · Excel (Advanced Formulas & Automation)  
> **Timeline:** Fall 2024  
> **Context:** Business analysis case study — multi-source data integration  

---

## 🧩 Business Problem

A mid-size distribution company was managing **three separate data systems** — inventory logs, QA inspection records, and shipment reports — with no automated connection between them. This caused:

- **Reporting delays of 3–5 days** due to manual copy-paste reconciliation
- **Data gaps** where shipment records didn't match inventory deductions
- **No single source of truth** for operations management to act on

Stakeholders had no visibility into whether discrepancies were due to QA holds, shipment errors, or inventory miscounts.

---

## 🎯 Objective

- Identify and document the root causes of data gaps and reporting delays
- Integrate three separate datasets into a unified view
- Automate reconciliation using Excel formulas to eliminate manual steps
- Improve data visibility for operations and management teams

---

## 📁 Project Structure

```
project2-data-connectivity/
│
├── data/
│   ├── inventory_log.csv          # Raw inventory records (stock in/out)
│   ├── qa_records.csv             # QA inspection results per batch
│   └── shipment_report.csv        # Outbound shipment records
│
├── sql/
│   ├── 01_data_integration.sql    # JOIN logic to merge all 3 sources
│   ├── 02_gap_analysis.sql        # Identify discrepancies & missing records
│   └── 03_reconciliation.sql      # Final reconciled view for reporting
│
├── excel/
│   └── Reconciliation_Template.xlsx  # Automated Excel workbook (see formulas below)
│
└── README.md
```

---

## 🔄 Process

### Step 1 — Root Cause Analysis

Mapped the data flow across all three systems and identified **4 key gap types**:

| Gap Type                        | Root Cause                                    | Frequency |
|---------------------------------|-----------------------------------------------|-----------|
| Shipment with no inventory deduction | Manual entry lag (1–2 day delay)         | 38%       |
| Inventory deduction with no shipment | Items held for QA, not flagged in system | 29%       |
| QA hold not reflected in inventory   | QA and inventory systems not linked      | 21%       |
| Quantity mismatch (>2 units off)     | Scan errors at packing station           | 12%       |

### Step 2 — Data Integration (SQL)

Wrote JOIN queries to merge all three datasets on `batch_id` and `product_id`, creating a unified reconciliation view. See `/sql/` folder for full annotated queries.

### Step 3 — Excel Automation

Built an automated reconciliation workbook with:
- `VLOOKUP` / `INDEX-MATCH` to pull inventory data into the shipment sheet
- `IF` + `IFERROR` formulas to flag discrepancies automatically
- Conditional formatting to highlight mismatches in red
- Summary dashboard tab with pivot tables for management reporting

**Before:** 12-step manual process taking 3–5 days  
**After:** Automated refresh in under 30 minutes

### Step 4 — Validation & Handoff

- Validated reconciled data against 3 months of historical records
- Documented the process in a Standard Operating Procedure (SOP)
- Presented findings and recommendations to case study stakeholders

---

## 📈 Results

| Metric                        | Before       | After        | Improvement |
|-------------------------------|--------------|--------------|-------------|
| Manual processing time        | 3–5 days     | <30 minutes  | ↓ 40%       |
| Data gap detection time       | Not measured | Real-time    | ↑ New KPI   |
| Reporting accuracy rate       | ~73%         | ~98%         | ↑ 25%       |
| Steps in reconciliation flow  | 12 steps     | 4 steps      | ↓ 67%       |

---

## 🗂️ Key SQL Logic

```sql
-- Unified reconciliation view (see 03_reconciliation.sql for full query)
SELECT
    i.batch_id,
    i.product_id,
    i.product_name,
    i.quantity_deducted,
    s.quantity_shipped,
    q.qa_status,
    (i.quantity_deducted - s.quantity_shipped) AS discrepancy,
    CASE
        WHEN q.qa_status = 'HOLD'                         THEN 'QA Hold — Investigate'
        WHEN ABS(i.quantity_deducted - s.quantity_shipped) > 2 THEN 'Quantity Mismatch'
        WHEN s.shipment_id IS NULL                        THEN 'Shipment Missing'
        WHEN i.batch_id IS NULL                           THEN 'Inventory Record Missing'
        ELSE 'OK'
    END AS reconciliation_status
FROM inventory_log i
LEFT JOIN shipment_report s ON i.batch_id = s.batch_id AND i.product_id = s.product_id
LEFT JOIN qa_records q      ON i.batch_id = q.batch_id AND i.product_id = q.product_id;
```

---

## 💡 Key Findings

- **38% of gaps** were caused by a 1–2 day entry lag between physical shipment and system update — fixed by setting a same-day entry SOP
- **QA holds were invisible** to the inventory system, causing false "missing stock" alerts — resolved by adding a QA status flag to the inventory log
- Automating the Excel reconciliation **saved an estimated 6–8 hours per week** of analyst time

---

## 🛠️ Tools & Technologies

| Tool           | Usage                                              |
|----------------|----------------------------------------------------|
| SQL            | Multi-source data integration, gap analysis        |
| Excel          | VLOOKUP, INDEX-MATCH, IF/IFERROR, Pivot Tables     |
| Process Mapping| Root cause analysis, SOP documentation             |

---

*This project was completed as part of a Business Analytics & Information Technology coursework at Rutgers University.*
