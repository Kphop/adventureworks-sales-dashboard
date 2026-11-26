# AdventureWorks Sales Performance Dashboard

**Power BI · MS SQL Server · DAX · Star Schema Data Modeling**

An end-to-end BI project: a normalized OLTP sales database is turned into a star schema with SQL views. It is then modeled in Power BI with DAX and presented as a 3-page interactive dashboard that answers real business questions.

![Executive Overview](images/page1_overview.png)

---

## Business Questions

| Page | Question |
| --- | --- |
| 1. Executive Overview | Are sales and profit growing compared with last year? |
| 2. Product Analysis | Which products make money, and which have low margins? |
| 3. Customer & Territory | Where do we sell best, and which customer group matters most? |

## Tech Stack

| Layer | Tool |
| --- | --- |
| Source database | Microsoft SQL Server 2025 – AdventureWorks2025 (OLTP sample) |
| Transformation | T-SQL views (`bi` schema) |
| Data model & measures | Power BI Desktop, DAX |
| Visualization | Power BI report (3 pages, custom theme) |

## Pipeline

```
AdventureWorks2025 (OLTP, normalized)
        │  T-SQL views
        ▼
bi schema: 1 fact + 3 dimensions
        │  Import mode
        ▼
Power BI model (+ DAX date table) ──► DAX measures ──► 3-page dashboard
```

## Data Model (Star Schema)

```mermaid
erDiagram
    DimDate      ||--o{ FactSales : "Date = OrderDate"
    DimProduct   ||--o{ FactSales : ProductKey
    DimCustomer  ||--o{ FactSales : CustomerKey
    DimTerritory ||--o{ FactSales : TerritoryKey

    FactSales {
        int SalesLineKey
        date OrderDate
        int ProductKey
        int CustomerKey
        int TerritoryKey
        string SalesChannel
        decimal SalesAmount
        decimal TotalCost
        int OrderQty
    }
    DimProduct {
        int ProductKey
        string ProductName
        string Subcategory
        string Category
    }
    DimCustomer {
        int CustomerKey
        string CustomerType
        string CustomerName
    }
    DimTerritory {
        int TerritoryKey
        string Territory
        string CountryCode
        string Region
    }
    DimDate {
        date Date
        int Year
        string Quarter
        string Month
    }
```

- **Fact grain:** one row per sales order line
- **Relationships:** many-to-one, single direction (dimension filters fact)
- **DimDate** is a DAX calculated table, marked as the date table for time intelligence

![Model view](images/model_view.png)

## DAX Measures

| Group | Measures |
| --- | --- |
| Core | Total Sales, Total Cost, Gross Profit, Gross Margin %, Order Count, Avg Order Value, Customer Count |
| Time intelligence | Sales YTD, Sales LY, Sales YoY % |
| CALCULATE / ranking | Online Sales %, Product Rank |
| Dynamic title | Territory Title |

The full code is in [`dax/measures.dax`](dax/measures.dax).

## Dashboard

| Page 2 – Product Analysis | Page 3 – Customer & Territory |
| --- | --- |
| ![Product](images/page2_product.png) | ![Customer & Territory](images/page3_customer_territory.png) |

Features: synced slicers (Year, Region, Sales Channel), page navigation buttons, drill-down (Category → Subcategory), Top N filter, conditional formatting (data bars, heatmap), and a custom color theme.

## Key Insights (2024)

- **Sales grew 38% YoY to $43.7M**, and every month beat the prior year. Sales peaked in June–July (~$5M/month).
- **Resellers drive 75% of revenue** ($32.9M), while Online contributes 25% ($10.8M).
- **Bikes generate ~83% of sales.** Mountain-200 models fill the top 6 products with 17–22% margins, while several Road and Touring models earn close to zero.
- **Accessories have the highest margins (~50%+)** but small volume. This is a cross-sell opportunity.
- **North America accounts for 67% of sales.** Southwest is the #1 territory ($9.1M).
- **Europe is the fastest-growing region:** about 2.7× growth from 2023 to 2024.
- **~600 store customers outspend ~10,600 individuals.** Average order value is $21K vs $1K.

## Data Validation

Report totals were checked against the source database ([`sql/06_validation.sql`](sql/06_validation.sql)):

- `SUM(SalesAmount)` in `bi.FactSales` = `SUM(LineTotal)` in `Sales.SalesOrderDetail` = **$109,846,381.40** (all years), matching the Power BI report
- Row counts match (fact grain = order line)
- No orphan keys between fact and dimensions

## Limitations & Next Steps

- `TotalCost` uses each product's **current** standard cost. Historical margins may differ. Next step: join `Production.ProductCostHistory` by date range.
- The latest year in the dataset may be partial. Check with the date-coverage query in `06_validation.sql`.
- Possible extensions: automate refresh with an ETL tool (e.g. Pentaho Data Integration) and schedule notifications with Power Automate.

## How to Reproduce

1. Install **SQL Server 2025** (Developer/Evaluation), **SSMS**, and **Power BI Desktop** (Windows).
2. Restore `AdventureWorks2025.bak` from [Microsoft's AdventureWorks samples](https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure).
3. Run the scripts in `sql/` in order (`01` → `06`).
4. Open `SalesDashboard.pbix`, go to **Transform data → Data source settings**, and point it to your server (`localhost`). Then refresh.
5. Optional: apply `theme/AW_Sales_Theme.json` via **View → Themes → Browse for themes**.

## Repository Structure

```
adventureworks-sales-dashboard/
├── README.md
├── SalesDashboard.pbix
├── SalesDashboard.pdf
├── sql/
│   ├── 01_create_schema.sql
│   ├── 02_dim_product.sql
│   ├── 03_dim_customer.sql
│   ├── 04_dim_territory.sql
│   ├── 05_fact_sales.sql
│   └── 06_validation.sql
├── dax/
│   └── measures.dax
├── theme/
│   └── AW_Sales_Theme.json
└── images/
    ├── model_view.png
    ├── page1_overview.png
    ├── page2_product.png
    └── page3_customer_territory.png
```

## Author

**Wetphisit Nantasanee** · B.Sc. Computer Science, Chulalongkorn University
wetphisit.nan@gmail.com
