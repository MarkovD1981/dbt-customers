{{ config(materialized='view') }}

select
    customer_id::bigint     as customer_id,
    customer_type::text     as customer_type,
    name::text              as name,
    inn::text               as inn,
    kpp::text               as kpp,
    phone::text             as phone,
    email::text             as email,
    created_at::timestamp   as created_at,
    _loaded_at::timestamp   as loaded_at
from {{ source('raw_customers', 'customers') }}
where customer_id is not null
