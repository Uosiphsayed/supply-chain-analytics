-- KPI layer. Every query filters to Include_In_KPI = 'Yes' so the 131
-- negative-quantity rows never leak into a reported number.

-- 1. Headline KPIs
SELECT COUNT(*)                                   AS orders,
       SUM(Total_Revenue)                         AS revenue,
       SUM(Total_Cost)                            AS cost,
       SUM(Total_Profit)                          AS profit,
       CAST(SUM(Total_Profit) / SUM(Total_Revenue) * 100 AS DECIMAL(6,2)) AS margin_pct,
       CAST(AVG(Fulfillment_Rate) * 100 AS DECIMAL(6,2))                  AS avg_fulfillment_pct
FROM Fact_Orders
WHERE Include_In_KPI = 'Yes';

-- 2. Revenue and margin by category
SELECT p.Category_Clean,
       COUNT(*)                     AS orders,
       SUM(f.Total_Revenue)         AS revenue,
       SUM(f.Total_Profit)          AS profit,
       CAST(SUM(f.Total_Profit) / SUM(f.Total_Revenue) * 100 AS DECIMAL(6,2)) AS margin_pct
FROM Fact_Orders f
JOIN Dim_Products p ON p.Product_Key = f.Product_Key
WHERE f.Include_In_KPI = 'Yes'
GROUP BY p.Category_Clean
ORDER BY revenue DESC;

-- 3. Warehouse performance
SELECT w.Warehouse_Name,
       COUNT(*)             AS orders,
       SUM(f.Total_Revenue) AS revenue,
       CAST(AVG(f.Fulfillment_Rate) * 100 AS DECIMAL(6,2)) AS fulfillment_pct
FROM Fact_Orders f
JOIN Dim_Warehouses w ON w.Warehouse_Key = f.Warehouse_Key
WHERE f.Include_In_KPI = 'Yes'
GROUP BY w.Warehouse_Name
ORDER BY revenue DESC;

-- 4. Order status mix
SELECT Order_Status,
       COUNT(*) AS orders,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(6,2)) AS pct_of_orders
FROM Fact_Orders
WHERE Include_In_KPI = 'Yes'
GROUP BY Order_Status
ORDER BY orders DESC;

-- 5. Top suppliers by spend, with rating for context
SELECT s.Supplier_Name, s.Supplier_Rating,
       SUM(f.Total_Cost) AS spend,
       COUNT(*)          AS orders
FROM Fact_Orders f
JOIN Dim_Suppliers s ON s.Supplier_Key = f.Supplier_Key
WHERE f.Include_In_KPI = 'Yes'
GROUP BY s.Supplier_Name, s.Supplier_Rating
ORDER BY spend DESC;

-- 6. Monthly revenue (see the date-reliability caveat in the README)
SELECT FORMAT(Order_Date, 'yyyy-MM') AS month,
       COUNT(*)             AS orders,
       SUM(Total_Revenue)   AS revenue
FROM Fact_Orders
WHERE Include_In_KPI = 'Yes' AND Order_Date IS NOT NULL
GROUP BY FORMAT(Order_Date, 'yyyy-MM')
ORDER BY month;

-- 7. Month-over-month change with a window function
WITH monthly AS (
    SELECT FORMAT(Order_Date, 'yyyy-MM') AS month, SUM(Total_Revenue) AS revenue
    FROM Fact_Orders
    WHERE Include_In_KPI = 'Yes' AND Order_Date IS NOT NULL
    GROUP BY FORMAT(Order_Date, 'yyyy-MM')
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month)                      AS prev_month,
       CAST((revenue - LAG(revenue) OVER (ORDER BY month))
            / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100 AS DECIMAL(8,2)) AS mom_pct
FROM monthly
ORDER BY month;
