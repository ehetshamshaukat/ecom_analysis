{%- set last_run_at = get_max_watermark('record_inserted_at', this) -%}

with orders as (
    select * 
    from {{ ref('stg_orders') }}
    
    {% if is_incremental() %}
    where record_inserted_at > '{{ last_run_at }}'
    {% endif %}
),
customers as (
    select dbt_scd_id as customer_key, customer_id, valid_from, valid_to 
    from {{ ref('dim_customers') }}
),

final as (
    select
        c.customer_id,
        o.order_id,
        c.customer_key,
        o.promo_code,
        o.order_status,
        o.country,
        o.order_timestamp,
        o.record_inserted_at
    from orders o
    left join customers c
        on o.customer_id = c.customer_id
        and o.order_timestamp >= c.valid_from
        and (o.order_timestamp < c.valid_to or c.valid_to is null)
)

select * 
from final