/* ==============================================================================
   PROJECT: BlinkIT Grocery Sales & Inventory Data Analytics
   DIALECT: Microsoft SQL Server (T-SQL)
   AUTHOR : Senior Data Analyst & DevOps Engineer
   PURPOSE: End-to-end data pipeline script covering DDL creation, data 
            standardization, executive KPI calculation, multi-dimensional 
            aggregations, and advanced analytical window functions.
   ============================================================================== */

-- ==============================================================================
-- 1. DATABASE SETUP & DDL SCHEMA DEFINITION
-- ==============================================================================

-- Create database if not exists
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BlinkIT_DB')
BEGIN
    CREATE DATABASE BlinkIT_DB;
END;
GO

USE BlinkIT_DB;
GO

-- Drop table if already exists for idempotency
IF OBJECT_ID(N'dbo.BlinkIT_Grocery_Data', N'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.BlinkIT_Grocery_Data;
END;
GO

-- Create primary table structure
CREATE TABLE dbo.BlinkIT_Grocery_Data (
    Item_Fat_Content            VARCHAR(50)     NOT NULL,
    Item_Identifier             VARCHAR(50)     NOT NULL,
    Item_Type                   VARCHAR(100)    NOT NULL,
    Outlet_Establishment_Year   INT             NOT NULL,
    Outlet_Identifier           VARCHAR(50)     NOT NULL,
    Outlet_Location_Type        VARCHAR(50)     NOT NULL,
    Outlet_Size                 VARCHAR(50)     NULL,
    Outlet_Type                 VARCHAR(100)    NOT NULL,
    Item_Visibility             DECIMAL(12, 6)  NOT NULL,
    Item_Weight                 DECIMAL(10, 2)  NULL,
    Total_Sales                 DECIMAL(12, 4)  NOT NULL,
    Rating                      DECIMAL(3, 1)   NOT NULL
);
GO

/*
-- DATA INGESTION VIA BULK INSERT (Template)
-- Adjust data path to your local environment if bulk loading directly into SQL Server:
BULK INSERT dbo.BlinkIT_Grocery_Data
FROM 'C:\path\to\blinkit\data\BlinkIT Grocery Data.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);
GO
*/

-- ==============================================================================
-- 2. DATA PROFILING, CLEANING & STANDARDIZATION
-- ==============================================================================

-- 2.1 Check distinct Item Fat Content values before cleaning
SELECT 
    Item_Fat_Content, 
    COUNT(*) AS Record_Count
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Item_Fat_Content
ORDER BY Record_Count DESC;
GO

-- 2.2 Standardize Item Fat Content variations ('LF', 'low fat', 'reg')
UPDATE dbo.BlinkIT_Grocery_Data
SET Item_Fat_Content = CASE 
    WHEN Item_Fat_Content IN ('LF', 'low fat') THEN 'Low Fat'
    WHEN Item_Fat_Content = 'reg' THEN 'Regular'
    ELSE Item_Fat_Content
END;
GO

-- 2.3 Verify standardized values
SELECT 
    Item_Fat_Content, 
    COUNT(*) AS Record_Count
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Item_Fat_Content;
GO

-- 2.4 Handle NULL values in Outlet_Size
UPDATE dbo.BlinkIT_Grocery_Data
SET Outlet_Size = 'Unknown'
WHERE Outlet_Size IS NULL OR LTRIM(RTRIM(Outlet_Size)) = '';
GO


-- ==============================================================================
-- 3. EXECUTIVE BUSINESS KPIS (PRIMARY METRICS)
-- ==============================================================================

SELECT 
    CAST(SUM(Total_Sales) AS DECIMAL(14, 2))                AS Total_Sales_USD,
    CAST(SUM(Total_Sales) / 1000000.0 AS DECIMAL(10, 2))    AS Total_Sales_Millions_USD,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2))                AS Avg_Sales_Per_Item_USD,
    COUNT(*)                                                AS Total_Items_Sold,
    CAST(AVG(Rating) AS DECIMAL(3, 2))                      AS Avg_Customer_Rating
FROM dbo.BlinkIT_Grocery_Data;
GO


-- ==============================================================================
-- 4. CATEGORICAL & DIMENSIONAL SALES BREAKDOWNS
-- ==============================================================================

-- 4.1 Sales Breakdown by Fat Content
SELECT 
    Item_Fat_Content,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
    COUNT(*) AS Total_Items,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales,
    CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(5, 2)) AS Sales_Percentage
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Item_Fat_Content
ORDER BY Total_Sales DESC;
GO

-- 4.2 Sales Performance by Item Type (Product Category)
SELECT 
    Item_Type,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
    COUNT(*) AS Total_Items,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales,
    CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(5, 2)) AS Sales_Percentage
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Item_Type
ORDER BY Total_Sales DESC;
GO

-- 4.3 Sales Distribution by Outlet Location Tier
SELECT 
    Outlet_Location_Type,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
    COUNT(*) AS Total_Items,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales,
    CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(5, 2)) AS Sales_Percentage
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Outlet_Location_Type
ORDER BY Total_Sales DESC;
GO

-- 4.4 Sales by Outlet Size (High, Medium, Small, Unknown)
SELECT 
    Outlet_Size,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
    COUNT(*) AS Total_Items,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales,
    CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(5, 2)) AS Sales_Percentage
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Outlet_Size
ORDER BY Total_Sales DESC;
GO

-- 4.5 Sales by Outlet Type (Format Analysis)
SELECT 
    Outlet_Type,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
    COUNT(*) AS Total_Items,
    CAST(AVG(Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales,
    CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(5, 2)) AS Sales_Percentage
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC;
GO

-- 4.6 Multi-Dimensional Matrix: Fat Content by Outlet Location Type
SELECT 
    Outlet_Location_Type,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Low Fat' THEN Total_Sales ELSE 0 END) AS DECIMAL(12, 2)) AS Low_Fat_Sales,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Regular' THEN Total_Sales ELSE 0 END) AS DECIMAL(12, 2)) AS Regular_Sales,
    CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales
FROM dbo.BlinkIT_Grocery_Data
GROUP BY Outlet_Location_Type
ORDER BY Total_Sales DESC;
GO


-- ==============================================================================
-- 5. HISTORICAL ESTABLISHMENT & TEMPORAL GROWTH
-- ==============================================================================

-- 5.1 Sales by Outlet Establishment Year with Year-over-Year Growth
WITH Yearly_Sales AS (
    SELECT 
        Outlet_Establishment_Year,
        CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Yearly_Total_Sales,
        COUNT(*) AS Total_Items_Sold,
        COUNT(DISTINCT Outlet_Identifier) AS Active_Outlets
    FROM dbo.BlinkIT_Grocery_Data
    GROUP BY Outlet_Establishment_Year
)
SELECT 
    Outlet_Establishment_Year,
    Yearly_Total_Sales,
    Total_Items_Sold,
    Active_Outlets,
    LAG(Yearly_Total_Sales, 1) OVER (ORDER BY Outlet_Establishment_Year) AS Prev_Year_Sales,
    CAST(
        (Yearly_Total_Sales - LAG(Yearly_Total_Sales, 1) OVER (ORDER BY Outlet_Establishment_Year)) 
        * 100.0 / NULLIF(LAG(Yearly_Total_Sales, 1) OVER (ORDER BY Outlet_Establishment_Year), 0)
        AS DECIMAL(5, 2)
    ) AS YoY_Growth_Pct
FROM Yearly_Sales
ORDER BY Outlet_Establishment_Year ASC;
GO


-- ==============================================================================
-- 6. ADVANCED ANALYTICAL QUERIES (WINDOW FUNCTIONS & CTEs)
-- ==============================================================================

-- 6.1 Product Category Ranking by Revenue using DENSE_RANK and Running Cumulative Revenue
WITH Category_Sales AS (
    SELECT 
        Item_Type,
        CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Sales,
        COUNT(*) AS Total_Items
    FROM dbo.BlinkIT_Grocery_Data
    GROUP BY Item_Type
)
SELECT 
    DENSE_RANK() OVER (ORDER BY Total_Sales DESC) AS Revenue_Rank,
    Item_Type,
    Total_Sales,
    Total_Items,
    CAST((Total_Sales * 100.0 / SUM(Total_Sales) OVER ()) AS DECIMAL(5, 2)) AS Revenue_Share_Pct,
    CAST(SUM(Total_Sales) OVER (ORDER BY Total_Sales DESC) AS DECIMAL(14, 2)) AS Cumulative_Revenue
FROM Category_Sales
ORDER BY Revenue_Rank;
GO

-- 6.2 Top 3 Individual Outlets within each Location Tier
WITH Ranked_Outlets AS (
    SELECT 
        Outlet_Location_Type,
        Outlet_Identifier,
        Outlet_Type,
        Outlet_Establishment_Year,
        CAST(SUM(Total_Sales) AS DECIMAL(12, 2)) AS Total_Revenue,
        COUNT(*) AS Items_Cataloged,
        ROW_NUMBER() OVER (
            PARTITION BY Outlet_Location_Type 
            ORDER BY SUM(Total_Sales) DESC
        ) AS Tier_Rank
    FROM dbo.BlinkIT_Grocery_Data
    GROUP BY Outlet_Location_Type, Outlet_Identifier, Outlet_Type, Outlet_Establishment_Year
)
SELECT 
    Tier_Rank,
    Outlet_Location_Type,
    Outlet_Identifier,
    Outlet_Type,
    Outlet_Establishment_Year,
    Total_Revenue,
    Items_Cataloged
FROM Ranked_Outlets
WHERE Tier_Rank <= 3
ORDER BY Outlet_Location_Type, Tier_Rank;
GO

-- 6.3 Product Visibility vs Sales Performance Quad-Analysis
-- Identifies products with High Shelf Space (above avg visibility) but Low Sales (below avg sales)
WITH Benchmark_Metrics AS (
    SELECT 
        AVG(Item_Visibility) AS Benchmark_Avg_Visibility,
        AVG(Total_Sales)     AS Benchmark_Avg_Sales
    FROM dbo.BlinkIT_Grocery_Data
)
SELECT 
    b.Item_Type,
    COUNT(*) AS Low_Conversion_Items_Count,
    CAST(AVG(b.Item_Visibility) AS DECIMAL(10, 4)) AS Avg_Visibility,
    CAST(AVG(b.Total_Sales) AS DECIMAL(10, 2)) AS Avg_Sales
FROM dbo.BlinkIT_Grocery_Data b
CROSS JOIN Benchmark_Metrics m
WHERE b.Item_Visibility > m.Benchmark_Avg_Visibility
  AND b.Total_Sales < m.Benchmark_Avg_Sales
GROUP BY b.Item_Type
ORDER BY Low_Conversion_Items_Count DESC;
GO
