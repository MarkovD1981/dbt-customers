select
    customer_id,
    orders_count
from {{ ref('fact_customer_ltv') }}
where orders_count < 0
