# Supply Chain Performance & Fulfillment Analytics

A star-schema data model built from a raw, inconsistent supply-chain order export: 25,000 orders, four dimension tables, a fact table with a documented quality layer, and a KPI dashboard on top.

![Dashboard](images/dashboard.png)

## The problem

The source export was a single flat order file where the same order could appear more than once with a different final status, quantities were sometimes negative, shipping cost was sometimes missing, and ship dates could fall *before* order dates. A manager reading a KPI off that file would be reading a number nobody could defend.

The project answers one question: **what does this supply chain actually earn and fulfil, once the data is fit to report on?**

## The model

| Table | Grain | Rows | Keys |
|---|---|---|---|
| `Fact_Orders` | one row per order line | 25,000 | `Order_ID` |
| `Dim_Products` | one row per product | 50 | `Product_Key` |
| `Dim_Suppliers` | one row per supplier | 10 | `Supplier_Key` |
| `Dim_Warehouses` | one row per warehouse | 4 | `Warehouse_Key` |
| `Dim_Locations` | one row per customer location | 20 | `Customer_Location_Key` |

The fact table carries the measures (`Quantity_Ordered`, `Quantity_Received`, `Quantity_Delivered`, `Unit_Cost`, `Selling_Price`, `Shipping_Cost`, `Total_Revenue`, `Total_Cost`, `Total_Profit`, `Fulfillment_Rate`) and, importantly, a set of **quality flags** so a bad row is excluded or explained rather than silently deleted:

| Flag | Values found | What it means |
|---|---|---|
| `Include_In_KPI` | 24,869 Yes / 131 No | negative-quantity rows excluded from KPI totals |
| `Quantity_Quality_Flag` | 131 negative | order lines with impossible quantities |
| `Shipping_Cost_Quality` | 750 missing | cost left out rather than imputed |
| `Date_Logic_Quality` | 3,893 ship-before-order, 1,948 delivery-before-ship | impossible date sequences, kept but flagged |
| `Duplicate_Manual_Review` | 36 duplicates with conflicting statuses | first occurrence kept, conflict recorded |
| `Order_Date_Reliability` | all 25,000 | source formula truncates the day to one digit — dates are month-accurate only |

That last flag matters: it is why the monthly trend below is bumpy, and why this model should not be used for day-level seasonality.

## Results (KPI rows only)

| Metric | Value |
|---|---|
| Revenue | 4.76B EGP |
| Cost of goods | 3.17B EGP |
| Net profit | 1.59B EGP |
| Profit margin | 33.3% |
| Orders | 24,869 |
| Average fulfillment rate | 96.2% |
| Status mix | Pending 28%, Delayed 27%, Completed 27%, Cancelled 18% |

**What the numbers say**

- **Category is not the lever.** All five categories sit between 33.2% and 33.6% margin. Revenue differs (Electronics 1.44B vs Apparel 656M) but profitability per category does not, so mix is a growth question, not a margin one.
- **Warehouses are balanced.** Revenue per warehouse lands within 1.20B–1.18B and fulfillment is within a point across all four. There is no single underperforming site to fix.
- **Supplier spend is flat.** The top ten suppliers each absorb 303M–332M. There is no concentration risk and no obvious renegotiation target — this is a portfolio, not a dependency.
- **The real problem is operational, not commercial.** 18% cancelled and 27% delayed means roughly 45% of orders do not complete as planned, against a 96% fulfillment rate on what does ship. That gap is the finding worth acting on.
- **The date field cannot support trend analysis.** Gaps and spikes (32 orders in Dec 2025, 2,498 in Jan 2026) follow the source's day-truncation bug, not demand.

## Files

```
data/     fact_orders.csv + 4 dimension tables (exported from the workbook)
sql/      01_star_schema.sql  — DDL for the star schema
          02_kpi_queries.sql  — revenue, margin, fulfillment, status mix, top suppliers
          03_data_quality.sql — the checks that produced the flag columns
excel/    JOE_ELSAYED_data_model.xlsx — the original workbook (model + pivot dashboard)
images/   dashboard.png — KPI render built from the model
          excel_dashboard_original.png — the workbook's own pivot dashboard
```

## Notes on the images

`excel_dashboard_original.png` is a render of the workbook's `dash 2` sheet, after these fixes:

- the pivot grand-total row (`Total Result`) and the `(empty)` row were removed from the chart source ranges, so the warehouse and supplier charts show the four real warehouses and five real suppliers instead of being flattened by a 4.76B total;
- the value axes on those two charts were pinned to zero;
- the monthly chart's source range pointed at an empty pivot block, which is why it used to render as a flat line at zero. It now reads a monthly aggregation written to `calc!L60:M83` and shows 23 real months;
- the title typos were corrected (`TOTSL REVENUE`, `Revenue By Order Statues`).

`dashboard.png` is a separate, cleaner render of the same measures built with matplotlib from `Fact_Orders`. The Excel slicer controls do not render outside Excel, so the panel on the right is empty in the screenshot; inside Excel those slicers are live.

## How to reproduce

```bash
# the CSVs are exports of the workbook's *_FINAL sheets
python3 - <<'PY'
import pandas as pd
f = pd.read_csv('data/fact_orders.csv')
kpi = f[f.Include_In_KPI == 'Yes']
print(kpi.Total_Revenue.sum(), kpi.Total_Profit.sum(), len(kpi))
PY
```

Built with Excel (model, pivots), SQL (schema and KPI queries) and Python/pandas (verification and the dashboard render).
