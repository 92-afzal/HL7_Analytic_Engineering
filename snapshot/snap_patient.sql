{% snapshot snap_patient %}

{{
  config(
    target_schema='snapshots',
    unique_key='patient_id',
    strategy='check',
    check_cols=[
      'first_name','last_name','gender','birth_date',
      'city','state','postal_code'
    ]
  )
}}

select
  patient_id,
  first_name,
  last_name,
  gender,
  birth_date,
  city,
  state,
  postal_code,
  ingestion_timestamp
from {{ ref('silver_patient') }}

{% endsnapshot %}