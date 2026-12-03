
-- ============================================================
-- 1. Create Database
-- ============================================================

CREATE DATABASE AdventureWorkSalesDB;



-- ============================================================
-- 2. Select the Database
-- ============================================================

USE AdventureWorkSalesDB;

-- Verify which database is currently selected
SELECT DATABASE();


-- Q1.============================================================
-- 3. View Sample Records
-- Purpose: Check the first 10 rows of the sales table
-- ============================================================

SELECT *
FROM FactInternetSales
LIMIT 10;


-- ============================================================
-- 4. Check Table Structure and Data Types
-- Purpose: View column names, data types, NULL settings, etc.
-- ============================================================

DESCRIBE FactInternetSales;


-- ============================================================
-- 5. Check OrderDate Values
-- Purpose: Understand the format and frequency of OrderDate
-- ============================================================

SELECT
    OrderDate,
    COUNT(*) AS count
FROM FactInternetSales
GROUP BY OrderDate
LIMIT 20;


-- ============================================================
-- 6. View One Sample Record
-- Purpose: Quickly inspect the structure and values of one row
-- ============================================================

SELECT *
FROM FactInternetSales
LIMIT 1;


-- ============================================================
-- 7. Check NULL Values in OrderDate
-- Purpose: Identify missing OrderDate values
-- ============================================================

SELECT COUNT(*) AS OrderDate_Null
FROM FactInternetSales
WHERE OrderDate IS NULL;


-- ============================================================
-- 8. Convert OrderDate from Text to DATE Format
-- Purpose: Check whether DD-MM-YYYY values can be converted
--          into MySQL DATE format
-- ============================================================

SELECT
    STR_TO_DATE(OrderDate, '%d-%m-%y') AS ConvertedDate
FROM FactInternetSales
LIMIT 10;


-- ============================================================
-- 9. Check Total Rows and Unique Order-Line Combinations
-- Purpose: Get total record count and check uniqueness
-- ============================================================

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(
        DISTINCT CONCAT(
            'SalesOrderNumber',
            '-',
            'SalesOrderLineNumber'
        )
    ) AS Unique_Rows
FROM FactInternetSales;


-- ============================================================
-- 10. Display All Column Names and Data Types
-- Purpose: Detailed verification of table structure
-- ============================================================

SHOW COLUMNS FROM FactInternetSales;


-- ============================================================
-- 11. Check Duplicate Sales Order Lines
-- Purpose: Identify duplicate combinations of
--          SalesOrderNumber + SalesOrderLineNumber
-- ============================================================

SELECT
    SalesOrderNumber,
    SalesOrderLineNumber,
    COUNT(*) AS cnt
FROM FactInternetSales
GROUP BY
    SalesOrderNumber,
    SalesOrderLineNumber
HAVING COUNT(*) > 1;


-- ============================================================
-- 12. Check NULL Values in Important Columns
-- Purpose: Identify missing values in key sales fields
-- ============================================================

SELECT
    SUM(ProductKey IS NULL) AS ProductKey_NULL,
    SUM(OrderDateKey IS NULL) AS OrderDateKey_NULL,
    SUM(CustomerKey IS NULL) AS CustomerKey_NULL,
    SUM(OrderQuantity IS NULL) AS OrderQuantity_NULL,
    SUM(UnitPrice IS NULL) AS UnitPrice_NULL,
    SUM(SalesAmount IS NULL) AS SalesAmount_NULL
FROM FactInternetSales;


-- ============================================================
-- 13. Check Minimum Values
-- Purpose: Identify possible negative or invalid values
--          in important numeric columns
-- ============================================================

SELECT
    MIN(OrderQuantity) AS Min_OrderQuantity,
    MIN(UnitPrice) AS Min_UnitPrice,
    MIN(SalesAmount) AS Min_SalesAmount
FROM FactInternetSales;


-- ============================================================
-- 14. Check Maximum Values
-- Purpose: Understand the maximum range of important
--          numeric columns
-- ============================================================

SELECT
    MAX(OrderQuantity) AS Max_OrderQuantity,
    MAX(UnitPrice) AS Max_UnitPrice,
    MAX(SalesAmount) AS Max_SalesAmount
FROM FactInternetSales;
-----------------------------------------------------------------------------------------------------------
-- Display all available tables
-----------------------------------------------------------------------------------------------------------------------
SHOW TABLES;

-- ======================================================================================================================
-- Check MySQL secure file import location
-- ==========================================================================================================================
SHOW GLOBAL VARIABLES LIKE 'secure_file_priv';

-- =========================================================================================================================
-- Create new table with the same structure as Fact Internet 
-- =======================================================================================================================
CREATE TABLE fact_internet_salesnew
LIKE factinternetsales;

-- ======================================================================================================================
-- Import Fact Internet Sales New CSV data
-- ====================================================================================================================
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Fact_Internet_Sales_New.csv'
INTO TABLE fact_internet_salesnew
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- ======================================================================================================================
-- Check total number of imported records
-- ====================================================================================================================
SELECT COUNT(*) AS Total_Rows
FROM fact_internet_salesnew;

-- ==================================================================================================================
-- Check NULL values in important columns
-- ================================================================================================================
SELECT
    SUM(ProductKey IS NULL) AS ProductKey_NULL,
    SUM(OrderDateKey IS NULL) AS OrderDateKey_NULL,
    SUM(CustomerKey IS NULL) AS CustomerKey_NULL,
    SUM(OrderQuantity IS NULL) AS OrderQuantity_NULL,
    SUM(UnitPrice IS NULL) AS UnitPrice_NULL,
    SUM(SalesAmount IS NULL) AS SalesAmount_NULL
FROM fact_internet_salesnew;

-- ==============================================================================================================================
-- Check duplicate Sales Order records
-- ====================================================================================================================
SELECT
    SalesOrderNumber,
    SalesOrderLineNumber,
    COUNT(*) AS cnt
FROM fact_internet_salesnew
GROUP BY SalesOrderNumber, SalesOrderLineNumber
HAVING COUNT(*) > 1;

-- ===============================================================================================================
-- Check minimum and maximum values
-- =============================================================================================================
SELECT
    MIN(OrderQuantity) AS Min_OrderQuantity,
    MAX(OrderQuantity) AS Max_OrderQuantity,
    MIN(UnitPrice) AS Min_UnitPrice,
    MAX(UnitPrice) AS Max_UnitPrice,
    MIN(SalesAmount) AS Min_SalesAmount,
    MAX(SalesAmount) AS Max_SalesAmount
FROM fact_internet_salesnew;

-- ===============================================================================================================
-- Check table structure
-- ===========================================================================================================
DESCRIBE fact_internet_salesnew;

-- ================================================================================================================
-- Check date format
-- ==============================================================================================================
SELECT
    STR_TO_DATE(OrderDate, '%d-%m-%Y'),
    STR_TO_DATE(DueDate, '%d-%m-%Y'),
    STR_TO_DATE(ShipDate, '%d-%m-%Y')
FROM fact_internet_salesnew
LIMIT 5;

-- ==================================================================================================================
-- Convert Excel serial numbers into proper dates
-- =============================================================================================================
SELECT
    DATE_ADD('1899-12-30', INTERVAL OrderDate DAY) AS OrderDate,
    DATE_ADD('1899-12-30', INTERVAL DueDate DAY) AS DueDate,
    DATE_ADD('1899-12-30', INTERVAL ShipDate DAY) AS ShipDate
FROM fact_internet_salesnew
LIMIT 10;

-- =====================================================
-- Union Fact Internet Sales and Fact Internet Sales New
-- ==========================================================
SELECT *
FROM factinternetsales

UNION ALL

SELECT *
FROM fact_internet_salesnew;

-- ======================================================================================================================
-- Create a combined table containing both Fact Internet Sales tables
-- ======================================================================================================================
CREATE TABLE sales_union AS
SELECT *
FROM factinternetsales

UNION ALL

SELECT *
FROM fact_internet_salesnew;

-- =========================================
-- CHECK TOTAL ROWS IN COMBINED SALES TABLE
-- =========================================

SELECT COUNT(*) AS Total_Rows
FROM sales_union;


-- =========================================
-- DISPLAY ALL TABLES
-- =========================================

SHOW TABLES;


-- =========================================
-- CREATE DIMPRODUCT TABLE
-- =========================================

CREATE TABLE DimProduct (
    ProductKey INT,
    `Unit price` DOUBLE,
    ProductAlternateKey VARCHAR(50),
    ProductSubcategoryKey INT,
    WeightUnitMeasureCode VARCHAR(10),
    SizeUnitMeasureCode VARCHAR(10),
    EnglishProductName VARCHAR(255),
    SpanishProductName VARCHAR(255),
    FrenchProductName VARCHAR(255),
    StandardCost DOUBLE,
    FinishedGoodsFlag VARCHAR(10),
    Color VARCHAR(50),
    SafetyStockLevel INT,
    ReorderPoint INT,
    ListPrice DOUBLE,
    Size VARCHAR(50),
    SizeRange VARCHAR(50),
    Weight DOUBLE,
    DaysToManufacture INT,
    ProductLine VARCHAR(50),
    DealerPrice DOUBLE,
    Class VARCHAR(50),
    Style VARCHAR(50),
    ModelName VARCHAR(255),
    EnglishDescription TEXT,
    FrenchDescription TEXT,
    ChineseDescription TEXT,
    ArabicDescription TEXT,
    HebrewDescription TEXT,
    ThaiDescription TEXT,
    GermanDescription TEXT,
    JapaneseDescription TEXT,
    TurkishDescription TEXT,
    StartDate VARCHAR(20),
    EndDate VARCHAR(20),
    Status VARCHAR(50)
);


-- =========================================
-- IMPORT DIMPRODUCT CSV DATA
-- =========================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimProduct_UTF8.csv'
INTO TABLE DimProduct
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- =========================================
-- VIEW IMPORTED PRODUCT DATA
-- =========================================

SELECT *
FROM DimProduct
LIMIT 5;


-- =========================================
-- CHECK TOTAL NUMBER OF PRODUCTS
-- =========================================

SELECT COUNT(*) AS Total_Products
FROM DimProduct;


-- =========================================
-- CHECK IMPORTANT PRODUCT COLUMNS
-- =========================================

SELECT
    ProductKey,
    EnglishProductName,
    StandardCost,
    ListPrice
FROM DimProduct
LIMIT 10;


-- =========================================
-- LOOKUP PRODUCT NAME USING PRODUCTKEY
-- =========================================

SELECT
    s.ProductKey,
    p.EnglishProductName AS ProductName
FROM sales_union s
LEFT JOIN DimProduct p
    ON s.ProductKey = p.ProductKey
LIMIT 10;

-- ===============================================
-- create table DimCustomer
-- ==================================================
CREATE TABLE DimCustomer (
    CustomerKey INT,
    GeographyKey INT,
    CustomerAlternateKey VARCHAR(50),
    Title VARCHAR(20),
    FirstName VARCHAR(100),
    MiddleName VARCHAR(100),
    LastName VARCHAR(100),
    NameStyle VARCHAR(20),
    BirthDate VARCHAR(30),
    MaritalStatus VARCHAR(20),
    Suffix VARCHAR(20),
    Gender VARCHAR(20),
    EmailAddress VARCHAR(255),
    YearlyIncome DOUBLE,
    TotalChildren INT,
    NumberChildrenAtHome INT,
    EnglishEducation VARCHAR(100),
    SpanishEducation VARCHAR(100),
    FrenchEducation VARCHAR(100),
    EnglishOccupation VARCHAR(100),
    SpanishOccupation VARCHAR(100),
    FrenchOccupation VARCHAR(100),
    HouseOwnerFlag VARCHAR(20),
    NumberCarsOwned INT,
    AddressLine1 VARCHAR(255),
    AddressLine2 VARCHAR(255),
    Phone VARCHAR(50),
    DateFirstPurchase VARCHAR(30),
    CommuteDistance VARCHAR(50)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimCustomer_UTF8.csv'
INTO TABLE DimCustomer
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS Total_Customers
FROM DimCustomer;

SELECT
    s.CustomerKey,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName
FROM sales_union s
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LIMIT 10;

SELECT
    ProductKey,
    EnglishProductName,
    `Unit price`,
    ListPrice
FROM DimProduct
WHERE `Unit price` IS NOT NULL
   OR ListPrice IS NOT NULL
LIMIT 10;

DESCRIBE sales_union;
-- ==================================================
-- ADD PRODUCT NAME AND CUSTOMER FULL NAME COLUMNS
-- ================================================
ALTER TABLE sales_union
ADD COLUMN ProductName VARCHAR(255),
ADD COLUMN CustomerFullName VARCHAR(255);
-- ==========================
SET SQL_SAFE_UPDATES = 0;
-- ===================================
-- LOOKUP PRODUCT NAME USING PRODUCTKEY
-- =========================================
UPDATE sales_union s
LEFT JOIN DimProduct p
    ON s.ProductKey = p.ProductKey
SET s.ProductName = p.EnglishProductName;

SELECT COUNT(*) AS Total_Rows
FROM sales_union;
-- =============================================
-- CREATE PRODUCT LOOKUP TABLE
-- ===========================================
CREATE TABLE ProductLookup AS
SELECT
    ProductKey,
    EnglishProductName AS ProductName
FROM DimProduct;
-- ==================================================
-- CHECK PRODUCT LOOKUP DATA
-- =============================================
SELECT *
FROM ProductLookup
LIMIT 10;
-- =================================================
-- UPDATE PRODUCT NAME USING PRODUCTKEY
-- =================================================
UPDATE sales_union s
JOIN ProductLookup p
    ON s.ProductKey = p.ProductKey
SET s.ProductName = p.ProductName
WHERE s.ProductKey IS NOT NULL;
-- =======================================================
-- CHECK PRODUCT NAME USING SQL JOIN
-- ======================================================
SELECT
    s.ProductKey,
    p.ProductName
FROM sales_union s
LEFT JOIN ProductLookup p
    ON s.ProductKey = p.ProductKey
LIMIT 10;
-- ===========================================
-- CHECK CUSTOMER FULL NAME USING CUSTOMERKEY
-- ============================================
SELECT
    s.CustomerKey,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName
FROM sales_union s
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LIMIT 10;
-- ============================================
-- CREATE DATE FIELD FROM ORDERDATEKEY
-- ============================================
SELECT
    OrderDateKey,
    STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d') AS Date
FROM sales_union
LIMIT 10;
-- =============================================
-- CREATE YEAR FIELD FROM ORDERDATEKEY
-- ===============================================
SELECT
    OrderDateKey,
    YEAR(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Year
FROM sales_union
LIMIT 10;
-- ====================================================
-- CREATE MONTH NUMBER FIELD FROM ORDERDATEKEY
-- ======================================================
SELECT
    OrderDateKey,
    MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS MonthNo
FROM sales_union
LIMIT 10;
-- ====================================================
-- CREATE MONTH FULL NAME FIELD FROM ORDERDATEKEY
-- =======================================================
SELECT
    OrderDateKey,
    MONTHNAME(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS MonthFullName
FROM sales_union
LIMIT 10;
-- ========================================
-- CHECK IF DIMDATE TABLE EXISTS
-- ============================================
SHOW TABLES;
-- =================================
-- CREATE DIMDATE TABLE
-- =====================================
CREATE TABLE DimDate (
    DateKey INT,
    FullDateAlternateKey VARCHAR(20),
    DayNumberOfWeek INT,
    EnglishDayNameOfWeek VARCHAR(20),
    SpanishDayNameOfWeek VARCHAR(20),
    FrenchDayNameOfWeek VARCHAR(20),
    DayNumberOfMonth INT,
    DayNumberOfYear INT,
    WeekNumberOfYear INT,
    EnglishMonthName VARCHAR(20),
    SpanishMonthName VARCHAR(20),
    FrenchMonthName VARCHAR(20),
    MonthNumberOfYear INT,
    CalendarQuarter INT,
    CalendarYear INT,
    CalendarSemester INT,
    FiscalQuarter INT,
    FiscalYear INT,
    FiscalSemester INT
);

-- IMPORT DIMDATE CSV DATA
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimDate.csv'
INTO TABLE DimDate
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
-- ==========================================
-- CHECK DIMDATE ROW COUNT
-- ======================================
SELECT COUNT(*) AS Total_Rows
FROM DimDate;
-- ===========================================
-- LOOKUP DATE DETAILS FROM DIMDATE
-- =======================================
SELECT
    s.OrderDateKey,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    d.FiscalQuarter AS FinancialQuarter,
    d.FiscalYear
FROM sales_union s
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey
LIMIT 10;
-- ===========================================
-- CHECK FISCAL MONTH LOGIC FROM DIMDATE
-- ==================================
SELECT
    DateKey,
    FullDateAlternateKey AS Date,
    FiscalYear,
    FiscalQuarter,
    MonthNumberOfYear AS CalendarMonth
FROM DimDate
WHERE DateKey IN (20120401, 20120701, 20121001, 20130101)
ORDER BY DateKey;
-- ============================================
-- VERIFY FINANCIAL MONTH LOGIC
-- ====================================================
SELECT
    DateKey,
    EnglishMonthName,
    MonthNumberOfYear,
    FiscalQuarter,
    CASE
        WHEN MonthNumberOfYear >= 7 THEN MonthNumberOfYear - 6
        ELSE MonthNumberOfYear + 6
    END AS FinancialMonth
FROM DimDate
WHERE DateKey IN (20120701, 20120801, 20120901, 20121001, 20130101, 20130601)
ORDER BY DateKey;
-- ==========================================
-- VERIFY ALL REQUIRED DATE FIELDS FROM DIMDATE
SELECT
    s.OrderDateKey,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    CASE
        WHEN d.MonthNumberOfYear >= 7 THEN d.MonthNumberOfYear - 6
        ELSE d.MonthNumberOfYear + 6
    END AS FinancialMonth,
    d.FiscalQuarter AS FinancialQuarter
FROM sales_union s
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey
LIMIT 10;

-- CREATE FINAL SALES VIEW WITH DATE AND CUSTOMER DETAILS
CREATE OR REPLACE VIEW vw_sales_dashboard AS
SELECT
    s.*,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName_Lookup,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    CASE
        WHEN d.MonthNumberOfYear >= 7 THEN d.MonthNumberOfYear - 6
        ELSE d.MonthNumberOfYear + 6
    END AS FinancialMonth,
    d.FiscalQuarter AS FinancialQuarter
FROM sales_union s
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey;
 -- =======================================================   
-- VERIFY FINAL SALES VIEW
-- ====================================================
SELECT
    ProductKey,
    ProductName,
    CustomerKey,
    CustomerFullName_Lookup,
    Date,
    Year,
    MonthNo,
    MonthFullName,
    Quarter,
    YearMonth,
    WeekdayNo,
    WeekdayName,
    FinancialMonth,
    FinancialQuarter
FROM vw_sales_dashboard
LIMIT 10;

-- CREATE DIMSALESTERRITORY TABLE

CREATE TABLE DimSalesTerritory (
    SalesTerritoryKey INT,
    SalesTerritoryAlternateKey INT,
    SalesTerritoryRegion VARCHAR(100),
    SalesTerritoryCountry VARCHAR(100),
    SalesTerritoryGroup VARCHAR(100)
);
-- =======================================
-- IMPORT DIMSALESTERRITORY CSV DATA
-- ===================================
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimSalesTerritory.csv'
INTO TABLE DimSalesTerritory
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
-- =============================================
-- CHECK REGION LOOKUP FROM DIMSALESTERRITORY
-- ==========================================
SELECT
    s.SalesTerritoryKey,
    t.SalesTerritoryRegion AS Region
FROM sales_union s
LEFT JOIN DimSalesTerritory t
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
LIMIT 10;

-- CREATE FINAL SALES DASHBOARD VIEW WITH REGION

CREATE OR REPLACE VIEW vw_sales_dashboard AS
SELECT
    s.*,
    p.ProductName AS ProductName_Lookup,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName_Lookup,
    t.SalesTerritoryRegion AS Region,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    CASE
        WHEN d.MonthNumberOfYear >= 7 THEN d.MonthNumberOfYear - 6
        ELSE d.MonthNumberOfYear + 6
    END AS FinancialMonth,
    d.FiscalQuarter AS FinancialQuarter
FROM sales_union s
LEFT JOIN ProductLookup p
    ON s.ProductKey = p.ProductKey
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LEFT JOIN DimSalesTerritory t
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey;
    
-- CHECK PROFIT CALCULATION

SELECT
    SalesAmount,
    TotalProductCost,
    (SalesAmount - TotalProductCost) AS Profit
FROM vw_sales_dashboard
LIMIT 10;
-- ==========================================
-- ADD PROFIT CALCULATION TO SALES DASHBOARD VIEW
-- ==================================================
CREATE OR REPLACE VIEW vw_sales_dashboard AS
SELECT
    s.*,
    p.ProductName AS ProductName_Lookup,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName_Lookup,
    t.SalesTerritoryRegion AS Region,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    CASE
        WHEN d.MonthNumberOfYear >= 7 THEN d.MonthNumberOfYear - 6
        ELSE d.MonthNumberOfYear + 6
    END AS FinancialMonth,
    d.FiscalQuarter AS FinancialQuarter,
    (s.SalesAmount - s.TotalProductCost) AS Profit
FROM sales_union s
LEFT JOIN ProductLookup p
    ON s.ProductKey = p.ProductKey
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LEFT JOIN DimSalesTerritory t
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey;
-- ================================================
-- CHECK FINAL VIEW COLUMNS
-- ================================================
DESCRIBE vw_sales_dashboard;
-- ===============================================
-- VERIFY PROFIT COLUMN IN FINAL VIEW
-- ==================================================
SELECT
    SalesAmount,
    TotalProductCost,
    Profit
FROM vw_sales_dashboard
LIMIT 10;

-- =================================================================
-- CREATE CLEAN VIEW FOR TABLEAU PUBLIC
-- ==============================================================
CREATE OR REPLACE VIEW vw_tableau_sales AS
SELECT
    s.ProductKey,
    s.OrderDateKey,
    s.DueDateKey,
    s.ShipDateKey,
    s.CustomerKey,
    s.PromotionKey,
    s.CurrencyKey,
    s.SalesTerritoryKey,
    s.SalesOrderNumber,
    s.SalesOrderLineNumber,
    s.RevisionNumber,
    s.OrderQuantity,
    s.UnitPrice,
    s.ExtendedAmount,
    s.ProductStandardCost,
    s.TotalProductCost,
    s.SalesAmount,
    s.TaxAmt,
    s.Freight,
    p.ProductName AS ProductName,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerFullName,
    t.SalesTerritoryRegion AS Region,
    d.FullDateAlternateKey AS Date,
    d.CalendarYear AS Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthFullName,
    CONCAT('Q', d.CalendarQuarter) AS Quarter,
    CONCAT(d.CalendarYear, '-', LEFT(d.EnglishMonthName, 3)) AS YearMonth,
    d.DayNumberOfWeek AS WeekdayNo,
    d.EnglishDayNameOfWeek AS WeekdayName,
    CASE
        WHEN d.MonthNumberOfYear >= 7 THEN d.MonthNumberOfYear - 6
        ELSE d.MonthNumberOfYear + 6
    END AS FinancialMonth,
    d.FiscalQuarter AS FinancialQuarter,
    (s.SalesAmount - s.TotalProductCost) AS Profit
FROM sales_union s
LEFT JOIN ProductLookup p
    ON s.ProductKey = p.ProductKey
LEFT JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey
LEFT JOIN DimSalesTerritory t
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
LEFT JOIN DimDate d
    ON s.OrderDateKey = d.DateKey;
    
-- ==========================================================
-- CHECK COMPLETE CLEAN TABLEAU DATA
-- =========================================================
SELECT *
FROM vw_tableau_sales;

-- EXPORT TABLEAU DATA TO CSV

SELECT *
FROM (
    SELECT
        'ProductKey','OrderDateKey','DueDateKey','ShipDateKey',
        'CustomerKey','PromotionKey','CurrencyKey','SalesTerritoryKey',
        'SalesOrderNumber','SalesOrderLineNumber','RevisionNumber',
        'OrderQuantity','UnitPrice','ExtendedAmount','ProductStandardCost',
        'TotalProductCost','SalesAmount','TaxAmt','Freight',
        'OrderDate','DueDate','ShipDate',
        'ProductName','CustomerFullName','Region','Date',
        'Year','MonthNo','MonthFullName','Quarter','YearMonth',
        'WeekdayNo','WeekdayName','FinancialMonth','FinancialQuarter','Profit'

    UNION ALL

    SELECT
        CAST(v.ProductKey AS CHAR),
        CAST(v.OrderDateKey AS CHAR),
        CAST(v.DueDateKey AS CHAR),
        CAST(v.ShipDateKey AS CHAR),
        CAST(v.CustomerKey AS CHAR),
        CAST(v.PromotionKey AS CHAR),
        CAST(v.CurrencyKey AS CHAR),
        CAST(v.SalesTerritoryKey AS CHAR),
        v.SalesOrderNumber,
        CAST(v.SalesOrderLineNumber AS CHAR),
        CAST(v.RevisionNumber AS CHAR),
        CAST(v.OrderQuantity AS CHAR),
        CAST(v.UnitPrice AS CHAR),
        CAST(v.ExtendedAmount AS CHAR),
        CAST(v.ProductStandardCost AS CHAR),
        CAST(v.TotalProductCost AS CHAR),
        CAST(v.SalesAmount AS CHAR),
        CAST(v.TaxAmt AS CHAR),
        CAST(v.Freight AS CHAR),

        s.OrderDate,
        s.DueDate,
        s.ShipDate,

        v.ProductName,
        v.CustomerFullName,
        v.Region,
        v.Date,
        CAST(v.Year AS CHAR),
        CAST(v.MonthNo AS CHAR),
        v.MonthFullName,
        v.Quarter,
        v.YearMonth,
        CAST(v.WeekdayNo AS CHAR),
        v.WeekdayName,
        CAST(v.FinancialMonth AS CHAR),
        v.FinancialQuarter,
        CAST(v.Profit AS CHAR)

    FROM vw_tableau_sales v
    JOIN sales_union s
        ON v.SalesOrderNumber = s.SalesOrderNumber
       AND v.SalesOrderLineNumber = s.SalesOrderLineNumber
) AS export_data

INTO OUTFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/AdventureWorks_Tableau_Final.csv'

FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';