{{ config(
    materialized='table',
    schema='star',
    static_analysis= 'unsafe'
) }}

with date_spine as (
    -- Generates a series of dates from Jan 1, 2024 to Dec 31, 2027
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2024-01-01' as date)",
        end_date="cast('2027-12-31' as date)"
    ) }}
),

final as (
    select
        cast(date_day as date) as date_key,
        date_day as full_date,
        extract(year from date_day) as year,
        extract(month from date_day) as month,
        extract(day from date_day) as day,
        extract(quarter from date_day) as quarter,
        to_char(date_day, 'Month') as month_name,
        to_char(date_day, 'Day') as day_name,
        -- Business Logic: Is it a weekend?
        case 
            when extract(dow from date_day) in (0, 6) then true 
            else false 
        end as is_weekend,
        -- Fiscal Year (Example: Starts in April)
        case 
            when extract(month from date_day) >= 4 then extract(year from date_day)
            else extract(year from date_day) - 1
        end as fiscal_year
    from date_spine
)

select * from final