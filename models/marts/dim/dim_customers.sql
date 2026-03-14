{%- set last_run_at = get_max_watermark('dbt_updated_at', this) -%}

with src_snap_customers as (
    select customer_id,email,city,country,signup_Date,loyalty_tier,dbt_scd_id,
    dbt_updated_at,dbt_valid_from as valid_from ,dbt_valid_to as valid_to 
    from {{ ref('snap_customers')}}

    {% if is_incremental() %}
    where dbt_updated_at > '{{ last_run_at }}'
    {% endif %}
)

select customer_id,email,city,country,signup_Date,loyalty_tier,dbt_scd_id,
    dbt_updated_at, valid_from ,valid_to ,
case when valid_to is null then true else false end as is_current
from src_snap_customers

