with src_sellers as (
    select *
    from {{ref('stg_sellers')}}
)

select * 
from src_seller