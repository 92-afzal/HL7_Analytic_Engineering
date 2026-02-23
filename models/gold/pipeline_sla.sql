{{ config(materialized='table') }}

with bronze as (
    select
        'synthea' as source_name,
        count(*) as bronze_files,
        max(ingestion_timestamp) as bronze_latest_ingestion_ts
    from {{ ref('bronze_fhir_base') }}
),

silver_patient as (
    select
        count(*) as silver_patient_rows,
        max(ingestion_timestamp) as silver_patient_latest_ts
    from {{ ref('silver_patient') }}
),

silver_encounter as (
    select
        count(*) as silver_encounter_rows,
        max(ingestion_timestamp) as silver_encounter_latest_ts
    from {{ ref('silver_encounter') }}
),

silver_observation as (
    select
        count(*) as silver_observation_rows,
        max(ingestion_timestamp) as silver_observation_latest_ts
    from {{ ref('silver_observation') }}
),

gold_fact_observation as (
    select
        count(*) as gold_fact_observation_rows,
        max(ingestion_timestamp) as gold_fact_observation_latest_ts
    from {{ ref('fact_observation') }}
),

final as (
    select
        b.source_name,
        current_timestamp() as measured_at,

        b.bronze_files,
        b.bronze_latest_ingestion_ts,

        sp.silver_patient_rows,
        sp.silver_patient_latest_ts,

        se.silver_encounter_rows,
        se.silver_encounter_latest_ts,

        so.silver_observation_rows,
        so.silver_observation_latest_ts,

        gfo.gold_fact_observation_rows,
        gfo.gold_fact_observation_latest_ts,

        -- Latency = how far behind "now" we are
        datediff('minute', b.bronze_latest_ingestion_ts, current_timestamp()) as bronze_lag_minutes,
        datediff('minute', sp.silver_patient_latest_ts, current_timestamp()) as silver_patient_lag_minutes,
        datediff('minute', se.silver_encounter_latest_ts, current_timestamp()) as silver_encounter_lag_minutes,
        datediff('minute', so.silver_observation_latest_ts, current_timestamp()) as silver_observation_lag_minutes,
        datediff('minute', gfo.gold_fact_observation_latest_ts, current_timestamp()) as gold_fact_observation_lag_minutes,

        -- Simple SLA flags (example threshold: 60 minutes)
        iff(datediff('minute', b.bronze_latest_ingestion_ts, current_timestamp()) > 60, true, false) as bronze_sla_breach,
        iff(datediff('minute', gfo.gold_fact_observation_latest_ts, current_timestamp()) > 60, true, false) as gold_sla_breach

    from bronze b
    cross join silver_patient sp
    cross join silver_encounter se
    cross join silver_observation so
    cross join gold_fact_observation gfo
)

select * from final