
/*==============================================================
    Procedure : silver.load_silver
    Purpose   : Load data from Bronze to Silver Layer
                - Data Cleaning
                - Deduplication
                - Data Type Conversion
                - Upsert (SCD Type 1)

    Load Order:
        1. Pharmacy
        2. Client
        3. OrderStateTypes
        4. Orders
        5. OrderItems
        6. DimDate
        7. OrderState
==============================================================*/

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    /*==========================================================
        1. DECLARE VARIABLES
    ==========================================================*/

    DECLARE
        @StartDate1       DATE = '2020-01-01',
        @EndDate1         DATE = '2030-12-31',
        @CurrentDate      DATE,
        @DateKey          INT,
        @Start_Time       DATETIME2(0),
        @End_Time         DATETIME2(0),
        @Batch_Start_Time DATETIME2(0),
        @Batch_End_Time   DATETIME2(0);

    SET @CurrentDate = @StartDate1;

    BEGIN TRY

        BEGIN TRANSACTION;

        SET @Batch_Start_Time = GETDATE();

        PRINT '===================================';
        PRINT '       Silver Layer Loading        ';
        PRINT '===================================';


        /*======================================================
            2. PHARMACY
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_pharmacy;

        SELECT
            Pharmacy_Key,
            PharmacyBisKey,
            CreatedOn,
            TestFlag
        INTO #src_pharmacy
        FROM
        (
            SELECT
                p.Id AS Pharmacy_Key,
                TRIM(p.[Key]) AS PharmacyBisKey,
                TRY_CONVERT(DATE, p.CreatedOn, 103) AS CreatedOn,
                p.TestFlag,

                ROW_NUMBER() OVER
                (
                    PARTITION BY TRIM(p.[Key])
                    ORDER BY
                        TRY_CONVERT(DATETIME2(0), p.CreatedOn, 103) DESC,
                        p.Id DESC
                ) AS rn

            FROM bronze.pharmacy p
            WHERE NULLIF(TRIM(p.[Key]), '') IS NOT NULL
        ) AS src
        WHERE rn = 1;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.PharmacyBisKey = src.PharmacyBisKey,
            tgt.CreatedOn      = src.CreatedOn,
            tgt.TestFlag       = src.TestFlag

        FROM silver.pharmacy tgt
        INNER JOIN #src_pharmacy src
            ON tgt.Pharmacy_Key = src.Pharmacy_Key

        WHERE ISNULL(tgt.PharmacyBisKey, '') <> ISNULL(src.PharmacyBisKey, '')
           OR ISNULL(tgt.CreatedOn, CONVERT(DATE, '19000101', 112))
                <> ISNULL(src.CreatedOn, CONVERT(DATE, '19000101', 112))
           OR ISNULL(tgt.TestFlag, -1) <> ISNULL(src.TestFlag, -1);


        -- Insert new records

        INSERT INTO silver.pharmacy
        (
            Pharmacy_Key,
            PharmacyBisKey,
            CreatedOn,
            TestFlag
        )
        SELECT
            src.Pharmacy_Key,
            src.PharmacyBisKey,
            src.CreatedOn,
            src.TestFlag

        FROM #src_pharmacy src

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM silver.pharmacy tgt
            WHERE tgt.Pharmacy_Key = src.Pharmacy_Key
        );


        DROP TABLE #src_pharmacy;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'Pharmacy Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            3. CLIENT
            Must load before Orders
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_client;

        SELECT
            ClientId,
            UserKey,
            FirstOrderOn
        INTO #src_client
        FROM
        (
            SELECT
                c.ClientId,
                TRIM(c.UserKey) AS UserKey,
                TRY_CONVERT(DATETIME2(0), c.FirstOrderOn, 120) AS FirstOrderOn,

                ROW_NUMBER() OVER
                (
                    PARTITION BY TRIM(c.UserKey)
                    ORDER BY
                        TRY_CONVERT(DATETIME2(0), c.FirstOrderOn, 120) DESC,
                        c.ClientId DESC
                ) AS rn

            FROM bronze.Client c
            WHERE NULLIF(TRIM(c.UserKey), '') IS NOT NULL
        ) AS src
        WHERE rn = 1;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.ClientId     = src.ClientId,
            tgt.FirstOrderOn = src.FirstOrderOn

        FROM silver.Client tgt
        INNER JOIN #src_client src
            ON tgt.UserKey = src.UserKey

        WHERE ISNULL(tgt.ClientId, -1) <> ISNULL(src.ClientId, -1)
           OR ISNULL(tgt.FirstOrderOn, CONVERT(DATETIME2(0), '19000101', 112))
                <> ISNULL(src.FirstOrderOn, CONVERT(DATETIME2(0), '19000101', 112));


        -- Insert new records

        INSERT INTO silver.Client
        (
            UserKey,
            ClientId,
            FirstOrderOn
        )
        SELECT
            src.UserKey,
            src.ClientId,
            src.FirstOrderOn

        FROM #src_client src

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM silver.Client tgt
            WHERE tgt.UserKey = src.UserKey
        );


        DROP TABLE #src_client;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'Client Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            4. ORDER STATE TYPES
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_order_state_types;

        SELECT
            Order_Key,
            StateName,
            OrderStateTypeId
        INTO #src_order_state_types
        FROM
        (
            SELECT
                TRY_CAST(s.OrderStateTypeId AS INT) AS OrderStateTypeId,
                TRIM(s.StateName) AS StateName,
                TRY_CAST(s.Id AS INT) AS Order_Key,

                ROW_NUMBER() OVER
                (
                    PARTITION BY TRY_CAST(s.OrderStateTypeId AS INT)
                    ORDER BY TRY_CAST(s.Id AS INT) DESC
                ) AS rn

            FROM bronze.OrderStateTypes s
            WHERE TRY_CAST(s.OrderStateTypeId AS INT) IS NOT NULL
        ) AS src
        WHERE rn = 1;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.StateName = src.StateName,
            tgt.Order_Key = src.Order_Key

        FROM silver.OrderStateTypes tgt
        INNER JOIN #src_order_state_types src
            ON tgt.OrderStateTypeId = src.OrderStateTypeId

        WHERE ISNULL(tgt.StateName, '') <> ISNULL(src.StateName, '')
           OR ISNULL(tgt.Order_Key, -1) <> ISNULL(src.Order_Key, -1);


        -- Insert new records

        INSERT INTO silver.OrderStateTypes
        (
            Order_Key,
            StateName,
            OrderStateTypeId
        )
        SELECT
            src.Order_Key,
            src.StateName,
            src.OrderStateTypeId

        FROM #src_order_state_types src

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM silver.OrderStateTypes tgt
            WHERE tgt.OrderStateTypeId = src.OrderStateTypeId
        );


        DROP TABLE #src_order_state_types;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderStateTypes Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            5. ORDERS
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_orders;

        SELECT
            OrderId,
            CreatedOn,
            [Key],
            OrderNumber,
            UserKey,
            ShippingAddressId,
            PharmacyKey,
            DeliveryFee,
            Source,
            OrderStateTypeId
        INTO #src_orders
        FROM
        (
            SELECT
                o.Id AS OrderId,
                TRY_CONVERT(DATE, o.CreatedOn, 103) AS CreatedOn,
                TRIM(o.[Key]) AS [Key],
                o.OrderNumber,
                TRIM(o.UserKey) AS UserKey,
                o.ShippingAddressId,
                TRIM(o.PharmacyKey) AS PharmacyKey,
                o.DeliveryFee,
                TRIM(o.Source) AS Source,
                o.OrderStateTypeId,

                ROW_NUMBER() OVER
                (
                    PARTITION BY o.Id
                    ORDER BY TRY_CONVERT(DATETIME2(0), o.CreatedOn, 103) DESC
                ) AS rn

            FROM bronze.Orders o
            WHERE o.Id IS NOT NULL
        ) AS src
        WHERE rn = 1;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.CreatedOn         = src.CreatedOn,
            tgt.[Key]             = src.[Key],
            tgt.OrderNumber       = src.OrderNumber,
            tgt.UserKey           = src.UserKey,
            tgt.ShippingAddressId = src.ShippingAddressId,
            tgt.PharmacyKey       = src.PharmacyKey,
            tgt.DeliveryFee       = src.DeliveryFee,
            tgt.Source            = src.Source,
            tgt.OrderStateTypeId  = src.OrderStateTypeId

        FROM silver.Orders tgt
        INNER JOIN #src_orders src
            ON tgt.OrderId = src.OrderId

        WHERE ISNULL(tgt.CreatedOn, CONVERT(DATE, '19000101', 112))
                <> ISNULL(src.CreatedOn, CONVERT(DATE, '19000101', 112))
           OR ISNULL(tgt.[Key], '') <> ISNULL(src.[Key], '')
           OR ISNULL(tgt.OrderNumber, -1) <> ISNULL(src.OrderNumber, -1)
           OR ISNULL(tgt.UserKey, '') <> ISNULL(src.UserKey, '')
           OR ISNULL(tgt.ShippingAddressId, -1) <> ISNULL(src.ShippingAddressId, -1)
           OR ISNULL(tgt.PharmacyKey, '') <> ISNULL(src.PharmacyKey, '')
           OR ISNULL(tgt.DeliveryFee, -1) <> ISNULL(src.DeliveryFee, -1)
           OR ISNULL(tgt.Source, '') <> ISNULL(src.Source, '')
           OR ISNULL(tgt.OrderStateTypeId, -1) <> ISNULL(src.OrderStateTypeId, -1);


        -- Insert new records only when parent records exist

        INSERT INTO silver.Orders
        (
            OrderId,
            CreatedOn,
            [Key],
            OrderNumber,
            UserKey,
            ShippingAddressId,
            PharmacyKey,
            DeliveryFee,
            Source,
            OrderStateTypeId
        )
        SELECT
            src.OrderId,
            src.CreatedOn,
            src.[Key],
            src.OrderNumber,
            src.UserKey,
            src.ShippingAddressId,
            src.PharmacyKey,
            src.DeliveryFee,
            src.Source,
            src.OrderStateTypeId

        FROM #src_orders src

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM silver.Orders tgt
            WHERE tgt.OrderId = src.OrderId
        )

        AND
        (
            src.PharmacyKey IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM silver.pharmacy p
                WHERE p.PharmacyBisKey = src.PharmacyKey
            )
        )

        AND
        (
            src.UserKey IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM silver.Client c
                WHERE c.UserKey = src.UserKey
            )
        )

        AND
        (
            src.OrderStateTypeId IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM silver.OrderStateTypes t
                WHERE t.OrderStateTypeId = src.OrderStateTypeId
            )
        );


        DROP TABLE #src_orders;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'Orders Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            6. ORDER ITEMS
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_order_items;

        SELECT
            OrderItemId,
            Quantity,
            Price,
            OrderId,
            ProductKey
        INTO #src_order_items
        FROM
        (
            SELECT
                i.Id AS OrderItemId,
                i.Quantity,
                i.Price,
                i.OrderId,
                TRIM(i.ProductKey) AS ProductKey,

                ROW_NUMBER() OVER
                (
                    PARTITION BY i.Id
                    ORDER BY i.Quantity DESC, i.Price DESC
                ) AS rn

            FROM bronze.OrderItems i
            WHERE i.Id IS NOT NULL
        ) AS src
        WHERE rn = 1;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.Quantity   = src.Quantity,
            tgt.Price      = src.Price,
            tgt.OrderId    = src.OrderId,
            tgt.ProductKey = src.ProductKey

        FROM silver.OrderItems tgt
        INNER JOIN #src_order_items src
            ON tgt.OrderItemId = src.OrderItemId

        WHERE
        (
            ISNULL(tgt.Quantity, -1) <> ISNULL(src.Quantity, -1)
            OR ISNULL(tgt.Price, -1) <> ISNULL(src.Price, -1)
            OR ISNULL(tgt.OrderId, -1) <> ISNULL(src.OrderId, -1)
            OR ISNULL(tgt.ProductKey, '') <> ISNULL(src.ProductKey, '')
        )

        AND EXISTS
        (
            SELECT 1
            FROM silver.Orders o
            WHERE o.OrderId = src.OrderId
        );


        -- Insert new records

        INSERT INTO silver.OrderItems
        (
            OrderItemId,
            Quantity,
            Price,
            OrderId,
            ProductKey
        )
        SELECT
            src.OrderItemId,
            src.Quantity,
            src.Price,
            src.OrderId,
            src.ProductKey

        FROM #src_order_items src

        WHERE EXISTS
        (
            SELECT 1
            FROM silver.Orders o
            WHERE o.OrderId = src.OrderId
        )

        AND NOT EXISTS
        (
            SELECT 1
            FROM silver.OrderItems tgt
            WHERE tgt.OrderItemId = src.OrderItemId
        );


        DROP TABLE #src_order_items;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderItems Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            7. DIMENSION DATE
        ======================================================*/

        SET @Start_Time = GETDATE();

        SET @CurrentDate = @StartDate1;

        WHILE @CurrentDate <= @EndDate1
        BEGIN

            SET @DateKey = CONVERT(
                INT,
                CONVERT(CHAR(8), @CurrentDate, 112)
            );

            IF NOT EXISTS
            (
                SELECT 1
                FROM silver.DimDate
                WHERE DateKey = @DateKey
            )
            BEGIN

                INSERT INTO silver.DimDate
                (
                    DateKey,
                    FullDate,
                    DayOfMonth,
                    DayName,
                    WeekOfYear,
                    MonthNumber,
                    MonthName,
                    Quarter,
                    Year,
                    IsWeekend
                )
                VALUES
                (
                    @DateKey,
                    @CurrentDate,
                    DAY(@CurrentDate),
                    DATENAME(WEEKDAY, @CurrentDate),
                    DATEPART(WEEK, @CurrentDate),
                    MONTH(@CurrentDate),
                    DATENAME(MONTH, @CurrentDate),
                    DATEPART(QUARTER, @CurrentDate),
                    YEAR(@CurrentDate),

                    CASE
                        WHEN DATEDIFF(DAY, '19000106', @CurrentDate) % 7 IN (0, 6)
                        THEN 1
                        ELSE 0
                    END
                );

            END;

            SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);

        END;


        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'DimDate Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            8. ORDER STATE
        ======================================================*/

        SET @Start_Time = GETDATE();

        DROP TABLE IF EXISTS #src_order_state;


        -- Parse and clean source data

        ;WITH ParsedData AS
        (
            SELECT
                os.Id,

                TRY_CONVERT(
                    DATETIME2(0),
                    NULLIF(TRIM(os.[TimeStamp]), ''),
                    103
                ) AS ParsedTimeStamp,

                TRY_CONVERT(
                    DATE,
                    NULLIF(TRIM(os.ScheduledTo), ''),
                    103
                ) AS ParsedScheduledDate,

                os.OrderStateTypeId,
                os.OrderId,
                TRIM(os.[Key]) AS StatusBizKey

            FROM bronze.OrderState os
            WHERE os.Id IS NOT NULL
        ),

        -- Remove duplicate IDs

        RankedData AS
        (
            SELECT
                *,

                ROW_NUMBER() OVER
                (
                    PARTITION BY Id
                    ORDER BY
                        ParsedTimeStamp DESC,
                        ParsedScheduledDate DESC,
                        StatusBizKey DESC
                ) AS rn

            FROM ParsedData
        )


        -- Prepare final source

        SELECT
            Id,

            CONVERT(
                INT,
                CONVERT(CHAR(8), CAST(ParsedTimeStamp AS DATE), 112)
            ) AS DateKey,

            ParsedTimeStamp AS [TimeStamp],
            OrderStateTypeId,
            OrderId,
            StatusBizKey,

            CASE
                WHEN ParsedScheduledDate IS NOT NULL
                THEN CONVERT(
                    INT,
                    CONVERT(CHAR(8), ParsedScheduledDate, 112)
                )
                ELSE NULL
            END AS ScheduledDateKey

        INTO #src_order_state

        FROM RankedData

        WHERE rn = 1
          AND ParsedTimeStamp IS NOT NULL;


        -- Update existing records

        UPDATE tgt
        SET
            tgt.DateKey          = src.DateKey,
            tgt.[TimeStamp]      = src.[TimeStamp],
            tgt.OrderStateTypeId = src.OrderStateTypeId,
            tgt.OrderId          = src.OrderId,
            tgt.StatusBizKey     = src.StatusBizKey,
            tgt.ScheduledDateKey = src.ScheduledDateKey

        FROM silver.OrderState tgt

        INNER JOIN #src_order_state src
            ON tgt.Id = src.Id

        WHERE EXISTS
        (
            SELECT
                tgt.DateKey,
                tgt.[TimeStamp],
                tgt.OrderStateTypeId,
                tgt.OrderId,
                tgt.StatusBizKey,
                tgt.ScheduledDateKey

            EXCEPT

            SELECT
                src.DateKey,
                src.[TimeStamp],
                src.OrderStateTypeId,
                src.OrderId,
                src.StatusBizKey,
                src.ScheduledDateKey
        );


        -- Insert new records only when parent records exist

        INSERT INTO silver.OrderState
        (
            Id,
            DateKey,
            [TimeStamp],
            OrderStateTypeId,
            OrderId,
            StatusBizKey,
            ScheduledDateKey
        )
        SELECT
            src.Id,
            src.DateKey,
            src.[TimeStamp],
            src.OrderStateTypeId,
            src.OrderId,
            src.StatusBizKey,
            src.ScheduledDateKey

        FROM #src_order_state src

        WHERE NOT EXISTS
        (
            SELECT 1
            FROM silver.OrderState tgt
            WHERE tgt.Id = src.Id
        )

        AND
        (
            src.OrderId IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM silver.Orders o
                WHERE o.OrderId = src.OrderId
            )
        )

        AND
        (
            src.OrderStateTypeId IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM silver.OrderStateTypes t
                WHERE t.OrderStateTypeId = src.OrderStateTypeId
            )
        );


        -- Cleanup

        DROP TABLE IF EXISTS #src_order_state;

        SET @End_Time = GETDATE();

        PRINT CONCAT(
            'OrderState Load Duration: ',
            DATEDIFF(SECOND, @Start_Time, @End_Time),
            ' Seconds'
        );


        /*======================================================
            9. BATCH SUMMARY
        ======================================================*/

        COMMIT TRANSACTION;

        SET @Batch_End_Time = GETDATE();

        PRINT '===================================';
        PRINT '  Silver Layer Loading Completed   ';
        PRINT '===================================';

        PRINT CONCAT(
            'Total Batch Duration: ',
            DATEDIFF(SECOND, @Batch_Start_Time, @Batch_End_Time),
            ' Seconds'
        );

        PRINT '===================================';


    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT '===================================';
        PRINT 'Error During Silver Layer Loading';
        PRINT '===================================';

        PRINT CONCAT('Error Number: ', ERROR_NUMBER());
        PRINT CONCAT('Error State: ', ERROR_STATE());
        PRINT CONCAT('Error Severity: ', ERROR_SEVERITY());
        PRINT CONCAT('Error Line: ', ERROR_LINE());
        PRINT CONCAT(
            'Error Procedure: ',
            COALESCE(ERROR_PROCEDURE(), 'N/A')
        );
        PRINT CONCAT('Error Message: ', ERROR_MESSAGE());

        PRINT '===================================';

        THROW;

    END CATCH;

END;
GO


/*==============================================================
    EXECUTE SILVER LOAD
==============================================================*/

EXEC silver.load_silver;
