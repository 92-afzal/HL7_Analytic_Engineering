{{ config(materialized='table') }}

select
    measured_at,
    bronze_lag_minutes,
    gold_fact_observation_lag_minutes,
    bronze_sla_breach,
    gold_sla_breach
from {{ ref('pipeline_sla') }}