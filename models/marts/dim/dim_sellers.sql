{%- set last_run_at = get_max_watermark('dbt_updated_at', this) -%}

with src_snap_sellers as (
    select 
        seller_id,
        seller_name,
        country,
        commission_pct as commission_percent, 
        seller_status, 
        date(seller_created_at) as seller_created, 
        dbt_valid_from as valid_from, 
        dbt_valid_to as valid_to,
        dbt_scd_id,
        dbt_updated_at
    from {{ ref('snap_sellers') }}

    {% if is_incremental() %}
    -- If no data is newer than last_run_at, this simply returns 0 rows.
    -- Snowflake handles "WHERE dbt_updated_at > 'some_date'" with 0 results perfectly.
    where dbt_updated_at > '{{ last_run_at }}'
    {% endif %}
)

select * from src_snap_sellers