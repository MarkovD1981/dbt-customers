select
    c.customer_id,
    c.ltv,
    sum(o.total_amount) as total_orders
from {{ ref('fact_customer_ltv') }} c
join {{ ref('stg_orders') }} o on c.customer_id = o.customer_id
where o.status not in ('cancelled', 'returned')
group by 1, 2
having round(c.ltv, 2) != round(sum(o.total_amount), 2)
