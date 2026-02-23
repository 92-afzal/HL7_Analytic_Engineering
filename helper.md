# HL7 Platform -- Debugging Notes & Fixes

## Issue: relationships_fact_observation Test Failing

### Symptom

`dbt test` was failing with:

Failure in test
relationships_fact_observation_patient_id\_\_patient_id\_\_ref_dim_patient\_
Got 259,927 results, configured to fail if != 0

Even though: - dim_patient had 1180 patient IDs - fact_observation
showed only 2 distinct patient IDs - Manual NOT IN checks returned no
orphan rows

However:

``` sql
select distinct length(patient_id)
from gold.fact_observation;
```

Returned:

0\
36

Meaning most rows had empty string '' instead of valid UUIDs.

------------------------------------------------------------------------

## Root Cause

The issue was caused by incorrect normalization of FHIR references in
`silver_observation` combined with incremental model behavior.

### Bronze Layer Was Correct

Example bronze value:

urn:uuid:20e10f38-006a-4a2d-987a-91c47065ba3f

Length = 45 (correct)

So extraction was fine.

------------------------------------------------------------------------

## What Went Wrong

-   Silver transformation logic produced empty strings for many rows
-   fact_observation was incremental
-   Old incorrect rows were still stored
-   dbt was not rebuilding the incremental model automatically

------------------------------------------------------------------------

## The Fix

### 1. Proper Normalization in Silver

Updated `silver_observation.sql`:

``` sql
select
    observation_id,
    lower(
        trim(
            regexp_replace(
                PATIENT_REFERENCE::string,
                '^urn:uuid:',
                ''
            )
        )
    ) as patient_id,
    observation_type,
    value_numeric,
    unit,
    effective_datetime
from {{ ref('bronze_observation') }}
```

This ensures: - Prefix removed - Whitespace trimmed - Lowercase
normalization - Consistent join keys

------------------------------------------------------------------------

### 2. Full Refresh Required

Because fact_observation is incremental, we ran:

    dbt run --full-refresh

This dropped and rebuilt all models, removing old bad rows.

------------------------------------------------------------------------

## Validation

### Check Length

``` sql
select distinct length(patient_id)
from gold.fact_observation;
```

Expected:

36

------------------------------------------------------------------------

### Run Tests

    dbt test

All tests passed successfully.

------------------------------------------------------------------------

## Key Lessons

1.  Always validate join key length and formatting.
2.  Incremental models require full refresh after logic changes.
3.  FHIR references must be normalized (strip `urn:uuid:`).
4.  Debug bottom-up: Bronze → Silver → Gold.
5.  Don't forget how dbt materializations behave.

------------------------------------------------------------------------

## Final Architecture Status

✔ Bronze: Raw FHIR extraction\
✔ Silver: Cleaned + normalized resources\
✔ Gold: Star schema\
✔ Referential integrity enforced\
✔ Incremental fact table working\
✔ All data tests passing

------------------------------------------------------------------------

This session covered: - FHIR modeling patterns - Regex normalization -
Incremental rebuild mechanics - Snowflake string behavior - dbt testing
and relationships validation
