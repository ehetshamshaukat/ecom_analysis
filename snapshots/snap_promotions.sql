with src_promo as (
    select *
    from {{ref('stg_promotions')}}
)

select *
from src_promo

-- having problme in this 