/* =========================================================
   02 - DimProduct
   Grain : 1 row per product
   Joins Product + Subcategory + Category into one dimension
   ========================================================= */
USE AdventureWorks2025;
GO

CREATE OR ALTER VIEW bi.DimProduct AS
SELECT
    p.ProductID                          AS ProductKey,
    p.Name                               AS ProductName,
    p.ProductNumber,
    ISNULL(p.Color, 'N/A')               AS Color,
    ISNULL(ps.Name, 'No Subcategory')    AS Subcategory,
    ISNULL(pc.Name, 'No Category')       AS Category,
    p.StandardCost,
    p.ListPrice
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory ps ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory   pc ON ps.ProductCategoryID   = pc.ProductCategoryID;
GO
