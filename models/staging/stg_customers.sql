with src_customers as (
    select customer_id,email,country,city,signup_date,loyalty_tier,
            customer_created_at as created_at, record_inserted_at
    from {{ source('raw','raw_customers') }}

)
    
select customer_id,email,country,city,signup_date,loyalty_tier,created_at,
    record_inserted_at
from src_customers 


