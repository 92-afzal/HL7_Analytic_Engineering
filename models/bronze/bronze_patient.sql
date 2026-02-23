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
    resource:id::string                               as patient_id,
    resource:gender::string                           as gender,
    resource:birthDate::date                          as birth_date,
    resource:maritalStatus:text::string               as marital_status,
    resource:name[0]:family::string                   as last_name,
    resource:name[0]:given[0]::string                 as first_name,
    resource:address[0]:city::string                  as city,
    resource:address[0]:state::string                 as state,
    resource:address[0]:postalCode::string            as postal_code,
    ingestion_timestamp,
    resource                                          as raw_resource
from flattened
where resource:resourceType::string = 'Patient'