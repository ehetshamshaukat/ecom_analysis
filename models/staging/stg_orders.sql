with src_orders as (
    select order_id,customer_id, order_timestamp,  promo_code,country,
        order_status ,order_created_at,order_updated_at, 
        record_inserted_at
    from {{source('raw','raw_orders')}}

)

select * 
from src_orders 



