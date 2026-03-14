with src_order_items as (
    select order_item_id,order_id,product_id,seller_id,quantity,unit_price,record_inserted_at,created_at
    from {{source('raw','raw_order_items')}}

)

select * from src_order_items 
