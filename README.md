# Scalable HL7 Healthcare Data Platform

**Snowflake + dbt + S3 + Streams + Tasks**

------------------------------------------------------------------------

## 📌 Project Overview

This project implements a production-style, scalable healthcare data
platform using:

-   **Snowflake** as the cloud data warehouse
-   **dbt** for transformation and modeling
-   **AWS S3** for data storage
-   **Snowflake Streams & Tasks** for incremental ingestion
-   **SCD Type 2 snapshots** for historical tracking
-   **Medallion Architecture (Bronze → Silver → Gold)**

The dataset is generated using **Synthea (FHIR JSON)** healthcare data.

------------------------------------------------------------------------

# 🏗 Architecture

## 🔹 Bronze Layer (Raw + Ingestion Boundary)

### Purpose

Store raw FHIR JSON and define incremental ingestion boundary.

### Components

-   `RAW_FHIR` (VARIANT JSON storage)
-   `RAW_FHIR_STREAM` (Change capture)
-   `bronze_fhir_base` (Incremental boundary model)

### Features

-   JSON stored as VARIANT
-   Stream-driven incremental processing
-   `ingestion_timestamp` watermark column

------------------------------------------------------------------------

## 🔹 Silver Layer (Structured + Clean)

### Purpose

Transform raw JSON into structured relational models.

### Models

-   `silver_patient`
-   `silver_encounter`
-   `silver_observation`

### Features

-   Incremental dbt models
-   Watermark filtering (Snowflake-safe CTE pattern)
-   Natural key standardization
-   Data quality tests (not_null, unique)
-   Referential integrity validation

------------------------------------------------------------------------

## 🔹 Gold Layer (Analytics + Star Schema)

### Purpose

Business-ready dimensional model.

### Dimension

-   `dim_patient` (with surrogate key `patient_sk`)

### Facts

-   `fact_encounter`
-   `fact_observation`

### Features

-   Surrogate keys using `dbt_utils.generate_surrogate_key`
-   Star schema joins
-   Clustered fact tables for performance

------------------------------------------------------------------------

# 📊 Monitoring & Governance

## ✅ SLA Monitoring

Model: `pipeline_sla`

Tracks: - Latest ingestion timestamps - Row counts per layer - Lag in
minutes - SLA breach flags

------------------------------------------------------------------------

## ✅ Data Quality

dbt tests implemented: - `not_null` - `unique` - `relationships` -
Source freshness checks

------------------------------------------------------------------------

## ✅ SCD Type 2 (Patient History)

Implemented using dbt snapshots:

-   Snapshot: `snap_patient`
-   Strategy: `check`
-   Tracks attribute changes over time
-   Columns: `dbt_valid_from`, `dbt_valid_to`, `dbt_scd_id`

Enables historical analytics like: \> "Where did the patient live at the
time of the encounter?"

------------------------------------------------------------------------

# ⚙️ Automation

## Snowflake Task

Task: `TASK_INGEST_RAW_FHIR`

-   Runs every 5 minutes
-   Executes COPY INTO from S3
-   Auto-resume warehouse
-   Enables near-real-time ingestion

------------------------------------------------------------------------

# 📈 Healthcare KPI Models

## 1️⃣ Admission Rate

`kpi_admission_rate` - Encounters per day

## 2️⃣ Observation Volume

`kpi_observation_volume` - Observations per day

## 3️⃣ SLA Status

`kpi_sla_status` - Pipeline latency tracking

------------------------------------------------------------------------

# 🚀 Performance & Cost Optimization

-   Incremental models reduce compute scans
-   Stream-based ingestion avoids full reloads
-   Clustering on:
    -   `effective_datetime`
    -   `patient_sk`
-   Warehouse auto-suspend enabled
-   Small dev warehouse size

------------------------------------------------------------------------

# 🧠 Key Engineering Decisions

-   Stream boundary defined at Bronze
-   Watermark-based incremental filtering
-   Surrogate keys for stable joins
-   SCD2 for patient dimension
-   Separation of ingestion vs transformation concerns
-   Observability built directly into warehouse

------------------------------------------------------------------------

# 🧩 Tech Stack

  Component       Technology
  --------------- -------------------
  Storage         AWS S3
  Warehouse       Snowflake
  Transform       dbt
  Orchestration   Snowflake Tasks
  Dataset         Synthea FHIR
  Modeling        Star Schema
  CDC             Snowflake Streams

------------------------------------------------------------------------

# 🎯 What Makes This Senior-Level

-   Incremental end-to-end design
-   Stream-driven ingestion
-   Proper dimensional modeling
-   SCD Type 2 implementation
-   SLA monitoring
-   Cost optimization strategy
-   Warehouse clustering
-   Data quality enforcement

------------------------------------------------------------------------

# 📌 How To Run

``` bash
dbt run
dbt test
dbt snapshot
```

------------------------------------------------------------------------

# 📚 Future Enhancements

-   GitHub Actions for dbt scheduling
-   Role-based access control
-   Row-level security
-   Additional healthcare KPIs
-   BI dashboard integration

------------------------------------------------------------------------

# Author
Muhammad Afzal

Healthcare Data Engineering Project\
Built using Snowflake + dbt best practices.
