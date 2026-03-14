with src_products as (
    select product_id, product_name, brand,category,sub_category, seller_id, 
    list_price, product_created_at, product_updated_at, record_inserted_at 
     from {{ source('raw','raw_products') }}

)

select * 
from src_products

