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
    resource:id::string                       as encounter_id,
    resource:status::string                   as status,
    resource:class:code::string               as encounter_class,
    resource:subject:reference::string        as patient_reference,
    resource:period:start::timestamp          as start_time,
    resource:period:end::timestamp            as end_time,
    ingestion_timestamp,
    resource                                  as raw_resource
from flattened
where resource:resourceType::string = 'Encounter'