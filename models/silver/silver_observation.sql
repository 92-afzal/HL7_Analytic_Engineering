{{ config(
    materialized='incremental',
    unique_key='observation_id'
) }}

with source_data as (

    select
        observation_id,
        status,
        observation_type,

        lower(
            trim(
                regexp_replace(
                    patient_reference,
                    '^urn:uuid:',
                    ''
                )
            )
        ) as patient_id,

        effective_datetime,
        value_numeric,
        unit,
        ingestion_timestamp

    from {{ ref('bronze_observation') }}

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