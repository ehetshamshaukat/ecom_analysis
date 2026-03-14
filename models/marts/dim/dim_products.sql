{%- set last_run_at = get_max_watermark('dbt_updated_at', this) -%}

with src_snap_products as (
    select product_id,product_name,brand, category, sub_category,list_price,product_created_at,
    dbt_scd_id,dbt_updated_at, dbt_valid_from as valid_from , dbt_valid_to as valid_to
    from {{ref('snap_products')}}

    {% if is_incremental() %}
    -- If no data is newer than last_run_at, this simply returns 0 rows.
    -- Snowflake handles "WHERE dbt_updated_at > 'some_date'" with 0 results perfectly.
    where dbt_updated_at > '{{ last_run_at }}'
    {% endif %}
)

select * 
from src_snap_products 