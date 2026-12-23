{{ config(materialized='table') }}

select
    c.customer_id,
    c.customer_type,
    c.name                            as customer_name,
    c.created_at                      as first_order_date,
    max(o.order_date)                 as last_order_date,
    count(distinct o.order_id)        as orders_count,
    coalesce(sum(o.total_amount), 0)  as ltv,
    case
        when count(distinct o.order_id) > 0
        then round(sum(o.total_amount) / count(distinct o.order_id), 2)
        else 0
    end                               as avg_order_value,
    current_date                      as calc_date
from {{ ref('stg_customers') }} c
left join {{ ref('stg_orders') }} o
    on c.customer_id = o.customer_id
    and o.status not in ('cancelled', 'returned')
group by 1, 2, 3, 4
