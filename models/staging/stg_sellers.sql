with src_sellers as (
    select  seller_id ,seller_name ,country ,commission_pct ,seller_status, seller_created_at ,
    seller_updated_at,record_inserted_at
    from {{source('raw','raw_sellers')}}


)

select * 
from src_sellers

