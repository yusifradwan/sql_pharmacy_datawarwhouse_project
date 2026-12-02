
    SELECT  [key],Count(*) duplicate
    from bronze.pharmacy
    group by [Key]
    having Count(*) >= 2


SELECT TOP 50 [key], CreatedOn
FROM bronze.pharmacy
WHERE CreatedOn IS NOT NULL
  AND TRY_CONVERT(DATE, CreatedOn, 103) IS NULL;

  -- 1) تواريخ فشل تحويلها (لازم صفر، أو تفهم ليه)
SELECT TOP 20 OS.Id, OS.[TimeStamp], OS.ScheduledTo
FROM bronze.OrderState OS
WHERE (OS.[TimeStamp] IS NOT NULL AND TRY_CONVERT(DATETIME2(0), OS.[TimeStamp], 103) IS NULL)
   OR (OS.ScheduledTo IS NOT NULL AND TRY_CONVERT(DATETIME2(0), OS.ScheduledTo, 103) IS NULL);

-- 2) حالات طلباتها مش موجودة في silver.Orders
SELECT COUNT(*) AS orphan_states
FROM silver.OrderState s
LEFT JOIN silver.Orders o ON o.OrderId = s.OrderId
WHERE o.OrderId IS NULL;

-- 3) حالات نوعها مش موجود في الـ lookup
SELECT COUNT(*) AS bad_types
FROM silver.OrderState s
LEFT JOIN silver.OrderStateTypes t ON t.OrderStateTypeId = s.OrderStateTypeId
WHERE t.OrderStateTypeId IS NULL;


ALTER TABLE silver.OrderState ADD CONSTRAINT FK_OrderState_Orders
    FOREIGN KEY (OrderId) REFERENCES silver.Orders(OrderId);

ALTER TABLE silver.OrderState ADD CONSTRAINT FK_OrderState_Types
    FOREIGN KEY (OrderStateTypeId) REFERENCES silver.OrderStateTypes(OrderStateTypeId);





SELECT
    COUNT(*)                                                       AS total_rows,
    COUNT(ScheduledTo)                                             AS non_null_in_bronze,
    COUNT(TRY_CONVERT(DATETIME2(0), ScheduledTo, 103))             AS converted_ok
FROM bronze.OrderState;



SELECT TOP 20 ScheduledTo, LEN(ScheduledTo) AS len_val, DATALENGTH(ScheduledTo) AS bytes_val
FROM bronze.OrderState;
SELECT TOP 20 Id, [TimeStamp], OrderStateTypeId, OrderId, [Key], ScheduledTo
FROM bronze.OrderState
ORDER BY Id;


-- أنواع أعمدة silver.OrderState
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'silver' AND TABLE_NAME = 'OrderState';

-- أنواع أعمدة #src4
SELECT name, TYPE_NAME(system_type_id) AS type_name
FROM tempdb.sys.columns
WHERE object_id = OBJECT_ID('tempdb..#src4');

DROP TABLE IF EXISTS #src4;
GO
