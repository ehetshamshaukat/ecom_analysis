{%- set last_run_at = get_max_watermark('dbt_updated_at', this) -%}

with src_snap_promotions as (
    select promo_code, 
        discount_pct as discount_percent, 
        promo_type,
        start_date, 
        end_date, 
        created_at,
        dbt_scd_id,
        dbt_updated_at, 
        dbt_valid_from as valid_from,
     dbt_valid_to as valid_to
    from {{ref('snap_promotions')}}

    {% if is_incremental() %}
    where dbt_updated_at > '{{ last_run_at }}'
    {% endif %}
)


select *
from src_snap_promotions  