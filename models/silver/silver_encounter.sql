{{ config(
    materialized='incremental',
    unique_key='encounter_id'
) }}

with source_data as (

    select
        encounter_id,
        status,
        encounter_class,

        lower(
            trim(
                regexp_replace(
                    patient_reference,
                    '^urn:uuid:',
                    ''
                )
            )
        ) as patient_id,

        start_time,
        end_time,
        ingestion_timestamp

    from {{ ref('bronze_encounter') }}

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