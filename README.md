# 💊 Pharmacy Data Warehouse and Analytics Project

Welcome to the **Pharmacy Data Warehouse and Analytics Project** repository! 🚀

This project implements a modern data warehouse for a pharmacy delivery system using **SQL Server** and the **Medallion Architecture** (Bronze → Silver → Gold). It transforms raw operational pharmacy data into business-ready models for analytical reporting.

---

## 🏗️ Architecture

| Layer      | Purpose                                   | Load Strategy                     |
|------------|-------------------------------------------|-----------------------------------|
| **Bronze** | Raw data as-is from CSV files             | Full Load (Truncate & Insert)     |
| **Silver** | Cleansed, standardized, enriched data     | Append / Incremental / Upsert     |
| **Gold**   | Business-ready Star Schema & aggregates   | Views / Rebuilt aggregate tables  |

---

## 🔄 ETL Processes

### 1️⃣ Full Load (Bronze Layer)
- Source: CSV files (orders, products, pharmacies, customers, ...).
- Method: `TRUNCATE TABLE` followed by `BULK INSERT` into Bronze tables.
- Goal: keep an exact, untouched copy of the source data.
- Wrapped in a stored procedure (e.g. `bronze.load_bronze`) with load-duration logging and `TRY...CATCH` error handling.

### 2️⃣ Append Load
- Used for transactional/event-like data (e.g. order status history) where records are never updated.
- New rows are inserted into Silver without touching existing rows.

### 3️⃣ Incremental Load
- Only new or changed records are processed, using a **watermark** column (e.g. `order_date` / `updated_at`).
- Process:
  1. Read the last loaded watermark.
  2. Select rows with a value greater than the watermark.
  3. Load them into Silver.
  4. Update the watermark.
- Benefit: faster batch runs and lower resource usage compared to a full reload.

### 4️⃣ Upsert (MERGE)
- Used for data that can change (customers, products, pharmacies, order status).
- Implemented with `MERGE`:
  - `WHEN MATCHED` → **Update** the existing record.
  - `WHEN NOT MATCHED` → **Insert** the new record.
- Prevents duplicates and keeps Silver in sync with the source.

### 5️⃣ Transformations (Bronze → Silver)
- **Data Cleansing**: remove duplicates, handle NULLs, trim spaces, fix invalid values.
- **Standardization**: unify formats (dates, status values, text casing, codes).
- **Normalization**: split/organize data into consistent entities.
- **Type Casting**: convert columns to correct data types.
- **Derived Columns**: e.g. delivery time, order total, order year/month.
- **Data Enrichment**: add business attributes (e.g. delivery status category).

### 6️⃣ Data Modeling (Silver → Gold)
- **Star Schema**:
  - **Fact tables**: `fact_orders`, `fact_sales`
  - **Dimension tables**: `dim_customers`, `dim_products`, `dim_pharmacies`, `dim_date`
- Surrogate keys are generated for dimensions.
- Gold objects are built as **Views** over the Silver layer.

### 7️⃣ Aggregated Tables
- Pre-calculated summaries (daily/monthly sales, pharmacy performance, product performance) to speed up reporting.

### 8️⃣ Batch Orchestration
- Layers run in order: **Bronze → Silver → Gold**.
- Each step is a stored procedure with logging and error handling.

---

## 📊 BI: Analytics & Reporting

SQL-based analytics covering:

- **Order Analysis**
- **Sales Performance**
- **Product Performance**
- **Pharmacy Performance**
- **Order Status & Delivery Trends**

---

## 🛠️ Tech Stack

- SQL Server (T-SQL)
- SSMS
- CSV files as data source
- Medallion Architecture
- Star Schema modeling

---

## 🛡️ License

This project is licensed under the [MIT License](LICENSE). You are free to use, modify, and share this project with proper attribution.

---

## 🌟 About Me

Hi, I'm **Yousef Radwan**, an aspiring Data Engineer and AI graduate, passionate about building data pipelines and working with data.

