-- The checks behind the quality-flag columns. Run these before trusting any KPI.

-- 1. Rows excluded from KPI totals
SELECT Quantity_Quality_Flag, Include_In_KPI, COUNT(*) AS rows
FROM Fact_Orders
GROUP BY Quantity_Quality_Flag, Include_In_KPI;

-- 2. Missing shipping cost
SELECT Shipping_Cost_Quality, COUNT(*) AS rows
FROM Fact_Orders
GROUP BY Shipping_Cost_Quality;

-- 3. Impossible date sequences
SELECT Date_Logic_Quality, COUNT(*) AS rows
FROM Fact_Orders
GROUP BY Date_Logic_Quality
ORDER BY rows DESC;

-- 4. Orders that appear more than once with conflicting statuses
SELECT Order_ID, COUNT(DISTINCT Order_Status) AS statuses
FROM Fact_Orders
GROUP BY Order_ID
HAVING COUNT(DISTINCT Order_Status) > 1;

-- 5. Range sanity on the measures
SELECT MIN(Quantity_Ordered) AS min_qty, MAX(Quantity_Ordered) AS max_qty,
       MIN(Total_Revenue)    AS min_rev, MAX(Total_Revenue)    AS max_rev,
       MIN(Fulfillment_Rate) AS min_ful, MAX(Fulfillment_Rate) AS max_ful
FROM Fact_Orders;

-- 6. Referential integrity: facts with no matching dimension row
SELECT COUNT(*) AS orphan_products FROM Fact_Orders f
LEFT JOIN Dim_Products p ON p.Product_Key = f.Product_Key WHERE p.Product_Key IS NULL;

-- 7. Fulfillment rate outside 0-1
SELECT COUNT(*) AS bad_fulfillment FROM Fact_Orders
WHERE Fulfillment_Rate < 0 OR Fulfillment_Rate > 1;
