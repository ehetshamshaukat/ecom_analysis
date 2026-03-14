with orders as (
    select * from {{ ref('fact_orders') }}
),

order_items as (
    select * from {{ ref('fact_order_items') }}
),

shipments as (
    select * from {{ ref('fact_shipment') }}
),

monthly_metrics as (
    select
        date_trunc('month', o.order_timestamp) as report_month,
        count(distinct o.order_id) as total_orders,
        count(distinct o.customer_key) as active_customers,
        sum(oi.gross_revenue) as total_gross_revenue,
        -- Average Order Value
        sum(oi.gross_revenue) / count(distinct o.order_id) as aov,
        -- Promo Usage
        count(distinct case when o.promo_code is not null then o.order_id end) as promo_orders,
        -- Shipping Performance
        avg(s.delivery_time_days) as avg_delivery_time
    from orders o
    join order_items oi on o.order_id = oi.order_id
    left join shipments s on o.order_id = s.order_id
    group by 1
)

select 
    *,
    -- Calculating Growth Month-over-Month
    lag(total_gross_revenue) over (order by report_month) as prev_month_revenue,
    (total_gross_revenue - lag(total_gross_revenue) over (order by report_month)) 
        / nullif(lag(total_gross_revenue) over (order by report_month), 0) as revenue_mom_growth
from monthly_metrics