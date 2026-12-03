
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

-- ============================================================
-- SILVER LAYER TABLES
-- ============================================================

-- ============================================================
-- 1. PHARMACY
-- ============================================================

IF OBJECT_ID('silver.pharmacy', 'U') IS NULL
BEGIN
    CREATE TABLE silver.pharmacy
    (
        Pharmacy_Key   INT NOT NULL PRIMARY KEY,
        PharmacyBisKey NVARCHAR(200) NOT NULL,
        CreatedOn      DATE NOT NULL,
        TestFlag       BIT NOT NULL DEFAULT 0
    );
END;
GO


-- ============================================================
-- 2. ORDERS
-- ============================================================

IF OBJECT_ID('silver.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Orders
    (
        OrderId           INT NOT NULL PRIMARY KEY,
        CreatedOn         DATE,
        [Key]             NVARCHAR(60),
        OrderNumber       BIGINT,
        [UserKey]         NVARCHAR(50),
        ShippingAddressId INT,
        PharmacyKey       NVARCHAR(100),
        DeliveryFee       DECIMAL(10,2),
        Source            NVARCHAR(50),
        OrderStateTypeId  INT
    );
END;
GO


-- ============================================================
-- 3. ORDER ITEMS
-- ============================================================

IF OBJECT_ID('silver.OrderItems', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderItems
    (
        OrderItemId INT NOT NULL PRIMARY KEY,
        Quantity    INT,
        Price       DECIMAL(10,2),
        OrderId     INT NOT NULL,
        ProductKey  NVARCHAR(50),

        CONSTRAINT FK_OrderItems_Orders
            FOREIGN KEY (OrderId)
            REFERENCES silver.Orders(OrderId)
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
        Order_Key        INT NOT NULL PRIMARY KEY,
        StateName        NVARCHAR(50) NOT NULL,
        OrderStateTypeId INT NOT NULL
    );
END;
GO


-- ============================================================
-- 5. CLIENT
-- ============================================================

IF OBJECT_ID('silver.Client', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Client
    (
        UserKey      NVARCHAR(50) NOT NULL PRIMARY KEY,
        ClientId     INT NULL,
        FirstOrderOn DATETIME2(0) NULL
    );
END;
GO


-- ============================================================
-- 6. DIMENSION DATE
-- ============================================================

IF OBJECT_ID('silver.DimDate', 'U') IS NULL
BEGIN
    CREATE TABLE silver.DimDate
    (
        DateKey      INT NOT NULL PRIMARY KEY,
        FullDate     DATE NOT NULL,
        DayOfMonth   TINYINT NOT NULL,
        DayName      NVARCHAR(20) NOT NULL,
        WeekOfYear   TINYINT NOT NULL,
        MonthNumber  TINYINT NOT NULL,
        MonthName    NVARCHAR(20) NOT NULL,
        Quarter      TINYINT NOT NULL,
        Year         SMALLINT NOT NULL,
        IsWeekend    BIT NOT NULL
    );
END;
GO


-- ============================================================
-- 7. ORDER STATE
-- ============================================================

IF OBJECT_ID('silver.OrderState', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderState
    (
        Id               INT NOT NULL PRIMARY KEY,
        DateKey          INT NOT NULL,
        [TimeStamp]      DATETIME2(0) NULL,
        OrderStateTypeId INT NULL,
        OrderId          INT NULL,
        StatusBizKey     NVARCHAR(200) NULL,
        ScheduledDateKey INT NULL,

        CONSTRAINT FK_OrderState_Date
            FOREIGN KEY (DateKey)
            REFERENCES silver.DimDate(DateKey),

        CONSTRAINT FK_OrderState_ScheduledDate
            FOREIGN KEY (ScheduledDateKey)
            REFERENCES silver.DimDate(DateKey)
    );
END;
GO
