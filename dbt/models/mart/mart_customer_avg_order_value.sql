{{ config(materialized='table') }}

select
    o.customer_id,
    c.name                                   as customer_name,
    c.customer_type,
    count(distinct o.order_id)               as orders_count,
    coalesce(sum(o.total_amount), 0)         as total_revenue,
    case
        when count(distinct o.order_id) > 0
        then round(sum(o.total_amount) / count(distinct o.order_id), 2)
        else 0
    end                                      as avg_order_value,
    min(o.order_date)                        as first_order_date,
    max(o.order_date)                        as last_order_date,
    current_date                             as calc_date
from {{ ref('stg_orders') }} o
left join {{ ref('stg_customers') }} c
    on o.customer_id = c.customer_id
where o.status not in ('cancelled', 'returned')
group by 1, 2, 3
