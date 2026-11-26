/* =========================================================
   01 - Create reporting schema
   Database : AdventureWorks2025 (SQL Server 2025)
   Purpose  : Separate BI views from the OLTP tables
   ========================================================= */
USE AdventureWorks2025;
GO

IF SCHEMA_ID('bi') IS NULL
    EXEC('CREATE SCHEMA bi');
GO
