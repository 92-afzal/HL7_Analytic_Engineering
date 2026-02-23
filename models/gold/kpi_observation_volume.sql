{{ config(materialized='table') }}

select
    date_trunc('day', effective_datetime) as observation_date,
    count(*) as total_observations
from {{ ref('fact_observation') }}
group by 1
order by 1