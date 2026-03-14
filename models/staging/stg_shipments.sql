with src_shipments as (
    select shipment_id ,order_id ,shipped_at ,delivered_at ,delivery_status, created_at,
     record_inserted_at
    from {{ source('raw','raw_shipments' ) }}

)

select * 
from src_shipments

