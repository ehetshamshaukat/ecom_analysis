{%- set last_run_at = get_max_watermark('record_inserted_at', this) -%}

with order_items as (
    select * from {{ ref('stg_order_items') }}
    {% if is_incremental() %}
    where record_inserted_at > '{{ last_run_at }}'
    {% endif %}
),

products as (
    select dbt_scd_id as product_key, product_id, valid_from, valid_to 
    from {{ ref('dim_products') }}
),

final as (
    select
        oi.order_item_id,
        oi.order_id,
        p.product_key,
        oi.seller_id,
        oi.quantity,
        oi.unit_price,
        (oi.quantity * oi.unit_price) as gross_revenue,
        oi.created_at as order_item_timestamp,
        oi.record_inserted_at -- <--- ADD THIS
    from order_items oi
    left join products p
        on oi.product_id = p.product_id
        and oi.created_at >= p.valid_from
        and (oi.created_at < p.valid_to or p.valid_to is null)
)

select * from final