# 🛒 Enterprise E-Commerce Data Warehouse & Analytics Platform

## 📌 Project Overview

This repository contains an **end-to-end data engineering and analytics transformation pipeline** for a scalable **E-Commerce Data Warehouse**.

Built using **dbt (data build tool)** and modern **cloud data warehouse architecture**, this project transforms **raw transactional data** into a **Kimball-style dimensional model**.

The primary objective of this project is to provide **accurate, historically consistent, and high-performance data assets** for downstream analytics while focusing on:

- Compute-efficient **incremental processing**
- **Stateful historical tracking**
- Clean **dimensional data modeling**
- Reliable **analytics-ready datasets**

---

# 🏗️ Tech Stack

| Layer | Technology |
|------|-------------|
| Transformations & Data Modeling | **dbt**, **SQL** |
| Data Warehouse | **Snowflake / Cloud Data Warehouse** |
| Warehouse Optimization | Transient tables, custom watermarking |
| Modeling Strategy | **Kimball Dimensional Modeling** |
| Architecture Pattern | **Multi-Hop Data Architecture** |

---

# 📊 Data Pipeline Architecture

The project follows a **multi-layered architecture** to ensure:

- Data quality
- Historical correctness
- Modular transformations
- Compute efficiency

---

## 1️⃣ Staging Layer (`stg_`)

The **foundation of the pipeline**.

This layer pulls data directly from **raw source tables**.

### Objectives

- Standardize column naming
- Perform light transformations
- Apply data type casting
- Protect downstream models from raw data issues

### Key Logic

Deduplication is handled here using window functions.

Example pattern:

```sql
row_number() over (partition by order_id order by updated_at )
```

## 2️⃣ Snapshot Layer (`snap_`)

This layer manages **Slowly Changing Dimensions (SCD Type 2)** to track historical state changes over time.

**Objective**

Capture changes in business entities **without overwriting historical records**.

**Logic**

Built using **dbt snapshots** with the `check_cols` strategy.

**Examples:**

- `snap_customers` → tracks changes in a user's `loyalty_tier`
- `snap_promotions` → tracks discount percentage changes
- `snap_sellers` → tracks commission rate changes

**Output Columns**

Snapshots automatically generate:

- `dbt_valid_from` → Start timestamp of the record state  
- `dbt_valid_to` → End timestamp of the record state  
- `dbt_scd_id` → Unique surrogate key for each state of a record  

These fields allow **full historical tracking of changes** for all entities.

**Benefits**

- Maintains **historical accuracy** in downstream analysis  
- Supports **point-in-time reporting**  
- Protects analytics from overwriting past business states


## 3️⃣ Core Layer — Dimensions (`dim_`) & Facts (`fact_`)

This is the **integration layer** where **Kimball Dimensional Modeling** is applied.

---

#### Dimension Tables (`dim_`)

Dimensions are built as **views on top of snapshots**.

They expose:

- Surrogate keys
- Natural keys
- `is_current` flag to easily filter for the latest state of a record

**Examples:**

- `dim_customers`
- `dim_products`
- `dim_sellers`
- `dim_date` (dynamic date-spine for time-series analytics)

**Purpose:**

- Enables consistent joins in fact tables  
- Provides **historically accurate dimensions** for reporting  
- Supports filtering for **current vs historical state**  


---

#### Fact Tables (`fact_`)

Fact tables store **transactional or event-level data** and are **highly optimized incremental tables**.

**Examples:**

- `fact_orders`
- `fact_order_items`

**Compute Optimization**

- Uses a **custom macro `get_max_watermark()`** to process only **new or updated records**
- Filters based on:

```sql
record_inserted_at
```


## 4️⃣ Metrics & Analytics Layer (`marts / analytics`)

This is the **business-facing layer**.  
These models are **highly aggregated** and ready to be consumed by **BI tools** such as:

- Tableau  
- Looker  
- Preset  
- Power BI  

---

### 1. Customer 360 (`customer_agg`)

Builds a **complete customer profile** including:

- **Lifetime Value (LTV)**  
- **Recency** (days since last order)  
- **Purchase frequency**  
- **Dynamic customer segmentation**

---

### 2. Executive Metrics (`monthly_metrics`)

Tracks high-level business KPIs:

- **Month-over-Month (MoM) revenue growth**  
- **Average Order Value (AOV)**  
- **Active customer counts**  
- **Shipping performance metrics**

Example calculation using window functions:

```sql
lag(revenue) over (order by month)
```
