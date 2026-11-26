/* =========================================================
   06 - Validation checks
   Run after creating all views. Compare results with the
   numbers shown in the Power BI report.
   ========================================================= */
USE AdventureWorks2025;
GO

-- 1) All BI views exist (expect 4 rows)
SELECT name AS ViewName
FROM sys.views
WHERE SCHEMA_NAME(schema_id) = 'bi';

-- 2) Sales total in the view must equal the source table
SELECT SUM(SalesAmount) AS ViewTotal   FROM bi.FactSales;
SELECT SUM(LineTotal)   AS SourceTotal FROM Sales.SalesOrderDetail;

-- 3) Row count must match (fact grain = order line)
SELECT COUNT(*) AS ViewRows   FROM bi.FactSales;
SELECT COUNT(*) AS SourceRows FROM Sales.SalesOrderDetail;

-- 4) Orphan keys: every fact key must exist in its dimension (expect 0 each)
SELECT COUNT(*) AS OrphanProducts
FROM bi.FactSales f
LEFT JOIN bi.DimProduct d ON f.ProductKey = d.ProductKey
WHERE d.ProductKey IS NULL;

SELECT COUNT(*) AS OrphanCustomers
FROM bi.FactSales f
LEFT JOIN bi.DimCustomer d ON f.CustomerKey = d.CustomerKey
WHERE d.CustomerKey IS NULL;

SELECT COUNT(*) AS OrphanTerritories
FROM bi.FactSales f
LEFT JOIN bi.DimTerritory d ON f.TerritoryKey = d.TerritoryKey
WHERE d.TerritoryKey IS NULL;

-- 5) Order / customer counts to compare with Power BI cards
SELECT COUNT(DISTINCT SalesOrderID) AS Orders,
       COUNT(DISTINCT CustomerID)   AS Customers
FROM Sales.SalesOrderHeader;

-- 6) Date coverage (check whether the last year is complete)
SELECT MIN(OrderDate) AS FirstOrder, MAX(OrderDate) AS LastOrder
FROM bi.FactSales;
