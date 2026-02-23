{{ config(materialized='table') }}

select
    e.encounter_id,
    d.patient_sk,
    e.status,
    e.encounter_class,
    e.start_time,
    e.end_time
from {{ ref('silver_encounter') }} e
left join {{ ref('dim_patient') }} d
    on e.patient_id = d.patient_id