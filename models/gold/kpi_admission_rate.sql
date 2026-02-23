{{ config(materialized='table') }}

select
    date_trunc('day', start_time) as admission_date,
    count(*) as total_admissions
from {{ ref('fact_encounter') }}
group by 1
order by 1