{{ config(materialized='table') }}

select
    {{ dbt_utils.generate_surrogate_key(['patient_id']) }} as patient_sk,
    patient_id,
    first_name,
    last_name,
    gender,
    birth_date,
    city,
    state,
    postal_code
from {{ ref('silver_patient') }}