{{ config(
    materialized='incremental',
    unique_key='observation_id'
) }}

with source_data as (

    select
        o.observation_id,
        d.patient_sk,
        o.observation_type,
        o.effective_datetime,
        o.value_numeric,
        o.unit,
        o.ingestion_timestamp
    from {{ ref('silver_observation') }} o
    left join {{ ref('dim_patient') }} d
        on o.patient_id = d.patient_id

),

max_loaded as (

    {% if is_incremental() %}
        select coalesce(max(ingestion_timestamp), '1900-01-01') as max_ts
        from {{ this }}
    {% else %}
        select '1900-01-01'::timestamp as max_ts
    {% endif %}

)

select s.*
from source_data s
cross join max_loaded m
where s.ingestion_timestamp > m.max_ts