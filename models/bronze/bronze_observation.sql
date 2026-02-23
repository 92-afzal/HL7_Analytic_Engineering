{{ config(
    materialized='table'
) }}

with flattened as (

    select
        entry.value:resource as resource,
        ingestion_timestamp
    from {{ ref('bronze_fhir_base') }},
         lateral flatten(input => data:entry) entry

)

select
    resource:id::string                               as observation_id,
    resource:status::string                           as status,
    resource:code:text::string                        as observation_type,
    resource:subject:reference::string                as patient_reference,
    resource:effectiveDateTime::timestamp             as effective_datetime,
    resource:valueQuantity:value::float               as value_numeric,
    resource:valueQuantity:unit::string               as unit,
    ingestion_timestamp,
    resource                                          as raw_resource
from flattened
where resource:resourceType::string = 'Observation'