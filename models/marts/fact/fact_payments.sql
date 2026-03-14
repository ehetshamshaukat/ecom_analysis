{%- set last_run_at = get_max_watermark('record_inserted_at', this) -%}

with payments as (

    select *
    from {{ ref('stg_payments') }}

    {% if is_incremental() %}
    where record_inserted_at > '{{ last_run_at }}'
    {% endif %}

),

deduplicated as (

    select *
    from (
        select *,
               row_number() over (
                   partition by payment_id
                   order by record_inserted_at desc
               ) as rn
        from payments
    )
    where rn = 1

)

select
    payment_id,
    order_id,
    payment_amount,
    payment_method,
    payment_status,
    payment_timestamp
from deduplicated