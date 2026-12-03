
-- ============================================================
-- Script: Create silver Layer Tables
-- Description:
--   Creates the silver Layer tables if they do not already exist.
--   These tables store raw data ingested from the source systems.
--
-- Architecture: Medallion Architecture
-- Layer: silver
-- ============================================================

-- ============================================================
-- 1. PHARMACY INFORMATION
-- ============================================================

IF OBJECT_ID('silver.pharmacy', 'U') IS NULL
BEGIN
    CREATE TABLE silver.pharmacy
    (
       Pharmacy_Key       INT NOT NULL PRIMARY KEY,
       PharmacyBisKey     NVARCHAR(200) NOT NULL ,
       CreatedOn   DATE NOT NULL,
        TestFlag    BIT NOT NULL DEFAULT 0
    );
END;


-- ============================================================
-- 2. ORDERS
-- ============================================================

IF OBJECT_ID('silver.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Orders
    (
        OrderId                  INT NOT NULL PRIMARY KEY,
        CreatedOn           DATE,
        [Key]               NVARCHAR(60),
        OrderNumber         BIGINT,
        [UserKey]           NVARCHAR(50),
        ShippingAddressId   INT,
        PharmacyKey         NVARCHAR(100),
        DeliveryFee         DECIMAL(10,2),
        Source              NVARCHAR(50),
        OrderStateTypeId    INT
    );
END;


-- ============================================================
-- 3. ORDER ITEMS
-- ============================================================

-- 2) OrderItems بعده (الابن)
IF OBJECT_ID('silver.OrderItems', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderItems
    (
        OrderItemId  INT NOT NULL PRIMARY KEY,
        Quantity     INT,
        Price        DECIMAL(10,2),
        OrderId      INT NOT NULL,
        ProductKey   NVARCHAR(50),
        CONSTRAINT FK_OrderItems_Orders
            FOREIGN KEY (OrderId) REFERENCES silver.Orders(OrderId)
    );
END;
GO


-- ============================================================
-- 4. ORDER STATE TYPES
-- ============================================================

IF OBJECT_ID('silver.OrderStateTypes', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderStateTypes
    (
        Order_Key                  INT NOT NULL PRIMARY KEY,
        StateName           NVARCHAR(50) NOT NULL,
        OrderStateTypeId    INT  NOT NULL 
    );
END;


-- ============================================================
-- 5. ORDER STATE
-- ============================================================

DROP TABLE IF EXISTS silver.OrderState;   -- لو اتعمل بالشكل القديم وهو فاضي
GO

CREATE TABLE silver.OrderState
(
    Id                INT          NOT NULL PRIMARY KEY,
    DateKey              INT NOT NULL,
    [TimeStamp]       DATETIME2(0) NULL,
    OrderStateTypeId  INT          NULL,
    OrderId           INT          NULL,
    StatusBizKey           NVARCHAR(200) NULL,
    ScheduledDateKey      Int NOT NULL


            CONSTRAINT FK_FactStatus_Date
            FOREIGN KEY (DateKey)
            REFERENCES silver.DimDate(DateKey),

        -- ملحوظة: DimDate مرتين في نفس الـ Fact (تاريخ الحدث + تاريخ الجدولة).
        -- ده اسمه Role-Playing Dimension: نفس الجدول بيلعب أكتر من دور.
        CONSTRAINT FK_FactStatus_SchedDate
            FOREIGN KEY (ScheduledDateKey)
            REFERENCES silver.DimDate(DateKey),

);
GO

/*
        CASE
            WHEN os.ScheduledTo IS NOT NULL
            THEN CONVERT(INT, CONVERT(VARCHAR(8), os.ScheduledTo, 112))
            ELSE NULL
        END AS ScheduledDateKey,

*/

-- ============================================================
-- 5. Client
-- ============================================================

IF OBJECT_ID('silver.Client', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Client
    (
        UserKey      NVARCHAR(50) NOT NULL PRIMARY KEY,
        ClientId     INT          NULL,
        FirstOrderOn DATETIME2(0) NULL
    );
END;
GO

-- ============================================================
-- 6 . Date 
-- ============================================================

IF OBJECT_ID('silver.DimDate', 'U') IS NULL
BEGIN
    CREATE TABLE silver.DimDate
    (
        DateKey        INT           NOT NULL PRIMARY KEY,  -- الشكل YYYYMMDD مثلاً 20240115
        FullDate       DATE          NOT NULL,              -- التاريخ الكامل
        DayOfMonth     TINYINT       NOT NULL,              -- رقم اليوم في الشهر (1-31)
        DayName        NVARCHAR(20)  NOT NULL,              -- اسم اليوم
        WeekOfYear     TINYINT       NOT NULL,              -- رقم الأسبوع في السنة
        MonthNumber    TINYINT       NOT NULL,              -- رقم الشهر (1-12)
        MonthName      NVARCHAR(20)  NOT NULL,              -- اسم الشهر
        Quarter        TINYINT       NOT NULL,              -- الربع (1-4)
        Year           SMALLINT      NOT NULL,              -- السنة
        IsWeekend      BIT           NOT NULL               -- 1 = إجازة نهاية الأسبوع
    );
END
GO



