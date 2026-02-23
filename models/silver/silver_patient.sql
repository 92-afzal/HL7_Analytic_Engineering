{{ config(
    materialized='incremental',
    unique_key='patient_id'
) }}

with source_data as (

    select
        patient_id,
        first_name,
        last_name,
        gender,
        birth_date,
        city,
        state,
        postal_code,
        ingestion_timestamp
    from {{ ref('bronze_patient') }}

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