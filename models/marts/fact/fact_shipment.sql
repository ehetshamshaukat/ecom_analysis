{%- set last_run_at = get_max_watermark('record_inserted_at', this) -%}

with shipments as (

    select *
    from {{ ref('stg_shipments') }}

    {% if is_incremental() %}
    where record_inserted_at > '{{ last_run_at }}'
    {% endif %}

),

deduplicated_shipments as (

    select *
    from (
        select *,
               row_number() over (
                   partition by shipment_id
                   order by record_inserted_at desc
               ) as rn
        from shipments
    )
    where rn = 1

),

orders as (

    select order_id, customer_key
    from {{ ref('fact_orders') }}

),

final as (

    select
        s.shipment_id,
        s.order_id,
        o.customer_key,
        s.shipped_at,
        s.delivered_at,
        s.delivery_status,
        datediff('day', s.shipped_at, s.delivered_at) as delivery_time_days
    from deduplicated_shipments s
    left join orders o
        on s.order_id = o.order_id

)

select * from final