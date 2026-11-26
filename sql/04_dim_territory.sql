/* =========================================================
   04 - DimTerritory
   Grain : 1 row per sales territory
   ========================================================= */
USE AdventureWorks2025;
GO

CREATE OR ALTER VIEW bi.DimTerritory AS
SELECT
    TerritoryID        AS TerritoryKey,
    Name               AS Territory,
    CountryRegionCode  AS CountryCode,
    [Group]            AS Region
FROM Sales.SalesTerritory;
GO
