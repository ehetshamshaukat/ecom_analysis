with src_payments as (
    select payment_id , order_id ,payment_amount,payment_method, payment_status ,
    payment_timestamp, created_at, record_inserted_at
    from {{ source('raw','raw_payments') }}


)

select * 
from src_payments
