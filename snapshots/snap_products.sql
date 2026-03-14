with src_products as (
    select *
    from {{ ref('stg_products') }}
)

select * 
from src_products