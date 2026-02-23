{{ config(
    materialized='incremental',
    unique_key='file_name'
) }}

select
    data,
    file_name,
    ingestion_timestamp
from RAW_FHIR_STREAM
where metadata$action = 'INSERT'