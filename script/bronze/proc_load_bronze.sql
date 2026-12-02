
-- ============================================================
-- Procedure: bronze.load_bronze
-- Description:
--   Loads raw data from CSV files into the Bronze Layer.
--
-- Loading Steps:
--   1. Truncate the Staging table.
--   2. Bulk insert data from CSV into Staging.
--   3. Append data from Staging into Bronze.
--   4. Log loading duration for each table and the full batch.
--
-- Architecture: Medallion Architecture
-- Layer: Bronze
-- ============================================================

CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    DECLARE
        @Start_Time        DATETIME,
        @End_Time          DATETIME,
        @Batch_Start_Time  DATETIME,
        @Batch_End_Time    DATETIME;

    BEGIN TRY

        SET @Batch_Start_Time = GETDATE();

        PRINT '===================================';
        PRINT '       Bronze Layer Loading        ';
        PRINT '===================================';


        -- ====================================================
        -- 1. PHARMACY
        -- ====================================================

        SET @Start_Time = GETDATE();

        IF OBJECT_ID('bronze.stg_pharmacy', 'U') IS NULL
        BEGIN
            CREATE TABLE bronze.stg_pharmacy
            (
                Id          INT,
                [Key]       NVARCHAR(50),
                CreatedOn   NVARCHAR(50),
                TestFlag    INT
            );
        END;

        PRINT '>> Truncating Table: bronze.stg_pharmacy';
        TRUNCATE TABLE bronze.stg_pharmacy;

        PRINT '>> Loading CSV into: bronze.stg_pharmacy';

        BULK INSERT bronze.stg_pharmacy
        FROM 'C:\Users\LOQ\Downloads\Dataset(Pharmacies).csv'
        WITH
        (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        PRINT '>> Inserting Data into: bronze.pharmacy';

        INSERT INTO bronze.pharmacy
        (
            Id,
            [Key],
            CreatedOn,
            TestFlag
        )
        SELECT
            Id,
            [Key],
            CreatedOn,
            TestFlag
        FROM bronze.stg_pharmacy;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'Pharmacy Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );

        PRINT '-----------------------------------';


        -- ====================================================
        -- 2. ORDERS
        -- ====================================================

        SET @Start_Time = GETDATE();

        IF OBJECT_ID('bronze.stg_Orders', 'U') IS NULL
        BEGIN
            CREATE TABLE bronze.stg_Orders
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

        PRINT '>> Truncating Table: bronze.stg_Orders';
        TRUNCATE TABLE bronze.stg_Orders;

        PRINT '>> Loading CSV into: bronze.stg_Orders';

        BULK INSERT bronze.stg_Orders
        FROM 'C:\Users\LOQ\Downloads\Dataset(Orders).csv'
        WITH
        (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        PRINT '>> Inserting Data into: bronze.Orders';

        INSERT INTO bronze.Orders
        (
            Id,
            CreatedOn,
            [Key],
            OrderNumber,
            [UserKey],
            ShippingAddressId,
            PharmacyKey,
            DeliveryFee,
            Source,
            OrderStateTypeId
        )
        SELECT
            Id,
            CreatedOn,
            [Key],
            OrderNumber,
            [UserKey],
            ShippingAddressId,
            PharmacyKey,
            DeliveryFee,
            Source,
            OrderStateTypeId
        FROM bronze.stg_Orders;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'Orders Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );

        PRINT '-----------------------------------';


        -- ====================================================
        -- 3. ORDER ITEMS
        -- ====================================================

        SET @Start_Time = GETDATE();

        IF OBJECT_ID('bronze.stg_OrderItems', 'U') IS NULL
        BEGIN
            CREATE TABLE bronze.stg_OrderItems
            (
                Id          INT,
                Quantity    INT,
                Price       DECIMAL(10,2),
                OrderId     INT,
                ProductKey  NVARCHAR(50)
            );
        END;

        PRINT '>> Truncating Table: bronze.stg_OrderItems';
        TRUNCATE TABLE bronze.stg_OrderItems;

        PRINT '>> Loading CSV into: bronze.stg_OrderItems';

        BULK INSERT bronze.stg_OrderItems
        FROM 'C:\Users\LOQ\Downloads\Dataset(OrderItems).csv'
        WITH
        (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        PRINT '>> Inserting Data into: bronze.OrderItems';

        INSERT INTO bronze.OrderItems
        (
            Id,
            Quantity,
            Price,
            OrderId,
            ProductKey
        )
        SELECT
            Id,
            Quantity,
            Price,
            OrderId,
            ProductKey
        FROM bronze.stg_OrderItems;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderItems Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );

        PRINT '-----------------------------------';


        -- ====================================================
        -- 4. ORDER STATE TYPES
        -- ====================================================

        SET @Start_Time = GETDATE();

        IF OBJECT_ID('bronze.stg_OrderStateTypes', 'U') IS NULL
        BEGIN
            CREATE TABLE bronze.stg_OrderStateTypes
            (
                Id                  INT,
                StateName           NVARCHAR(50),
                OrderStateTypeId    NVARCHAR(50)
            );
        END;

        PRINT '>> Truncating Table: bronze.stg_OrderStateTypes';
        TRUNCATE TABLE bronze.stg_OrderStateTypes;

        PRINT '>> Loading CSV into: bronze.stg_OrderStateTypes';

        BULK INSERT bronze.stg_OrderStateTypes
        FROM 'C:\Users\LOQ\Downloads\Dataset(OrderStateTypes).csv'
        WITH
        (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        PRINT '>> Inserting Data into: bronze.OrderStateTypes';

        INSERT INTO bronze.OrderStateTypes
        (
            Id,
            StateName,
            OrderStateTypeId
        )
        SELECT
            Id,
            StateName,
            OrderStateTypeId
        FROM bronze.stg_OrderStateTypes;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderStateTypes Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );

        PRINT '-----------------------------------';


        -- ====================================================
        -- 5. ORDER STATE
        -- ====================================================

        SET @Start_Time = GETDATE();

        IF OBJECT_ID('bronze.stg_OrderState', 'U') IS NULL
        BEGIN
            CREATE TABLE bronze.stg_OrderState
            (
                Id                  INT,
                [TimeStamp]         NVARCHAR(100),
                OrderStateTypeId    INT,
                OrderId             INT,
                [Key]               NVARCHAR(60),
                ScheduledTo         NVARCHAR(100)
            );
        END;

        PRINT '>> Truncating Table: bronze.stg_OrderState';
        TRUNCATE TABLE bronze.stg_OrderState;

        PRINT '>> Loading CSV into: bronze.stg_OrderState';

        BULK INSERT bronze.stg_OrderState
        FROM 'C:\Users\LOQ\Downloads\Dataset(OrderStates).csv'
        WITH
        (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        PRINT '>> Inserting Data into: bronze.OrderState';

        INSERT INTO bronze.OrderState
        (
            Id,
            [TimeStamp],
            OrderStateTypeId,
            OrderId,
            [Key],
            ScheduledTo
        )
        SELECT
            Id,
            [TimeStamp],
            OrderStateTypeId,
            OrderId,
            [Key],
            ScheduledTo
        FROM bronze.stg_OrderState;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderState Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );

        PRINT '-----------------------------------';


        -- ====================================================
        -- BATCH SUMMARY
        -- ====================================================

        SET @Batch_End_Time = GETDATE();

        PRINT '===================================';
        PRINT 'Bronze Layer Loading Completed';
        PRINT CONCAT(
            'Total Batch Duration: ',
            DATEDIFF(SECOND, @Batch_Start_Time, @Batch_End_Time),
            ' Seconds'
        );
        PRINT '===================================';


    END TRY

    BEGIN CATCH

        PRINT '=======================================';
        PRINT 'Error Occurred During Bronze Layer Loading';

        PRINT CONCAT('Error Number: ', ERROR_NUMBER());
        PRINT CONCAT('Error State: ', ERROR_STATE());
        PRINT CONCAT('Error Severity: ', ERROR_SEVERITY());
        PRINT CONCAT('Error Line: ', ERROR_LINE());
        PRINT CONCAT(
            'Error Procedure: ',
            COALESCE(ERROR_PROCEDURE(), 'N/A')
        );
        PRINT CONCAT('Error Message: ', ERROR_MESSAGE());

        PRINT '=======================================';

        THROW;

    END CATCH;
END;
