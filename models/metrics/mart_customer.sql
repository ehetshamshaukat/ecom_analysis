{{ config(
    materialized='table',
    schema='analytics'
) }}

with customers as (
    select * from {{ ref('dim_customers') }} where is_current = true
),

orders as (
    select * from {{ ref('fact_orders') }}
),

order_items as (
    select * from {{ ref('fact_order_items') }}
),

customer_agg as (
    select
        c.customer_id,
        c.email,
        c.loyalty_tier,
        min(o.order_timestamp) as first_order_date,
        max(o.order_timestamp) as last_order_date,
        count(distinct o.order_id) as lifetime_order_count,
        sum(oi.gross_revenue) as lifetime_value,
        -- Metric: Days since last purchase (Recency)
        datediff('day', max(o.order_timestamp), current_date()) as days_since_last_order
    from customers c
    join orders o on c.customer_id = o.customer_key -- note: joining on business ID to aggregate history
    join order_items oi on o.order_id = oi.order_id
    group by 1, 2, 3
)

select 
    *,
    case 
        when lifetime_order_count > 1 then true 
        else false 
    end as is_repeat_customer,
    case 
        when lifetime_value > 1000 then 'VIP'
        when lifetime_value > 500 then 'Regular'
        else 'New/Low Spend'
    end as customer_segment
from customer_agg