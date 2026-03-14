
select
    p.category,
    p.sub_category,
    p.product_name,
    p.brand,
    count(distinct oi.order_id) as total_orders_sold,
    sum(oi.quantity) as total_units_sold,
    sum(oi.gross_revenue) as total_revenue,
    -- Calculate Average Selling Price (ASP)
    sum(oi.gross_revenue) / nullif(sum(oi.quantity), 0) as avg_selling_price
from {{ ref('fact_order_items') }} oi
join {{ ref('dim_products') }} p on oi.product_key = p.dbt_scd_id
group by 1, 2, 3, 4