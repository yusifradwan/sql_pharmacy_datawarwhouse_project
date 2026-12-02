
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
       Pharmacy_Id       INT,
       Pharmacy_Key     NVARCHAR(50) NOT NULL PRIMARY KEY,
       CreatedOn   DATE NULL,
        TestFlag    INT
    );
END;

IF OBJECT_ID('silver.pharmacy', 'U') IS NULL
BEGIN
    CREATE TABLE silver.pharmacy
    (
        Pharmacy_Key  NVARCHAR(60) NOT NULL PRIMARY KEY,
        Pharmacy_Id   INT          NULL,
        CreatedOn     DATE         NULL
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
        Id                  INT,
        StateName           NVARCHAR(50),
        OrderStateTypeId    INT  NOT NULL PRIMARY KEY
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
    [TimeStamp]       DATETIME2(0) NULL,
    OrderStateTypeId  INT          NULL,
    OrderId           INT          NULL,
    [Key]             NVARCHAR(60) NULL,
    ScheduledTo       Int NULL
);
GO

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
