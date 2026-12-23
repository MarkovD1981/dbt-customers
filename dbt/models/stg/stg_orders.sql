{{ config(materialized='view') }}

select
    order_id::bigint            as order_id,
    customer_id::bigint         as customer_id,
    order_date::timestamp       as order_date,
    status::text                as status,
    total_amount::numeric(18,2) as total_amount,
    _loaded_at::timestamp       as loaded_at
from {{ source('raw_customers', 'orders') }}
where order_id is not null
