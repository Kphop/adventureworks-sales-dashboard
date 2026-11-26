/* =========================================================
   05 - FactSales
   Grain : 1 row per sales order line
   Keys  : OrderDate -> DimDate (built in Power BI with DAX)
           ProductKey, CustomerKey, TerritoryKey -> dimensions
   Note  : TotalCost uses the product's CURRENT StandardCost
           (simplification). For historically accurate margins,
           join Production.ProductCostHistory on the date range
           that covers OrderDate.
   ========================================================= */
USE AdventureWorks2025;
GO

CREATE OR ALTER VIEW bi.FactSales AS
SELECT
    d.SalesOrderDetailID                 AS SalesLineKey,
    h.SalesOrderNumber,
    CAST(h.OrderDate AS date)            AS OrderDate,
    h.CustomerID                         AS CustomerKey,
    d.ProductID                          AS ProductKey,
    h.TerritoryID                        AS TerritoryKey,
    CASE WHEN h.OnlineOrderFlag = 1 THEN 'Online' ELSE 'Reseller' END AS SalesChannel,
    d.OrderQty,
    d.UnitPrice,
    d.UnitPriceDiscount,
    d.LineTotal                          AS SalesAmount,
    d.OrderQty * p.StandardCost          AS TotalCost
FROM Sales.SalesOrderDetail d
JOIN Sales.SalesOrderHeader h ON d.SalesOrderID = h.SalesOrderID
JOIN Production.Product     p ON d.ProductID    = p.ProductID;
GO
