
-- ============================================================
-- Script: Create Bronze Layer Tables
-- Description:
--   Creates the Bronze Layer tables if they do not already exist.
--   These tables store raw data ingested from the source systems.
--
-- Architecture: Medallion Architecture
-- Layer: Bronze
-- ============================================================

-- ============================================================
-- 1. PHARMACY INFORMATION
-- ============================================================

IF OBJECT_ID('bronze.pharmacy', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.pharmacy
    (
        Id          INT,
        [Key]       NVARCHAR(60),
        CreatedOn   NVARCHAR(50),
        TestFlag    INT
    );
END;


-- ============================================================
-- 2. ORDERS
-- ============================================================

IF OBJECT_ID('bronze.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.Orders
    (
        Id                  INT,
        CreatedOn           NVARCHAR(50),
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

IF OBJECT_ID('bronze.OrderItems', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.OrderItems
    (
        Id          INT,
        Quantity    INT,
        Price       DECIMAL(10,2),
        OrderId     INT,
        ProductKey  NVARCHAR(50)
    );
END;


-- ============================================================
-- 4. ORDER STATE TYPES
-- ============================================================

IF OBJECT_ID('bronze.OrderStateTypes', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.OrderStateTypes
    (
        Id                  INT,
        StateName           NVARCHAR(50),
        OrderStateTypeId    NVARCHAR(50)
    );
END;


-- ============================================================
-- 5. ORDER STATE
-- ============================================================

IF OBJECT_ID('bronze.OrderState', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.OrderState
    (
        Id                  INT,
        [TimeStamp]         NVARCHAR(100),
        OrderStateTypeId    INT,
        OrderId             INT,
        [Key]               NVARCHAR(60),
        ScheduledTo         NVARCHAR(100)
    );
END;
