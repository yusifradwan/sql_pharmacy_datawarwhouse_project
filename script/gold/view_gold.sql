/*==============================================================
  View: gold.FactSales
  Purpose: Sales Fact Table
  Source: Silver Layer
  Grain: One row per Order Item
==============================================================*/

CREATE OR ALTER VIEW gold.FactSales
AS
SELECT
    -- Order Information
    o.OrderId,
    oi.OrderItemId,

    -- Dimension Keys
    CONVERT(INT, CONVERT(CHAR(8), o.CreatedOn, 112)) AS OrderDateKey,
    dp.Pharmacy_Key,
    o.UserKey AS Client_Key,
    oi.ProductKey,

    -- Order Details
    o.DeliveryFee,
    oi.Quantity,
    oi.Price,
    o.Source,
    o.OrderStateTypeId

FROM silver.OrderItems AS oi

INNER JOIN silver.Orders AS o
    ON oi.OrderId = o.OrderId

INNER JOIN silver.Pharmacy AS dp
    ON dp.PharmacyBisKey = o.PharmacyKey

INNER JOIN silver.DimDate AS dd
    ON dd.DateKey = CONVERT(INT, CONVERT(CHAR(8), o.CreatedOn, 112));
GO




/*==============================================================
  View: gold.DimPharmacy
  Purpose: Pharmacy Dimension
  Source: Silver Layer
==============================================================*/

CREATE OR ALTER VIEW gold.DimPharmacy
AS
SELECT
    p.Pharmacy_Key,
    p.PharmacyBisKey,

    CONVERT(INT, CONVERT(CHAR(8), p.CreatedOn, 112)) AS CreatedDateKey,

    p.TestFlag

FROM silver.Pharmacy AS p;
GO





/*==============================================================
  View: gold.DimDate
  Purpose: Date Dimension
  Source: Silver Layer
==============================================================*/

CREATE OR ALTER VIEW gold.DimDate
AS
SELECT
    d.DateKey,
    d.FullDate,
    d.DayOfMonth,
    d.DayName,
    d.WeekOfYear,
    d.MonthNumber,
    d.MonthName,
    d.Quarter,
    d.Year,
    d.IsWeekend

FROM silver.DimDate AS d;
GO





/*==============================================================
  View: gold.DimOrderStateType
  Purpose: Order State Type Dimension
  Source: Silver Layer
==============================================================*/

CREATE OR ALTER VIEW gold.DimOrderStateType
AS
SELECT
    t.Order_Key,
    t.OrderStateTypeId,
    t.StateName

FROM silver.OrderStateTypes AS t;
GO




/*==============================================================
  View: gold.DimOrderStatesHistory
  Purpose: Order Status History
  Source: Silver Layer
  Grain: One row per Order State Event
==============================================================*/

CREATE OR ALTER VIEW gold.DimOrderStatesHistory
AS
SELECT
    -- Order State Information
    os.Id AS OrderStateId,
    os.OrderId,

    -- Date Information
    CONVERT(INT, CONVERT(CHAR(8), os.[TimeStamp], 112)) AS DateKey,

    os.[TimeStamp] AS StatusDateTime,

    -- Order State Type
    dos.Order_Key,

    -- Original Business Key
    os.StatusBizKey

FROM silver.OrderState AS os

INNER JOIN silver.OrderStateTypes AS dos
    ON dos.OrderStateTypeId = os.OrderStateTypeId

INNER JOIN silver.DimDate AS dd
    ON dd.DateKey = CONVERT(INT, CONVERT(CHAR(8), os.[TimeStamp], 112));
GO
