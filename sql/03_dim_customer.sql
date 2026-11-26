/* =========================================================
   03 - DimCustomer
   Grain : 1 row per customer
   Splits customers into Individual (person) and Store (reseller)
   ========================================================= */
USE AdventureWorks2025;
GO

CREATE OR ALTER VIEW bi.DimCustomer AS
SELECT
    c.CustomerID AS CustomerKey,
    CASE WHEN c.StoreID IS NOT NULL THEN 'Store' ELSE 'Individual' END AS CustomerType,
    COALESCE(s.Name, CONCAT(pp.FirstName, ' ', pp.LastName))       AS CustomerName
FROM Sales.Customer c
LEFT JOIN Person.Person pp ON c.PersonID = pp.BusinessEntityID
LEFT JOIN Sales.Store   s  ON c.StoreID  = s.BusinessEntityID;
GO
