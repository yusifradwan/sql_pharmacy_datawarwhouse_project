
-- ============================================================
-- Script: Create Silver Layer Tables
-- Description:
--   Creates Silver Layer tables if they do not exist.
--   Stores cleaned, transformed, and deduplicated data.
--
-- Architecture: Medallion Architecture
-- Layer: Silver
-- ============================================================

-- Create Schema if it does not exist
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'silver'
)
    EXEC('CREATE SCHEMA silver');
GO


-- ============================================================
-- 1. PHARMACY
-- ============================================================

IF OBJECT_ID('silver.pharmacy', 'U') IS NULL
BEGIN
    CREATE TABLE silver.pharmacy
    (
        Pharmacy_Id   INT,
        Pharmacy_Key  NVARCHAR(50) NOT NULL PRIMARY KEY,
        CreatedOn     DATE,
        TestFlag      INT
    );
END;
GO


-- ============================================================
-- 2. ORDER STATE TYPES
-- ============================================================

IF OBJECT_ID('silver.OrderStateTypes', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderStateTypes
    (
        OrderStateTypeId INT NOT NULL PRIMARY KEY,
        Id               INT,
        StateName        NVARCHAR(50)
    );
END;
GO


-- ============================================================
-- 3. ORDERS
-- ============================================================

IF OBJECT_ID('silver.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Orders
    (
        OrderId             INT NOT NULL PRIMARY KEY,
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
GO


-- ============================================================
-- 4. ORDER ITEMS
-- ============================================================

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
            FOREIGN KEY (OrderId)
            REFERENCES silver.Orders(OrderId)
    );
END;
GO


-- ============================================================
-- 5. ORDER STATE
-- ============================================================

IF OBJECT_ID('silver.OrderState', 'U') IS NULL
BEGIN
    CREATE TABLE silver.OrderState
    (
        Id                INT NOT NULL PRIMARY KEY,
        [TimeStamp]       DATETIME2(0),
        OrderStateTypeId  INT,
        OrderId           INT,
        [Key]             NVARCHAR(60),
        ScheduledTo       INT
    );
END;
GO


-- ============================================================
-- 6. CLIENT
-- ============================================================

IF OBJECT_ID('silver.Client', 'U') IS NULL
BEGIN
    CREATE TABLE silver.Client
    (
        UserKey       NVARCHAR(50) NOT NULL PRIMARY KEY,
        ClientId      INT,
        FirstOrderOn  DATETIME2(0)
    );
END;
GO
