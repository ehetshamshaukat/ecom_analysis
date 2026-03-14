with src_customers as (
    select *
    from {{ref('stg_customers')}}
)

select * 
from src_Customers