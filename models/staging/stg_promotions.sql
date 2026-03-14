with src_promotions as (
    select promo_code,discount_pct, promo_type,start_date,end_date, created_at,
     record_inserted_at
     from {{source('raw','raw_promotions')}}

)

select md5(promo_code || promo_type || start_date) as promo_id,promo_code,discount_pct, promo_type,start_date,end_date, created_at,
     record_inserted_at
from src_promotions


