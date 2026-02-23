{{ config(materialized='table') }}

with encounter_counts as (

    select
        patient_sk,
        count(*) as total_encounters
    from {{ ref('fact_encounter') }}
    group by patient_sk

),

observation_counts as (

    select
        patient_sk,
        count(*) as total_observations
    from {{ ref('fact_observation') }}
    group by patient_sk

)

select
    d.patient_sk,
    d.patient_id,
    d.first_name,
    d.last_name,
    d.gender,
    d.birth_date,

    coalesce(e.total_encounters, 0) as total_encounters,
    coalesce(o.total_observations, 0) as total_observations

from {{ ref('dim_patient') }} d
left join encounter_counts e
    on d.patient_sk = e.patient_sk
left join observation_counts o
    on d.patient_sk = o.patient_sk